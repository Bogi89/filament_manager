"use strict";

const assert = require("node:assert/strict");
const {randomUUID} = require("node:crypto");
const {readFileSync} = require("node:fs");
const path = require("node:path");
const {pathToFileURL} = require("node:url");
const {describe, it, before, beforeEach, after} = require("node:test");
const {assertEmulatorEnvironment, createEmulatorPreview} = require("./emulator_preview");

// This suite clears the local demo Firestore only. Never run against live data.
assertEmulatorEnvironment();
const {initializeTestEnvironment} = require("@firebase/rules-unit-testing");
const {initializeApp, deleteApp} = require("firebase-admin/app");
const {getFirestore} = require("firebase-admin/firestore");
const {COLLECTIONS} = require("./firestore_repository");
const {GLOBAL_RATE_ID} = require("./public_rate_limits");
const {RETRY_DELAY_MS, STATUS} = require("./delivery_state");

const PROJECT_ID = "demo-filalog-deletion";
const ORIGIN = "https://5174-test.cloudworkstations.dev"; // Header fixture; all requests use loopback.
const START = Date.parse("2026-12-18T12:00:00.000Z");
const formRoot = path.resolve(__dirname,"../../web/withdrawal/form");
let environment, app, firestore, model, client, now;
const input = {name:"Max Mustermann",contract:"Direktes FilaLog-Konto (Test)",email:"test@example.test"};
const request = (changes={}) => ({requestId:randomUUID(),...input,locale:"de",confirmed:true,...changes});
const records = () => firestore.collection(COLLECTIONS.requests);
const counters = () => firestore.collection(COLLECTIONS.rateLimits);
const readRecord = async (id) => (await records().doc(id).get()).data();

async function withPreview(scenario, callback) {
  const server=createEmulatorPreview({firestore,origin:ORIGIN,scenario,clock:()=>now});
  await new Promise((resolve,reject)=>{server.once("error",reject);server.listen(0,"127.0.0.1",resolve);});
  const base=`http://127.0.0.1:${server.address().port}`;
  const realFetch=(relative,opts)=>fetch(base+relative,{...opts,headers:{...opts.headers,origin:ORIGIN}});
  const post=(payload,origin=ORIGIN)=>fetch(base+"/api/withdrawal",{
    method:"POST",headers:{"content-type":"application/json",origin},body:JSON.stringify(payload),
    redirect:"error",
  });
  const flow=(fetchImpl=realFetch,id=randomUUID())=>model.createWithdrawalFlow({
    createId:()=>id,send:client.createWithdrawalClient({fetchImpl,preview:true}),
  });
  try {await callback({base,realFetch,flow,post});}
  finally {await new Promise((resolve)=>{server.close(resolve);server.closeAllConnections();});}
}

