"use strict";

const assert = require("node:assert/strict");
const {randomUUID} = require("node:crypto");
const {test} = require("node:test");
const {PROJECT_ID, REGION, FUNCTION_ID, PARAMETERS, RUNTIME_OPTIONS,
  parseRateKey, createWithdrawalFirebaseFunction} = require("./firebase_runtime");
const {COLLECTIONS} = require("./firestore_repository");
const {STATUS} = require("./delivery_state");

const fixtureKey = Buffer.from(Array.from({length:32},(_,i)=>i)).toString("hex");
const declaration = (changes={}) => ({requestId:randomUUID(), name:"Testperson",
  contract:"Direktes FilaLog-Konto (Test)", email:"test@example.test", locale:"de", confirmed:true,...changes});

function fakeFirestore() {
  const data = new Map();
  return {data,
    collection(name) {return {doc(id) {return {path:`${name}/${id}`};}};},
    async runTransaction(work) {
      const changes=new Map();
      const tx={
        async get(ref) {
          assert.equal(changes.size,0);
          return {exists:data.has(ref.path),data:()=>structuredClone(data.get(ref.path))};
        },
        create(ref,value) {assert.equal(data.has(ref.path),false);changes.set(ref.path,structuredClone(value));},
        set(ref,value) {changes.set(ref.path,structuredClone(value));},
        update(ref,patch) {changes.set(ref.path,{...data.get(ref.path),...structuredClone(patch)});},
      };
      const result=await work(tx);
      for(const [key,value] of changes)data.set(key,value);
      return result;
    },
  };
}

function fixture() {
  const db=fakeFirestore();
  const config={enabled:false, project:PROJECT_ID, env:{}, rateKey:fixtureKey, password:"fixture-only"};
  const reads={enabled:0,project:0,env:0,rateKey:0,password:0,firestore:0,transport:0};
  const declarations=[]; const sends=[];
  let options;
  const read=(key)=>{reads[key]++;return config[key];};
  const parameter=(key)=>({value:()=>read(key)});
  const sdk={
    defineBoolean(name,opts){declarations.push({name,opts});return parameter("enabled");},
    defineSecret(name){
      declarations.push({name}); return parameter(name===PARAMETERS.rateKey?"rateKey":"password");
    },
    projectID:parameter("project"),
    readEnvironment:()=>read("env"),
    getFirestore(){reads.firestore++;if(config.failStorage)throw new Error("private diagnostic");return db;},
    createTransport(settings){
      reads.transport++;
      assert.equal(settings.host,"smtp.strato.de");
      assert.equal(settings.auth.pass,config.password);
      return {async sendMail(message){
        sends.push(message);return {accepted:[message.envelope.to[0]],rejected:[]};
      }};
    },
    onRequest(opts,handler){options=opts;return handler;},
  };
  const handler=createWithdrawalFirebaseFunction(sdk);
  const invoke=async (input=declaration(),changes={})=>{
    const req={method:"POST",path:"/api/withdrawal",originalUrl:"/api/withdrawal",
      rawBody:Buffer.from(JSON.stringify(input)),
      get:(name)=>({"content-type":"application/json",origin:"https://filalog.de"})[name],
      ...changes};
    const result={status:null,body:null,headers:{}};
    const res={set(key,val){result.headers[key.toLowerCase()]=val;return this;},
      status(code){result.status=code;return this;},json(body){result.body=body;return this;}};
    await handler(req,res);
    return result;
  };
  return {db,config,reads,declarations,sends,options,invoke};
}

test("unregistered binding only describes a scale-to-zero regional HTTPS function and secret parameters",()=>{
  const f=fixture();
  assert.equal(FUNCTION_ID,"submitDirectWithdrawal");
  assert.equal(REGION,"europe-west1");
  assert.deepEqual(f.declarations,[
    {name:PARAMETERS.enabled,opts:{default:false}},
    {name:PARAMETERS.rateKey},{name:PARAMETERS.smtpPassword},
  ]);
  assert.deepEqual({...f.options,secrets:undefined},{...RUNTIME_OPTIONS,secrets:undefined});
  assert.equal(f.options.invoker,"public");assert.equal(f.options.cors,false);
  assert.equal(f.options.minInstances,0);assert.equal(f.options.maxInstances,1);
  assert.equal(f.options.concurrency,4);assert.equal(f.options.cpu,1);
  assert.equal(f.options.secrets.length,2);
  assert.ok(Object.values(f.reads).every((n)=>n===0));
  assert.equal(f.db.data.size,0);assert.equal(f.sends.length,0);
});

test("wrong path, query and method do not read configuration or touch dependencies",async()=>{
  const f=fixture();f.config.enabled=true;
  const badPath=await f.invoke(declaration(),{path:"/other"});
  const query=await f.invoke(declaration(),{originalUrl:"/api/withdrawal?x=1"});
  const method=await f.invoke(declaration(),{method:"GET"});
  assert.equal(badPath.status,404);assert.equal(query.status,404);
  assert.equal(method.status,405);assert.equal(method.headers.allow,"POST");
  assert.ok(Object.values(f.reads).every((n)=>n===0));
});

