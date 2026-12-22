"use strict";

const assert = require("node:assert/strict");
const {test} = require("node:test");
const {randomUUID} = require("node:crypto");
const {createPreviewServer} = require("../../tools/filalog_emulator/withdrawal_form_preview");
const {createEmulatorHttpBridge, assertEmulatorEnvironment, previewOrigin,
  createSimulatedTransport} = require("./emulator_preview");
const {createWithdrawalHttpHandler, MAX_BODY_BYTES} = require("./http_handler");
const {acceptWithdrawal} = require("./intake");

const safeEnvironment = {GCLOUD_PROJECT:"demo-filalog-deletion", FIRESTORE_EMULATOR_HOST:"127.0.0.1:8080",
  FIREBASE_AUTH_EMULATOR_HOST:"127.0.0.1:9099"};
const declaration = (changes = {}) => ({requestId:randomUUID(), name:"Testperson",
  contract:"Testvertrag", email:"test@example.test", locale:"de", confirmed:true, ...changes});
const ORIGIN = "http://127.0.0.1:5174";
const NOW = new Date("2026-12-18T12:00:00.000Z");

test("emulator runner refuses missing, production or non-loopback environment", () => {
  assert.doesNotThrow(() => assertEmulatorEnvironment(safeEnvironment));
  for (const bad of [{}, {...safeEnvironment,GCLOUD_PROJECT:"filament-manager-7d123"},
    {...safeEnvironment,FIRESTORE_EMULATOR_HOST:"firestore.googleapis.com"},
    {...safeEnvironment,FIREBASE_AUTH_EMULATOR_HOST:"localhost:9099"}]) {
    assert.throws(() => assertEmulatorEnvironment(bad), /withdrawal-emulator-safety-stop/);
  }
  assert.equal(previewOrigin(ORIGIN),ORIGIN);
  assert.equal(previewOrigin("https://5174-test.cloudworkstations.dev"),"https://5174-test.cloudworkstations.dev");
  for (const bad of ["https://filalog.de","https://cloudworkstations.dev.evil.test",
    "https://5174-test.cloudworkstations.dev/path", "http://192.0.2.1:5174"]) assert.throws(() => previewOrigin(bad));
});

async function withBridge(callback) {
  const calls = [];
  const records = new Map();
  const controller = createWithdrawalHttpHandler({
    origins:[ORIGIN],
    accept: (input) => acceptWithdrawal(input, {
      repository:{async createOrRead(record) { if (!records.has(record.id)) records.set(record.id,record);
        return records.get(record.id); }},
      clock: () => NOW,
    }),
    dispatch: async () => ({customerConfirmation:"smtp-accepted"}),
  });
  const bridge = createEmulatorHttpBridge(async (req,res) => {
    calls.push({path:req.path, raw:Buffer.from(req.rawBody), origin:req.get("origin")});
    await controller(req,res);
  });
  const server = createPreviewServer({emulatorEndpoint:bridge});
  await new Promise((resolve,reject) => {server.once("error",reject);server.listen(0,"127.0.0.1",resolve);});
  const base = `http://127.0.0.1:${server.address().port}`;
  const post = (body, headers={}, path="/api/withdrawal") => fetch(base+path,{method:"POST",
    headers:{"content-type":"application/json; charset=utf-8",origin:ORIGIN,...headers},body});
  try { await callback({base,post,calls,records}); }
  finally {await new Promise((resolve)=>{server.close(resolve);server.closeAllConnections();});}
}

test("actual HTTP bridge forwards identical UTF-8 bytes and origin to the controller", async () => {
  await withBridge(async ({base,post,calls,records}) => {
    const input=declaration({name:"Änne",contract:"Direkter Testvertrag 😀"});
    const body=JSON.stringify(input,null,2);
    const response=await post(body);
    assert.equal(response.status,200);
    assert.deepEqual(await response.json(),{status:"accepted",requestId:input.requestId,
      receivedAt:NOW.toISOString(),confirmation:"smtp-accepted"});
    assert.equal(records.size,1);
    assert.equal(calls[0].raw.toString("utf8"),body);
    assert.equal(calls[0].origin,ORIGIN);
    assert.match(response.headers.get("cache-control"),/no-store/);
    const config=await fetch(base+"/withdrawal/form/config.mjs");
    assert.match(await config.text(),/mode = "preview"/);
  });
});

test("non-fixture email is blocked before the actual handler and storage", async () => {
  await withBridge(async ({post,calls,records}) => {
    const result=await post(JSON.stringify(declaration({email:"person@example.com"})));
    assert.equal(result.status,400);
    assert.deepEqual(await result.json(),{status:"unconfirmed",code:"invalid-request",field:"email"});
    assert.equal(calls.length,0); assert.equal(records.size,0);
  });
});

test("malformed UTF-8, cross-origin and query requests are rejected by the actual controller", async () => {
  await withBridge(async ({post,calls,records}) => {
    const malformed=await post(Buffer.from([0xff,0xff]));
    assert.equal(malformed.status,400);
    assert.equal((await malformed.json()).code,"invalid-json");
    const badOrigin=await post(JSON.stringify(declaration()),{origin:"https://other.example.test"});
    assert.equal(badOrigin.status,403);
    const query=await post(JSON.stringify(declaration()),{},"/api/withdrawal?unexpected=yes");
    assert.equal(query.status,404);
    assert.equal(calls.length,3); assert.equal(records.size,0);
  });
});

test("oversized request is rejected at HTTP boundary without reaching storage", async () => {
  await withBridge(async ({post,calls,records}) => {
    const response=await post("x".repeat(MAX_BODY_BYTES+1));
    assert.equal(response.status,413);
    assert.equal((await response.json()).code,"body-too-large");
    assert.equal(calls.length,0);assert.equal(records.size,0);
  });
});

test("simulated transport builds both messages and keeps retry and uncertainty independent", async () => {
  const input=declaration();
  const record=await acceptWithdrawal(input,{repository:{createOrRead:async(x)=>x},clock:()=>NOW});
  for (const [mode,customer] of [["accepted","smtp-accepted"],["pending","retryable"],
    ["uncertain","uncertain"],["retry","retryable"]]) {
    const transport=createSimulatedTransport(mode);
    assert.equal((await transport.send(record,"customer")).status,customer);
    assert.equal((await transport.send(record,"support")).status,"smtp-accepted");
  }
  const retried={...record,delivery:{customer:{attempts:1}}};
  assert.equal((await createSimulatedTransport("retry").send(retried,"customer")).status,"smtp-accepted");
  await assert.rejects(createSimulatedTransport("accepted").send({...record,email:"real@example.com"},"customer"),
    /non-fixture-email/);
});