describe("Withdrawal form to HTTP to local Firestore emulator (simulated mail)",{concurrency:false},()=>{
  before(async()=>{
    environment=await initializeTestEnvironment({projectId:PROJECT_ID,
      firestore:{host:"127.0.0.1",port:8080,rules:readFileSync(path.resolve(__dirname,"../../firestore.rules"),"utf8")}});
    app=initializeApp({projectId:PROJECT_ID},"withdrawal-form-e2e-tests");
    firestore=getFirestore(app);
    model=await import(pathToFileURL(path.join(formRoot,"model.mjs")).href);
    client=await import(pathToFileURL(path.join(formRoot,"client.mjs")).href);
  });
  beforeEach(async()=>{await environment.clearFirestore();now=START;});
  after(async()=>{try{if(app)await deleteApp(app);}finally{if(environment)await environment.cleanup();}});

  it("actual client submits only after review and receives the persisted declaration and two simulated delivery states",async()=>{
    await withPreview("accepted",async({flow})=>{
      const f=flow();
      assert.deepEqual(f.review(input).errors,[]);
      assert.equal((await records().get()).size,0);
      assert.equal((await counters().get()).size,0);
      const s=await f.submit("de");
      assert.equal(s.phase,"accepted");
      assert.equal(s.receipt.confirmation,"smtp-accepted");
      const record=await readRecord(s.payload.requestId);
      assert.equal(record.receivedAt,s.receipt.receivedAt);
      assert.equal(record.receivedAt,new Date(START).toISOString());
      assert.equal(record.name,input.name);assert.equal(record.contract,input.contract);
      assert.equal(record.email,input.email);assert.equal(record.locale,"de");
      assert.equal(record.customerConfirmation,STATUS.accepted);
      assert.equal(record.supportNotification,STATUS.accepted);
      assert.equal(record.delivery.customer.attempts,1);
      assert.equal(record.delivery.support.attempts,1);
      assert.equal((await records().get()).size,1);
      assert.equal((await counters().get()).size,2);
    });
  });

  it("lost successful HTTP response followed by explicit same-ID retry preserves one original receipt and no duplicate attempts",async()=>{
    await withPreview("accepted",async({flow,realFetch})=>{
      let calls=0;
      const f=flow(async(relative,opts)=>{
        const res=await realFetch(relative,opts);
        if(++calls===1){assert.equal(res.status,200);await res.arrayBuffer();throw new TypeError("simulated lost response");}
        return res;
      });
      f.review(input);
      const first=await f.submit("de");
      assert.equal(first.phase,"unconfirmed");
      const stored=await readRecord(first.payload.requestId);
      assert.equal(stored.customerConfirmation,STATUS.accepted);
      now+=1000;
      const retry=await f.submit("en");
      assert.equal(retry.phase,"accepted");
      assert.deepEqual(retry.payload,first.payload);
      assert.equal(retry.receipt.receivedAt,stored.receivedAt);
      assert.equal(retry.receipt.confirmation,"smtp-accepted");
      assert.deepEqual(await readRecord(first.payload.requestId),stored);
      assert.deepEqual((await counters().doc(GLOBAL_RATE_ID).get()).data().events,[START]);
      assert.equal((await records().get()).size,1);
      assert.equal(calls,2);
    });
  });

  it("temporary simulated mail failure allows safe customer retry after cooldown without resending support",async()=>{
    await withPreview("retry",async({flow})=>{
      const f=flow();f.review(input);
      const first=await f.submit("de");
      assert.equal(first.phase,"accepted");
      assert.equal(first.receipt.confirmation,"pending");
      const record=await readRecord(first.payload.requestId);
      assert.equal(record.customerConfirmation,STATUS.retryable);
      assert.equal(record.supportNotification,STATUS.accepted);
      now+=RETRY_DELAY_MS;
      const second=await f.submit("de");
      assert.equal(second.receipt.receivedAt,first.receipt.receivedAt);
      assert.equal(second.receipt.confirmation,"smtp-accepted");
      const updated=await readRecord(first.payload.requestId);
      assert.equal(updated.customerConfirmation,STATUS.accepted);
      assert.equal(updated.delivery.customer.attempts,2);
      assert.equal(updated.delivery.support.attempts,1);
      assert.deepEqual(updated.delivery.support,record.delivery.support);
      assert.equal((await records().get()).size,1);
    });
  });

  it("ambiguous simulated delivery never resends blindly and does not erase the accepted receipt",async()=>{
    await withPreview("uncertain",async({flow})=>{
      const f=flow();f.review(input);
      const first=await f.submit("en");
      assert.equal(first.phase,"accepted");
      assert.equal(first.receipt.confirmation,"not-confirmed");
      const original=await readRecord(first.payload.requestId);
      assert.equal(original.customerConfirmation,STATUS.uncertain);
      assert.equal(original.supportNotification,STATUS.accepted);
      now+=60000;
      const second=await f.submit("de");
      assert.deepEqual(second.receipt,first.receipt);
      assert.deepEqual(await readRecord(first.payload.requestId),original);
    });
  });

  it("actual HTTP boundary blocks real email, another origin and conflicting retry without new declarations",async()=>{
    await withPreview("accepted",async({post})=>{
      const nonFixture=await post(request({email:"person@example.com"}));assert.equal(nonFixture.status,400);
      assert.equal((await nonFixture.json()).field,"email");
      const wrongOrigin=await post(request(),"https://other.example.test");assert.equal(wrongOrigin.status,403);
      assert.equal((await records().get()).size,0);assert.equal((await counters().get()).size,0);
      const accepted=request();
      assert.equal((await post(accepted)).status,200);
      const original=await readRecord(accepted.requestId);
      const conflict=await post({...accepted,contract:"Anderer Testvertrag"});
      assert.equal(conflict.status,409);
      assert.deepEqual(await conflict.json(),{status:"unconfirmed",code:"request-conflict"});
      assert.deepEqual(await readRecord(accepted.requestId),original);
      assert.equal((await records().get()).size,1);
      assert.equal((await counters().get()).size,2);
    });
  });
});