test("disabled or nonboolean configuration never reads project, secrets or Firestore",async()=>{
  const f=fixture();
  for(const enabled of [false,undefined,"true",1]){
    f.config.enabled=enabled;
    const res=await f.invoke();
    assert.equal(res.status,503);
    assert.deepEqual(res.body,{status:"unconfirmed",code:"temporarily-unavailable"});
    assert.equal(res.headers["retry-after"],"60");
    assert.match(res.headers["cache-control"],/no-store/);
  }
  assert.equal(f.reads.enabled,4);
  for(const key of ["project","env","rateKey","password","firestore","transport"]) assert.equal(f.reads[key],0);
  assert.equal(f.db.data.size,0);assert.equal(f.sends.length,0);
});

test("wrong project or any emulator marker fails closed even when enabled",async()=>{
  const f=fixture();f.config.enabled=true;
  for(const [project,env] of [
    ["demo-filalog-deletion",{}],[undefined,{}],
    [PROJECT_ID,{FUNCTIONS_EMULATOR:"true"}],
    [PROJECT_ID,{FIRESTORE_EMULATOR_HOST:"127.0.0.1:8080"}],
    [PROJECT_ID,{FIREBASE_AUTH_EMULATOR_HOST:"127.0.0.1:9099"}],
    [PROJECT_ID,{FIREBASE_EMULATOR_HUB:"127.0.0.1:4400"}],
    [PROJECT_ID,{GCLOUD_PROJECT:"demo-filalog-deletion"}],
    [PROJECT_ID,{GOOGLE_CLOUD_PROJECT:"other"}],
  ]){
    f.config.project=project;f.config.env=env;
    assert.equal((await f.invoke()).status,503);
  }
  for(const key of ["rateKey","password","firestore","transport"]) assert.equal(f.reads[key],0);
  assert.equal(f.sends.length,0);
});

test("invalid or trivial rate key and missing SMTP password do not initialize Firestore or transport",async()=>{
  const f=fixture();f.config.enabled=true;
  for(const value of [undefined,"x".repeat(64),"ab".repeat(31),"00".repeat(32),"4a".repeat(32)]){
    f.config.rateKey=value;
    assert.throws(()=>parseRateKey(value),/invalid-withdrawal-rate-key/);
    assert.equal((await f.invoke()).status,503);
  }
  assert.deepEqual(parseRateKey(fixtureKey.toUpperCase()),Buffer.from(fixtureKey,"hex"));
  f.config.rateKey=fixtureKey;
  for(const password of ["","   ",undefined]){
    f.config.password=password;
    assert.equal((await f.invoke()).status,503);
  }
  assert.equal(f.reads.firestore,0);assert.equal(f.reads.transport,0);
});

test("enabled binding composes actual public repository, dispatcher and fixed-envelope SMTP adapter only once",async()=>{
  const f=fixture();f.config.enabled=true;
  const input=declaration();
  const first=await f.invoke(input);
  assert.equal(first.status,200);assert.equal(first.body.status,"accepted");
  assert.equal(first.body.confirmation,"smtp-accepted");
  const record=()=>f.db.data.get(`${COLLECTIONS.requests}/${input.requestId}`);
  assert.equal(record().receivedAt,first.body.receivedAt);
  assert.equal(record().customerConfirmation,STATUS.accepted);
  assert.equal(record().supportNotification,STATUS.accepted);
  assert.deepEqual(f.sends.map((mail)=>mail.envelope.to),[[input.email],["support@filalog.de"]]);
  assert.ok(f.sends.every((mail)=>mail.envelope.from==="support@filalog.de"&&mail.text.includes(input.requestId)));
  assert.deepEqual((await f.invoke(input)).body,first.body);
  assert.equal(f.sends.length,2);
  assert.equal(f.reads.rateKey,1);assert.equal(f.reads.password,1);
  assert.equal(f.reads.firestore,1);assert.equal(f.reads.transport,1);
  assert.equal(f.db.data.size,3);
  assert.equal(record().delivery.customer.attempts,1);
  assert.equal(record().delivery.support.attempts,1);
});

test("runtime rechecks explicit release gate and emulator safety after initialization",async()=>{
  const f=fixture();f.config.enabled=true;
  assert.equal((await f.invoke()).status,200);
  f.config.enabled=false;
  assert.equal((await f.invoke()).status,503);
  f.config.enabled=true;f.config.env={FUNCTIONS_EMULATOR:"true"};
  assert.equal((await f.invoke()).status,503);
  assert.equal(f.sends.length,2);assert.equal(f.db.data.size,3);
  assert.equal(f.reads.transport,1);
});

test("failed assembly returns sanitized unavailable response and can initialize later",async()=>{
  const f=fixture();f.config.enabled=true;f.config.failStorage=true;
  const failure=await f.invoke();
  assert.deepEqual(failure.body,{status:"unconfirmed",code:"temporarily-unavailable"});
  assert.equal(failure.status,503);assert.equal(f.sends.length,0);
  assert.equal(f.db.data.size,0);
  assert.doesNotMatch(JSON.stringify(failure),/private diagnostic|fixture-only/);
  f.config.failStorage=false;
  assert.equal((await f.invoke()).status,200);
  assert.equal(f.sends.length,2);
});
