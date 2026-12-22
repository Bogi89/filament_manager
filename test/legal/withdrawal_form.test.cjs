"use strict";
const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");
const {pathToFileURL} = require("node:url");
const {test, before} = require("node:test");
const {normalizeWithdrawalRequest} = require("../../functions/withdrawal/request");
const {createPreviewServer} = require("../../tools/filalog_emulator/withdrawal_form_preview");
const ROOT = path.resolve(__dirname, "../../web/withdrawal/form");
const read = (file) => fs.readFileSync(path.join(ROOT, file), "utf8");
let model, client, copies, config;
const ID = "01234567-89ab-4cde-8f01-23456789abcd";
const ID2 = "abcdef01-2345-4678-9abc-0123456789ab";
const time = "2026-12-18T12:00:00.000Z";
const input = {name: "Testperson", contract: "Direktes FilaLog-Konto", email: "test@example.test"};
const ok = (confirmation = "smtp-accepted", changes = {}) => ({httpStatus: 200,
  body: {status: "accepted", requestId: ID, receivedAt: time, confirmation, ...changes}});
const rejection = (httpStatus, code, field, retryAfter) => ({httpStatus,
  body: {status: "unconfirmed", code, ...(field ? {field} : {})}, retryAfter});

before(async () => {
  const load = (name) => import(pathToFileURL(path.join(ROOT, name)).href);
  [model, client, copies, config] = await Promise.all([load("model.mjs"), load("client.mjs"), load("copy.mjs"), load("config.mjs")]);
});

function flowFixture(outcomes = [ok()], ids = [ID]) {
  const calls = [];
  let generated = 0;
  const flow = model.createWithdrawalFlow({createId: () => ids[generated++],
    send: async (payload) => {
      calls.push(payload);
      const result = outcomes.shift();
      if (typeof result === "function") return result(payload);
      if (result instanceof Error) throw result;
      return result;
    }});
  return {flow, calls, get generated() { return generated; }};
}

test("de/en translations cover all visible labels and dynamic states, with unambiguous confirmation", () => {
  const {de,en} = copies.copy;
  assert.deepEqual(Object.keys(de).sort(), Object.keys(en).sort());
  for (const match of read("index.html").matchAll(/data-copy="([^"]+)"/g)) {
    assert.equal(typeof de[match[1]], "string"); assert.equal(typeof en[match[1]], "string");
  }
  assert.equal(de.title, "Vertrag widerrufen"); assert.equal(de.confirm, "Widerruf bestätigen");
  assert.equal(en.title, "Withdraw from contract"); assert.equal(en.confirm, "Confirm withdrawal");
  assert.match(de.preview, /TESTUMGEBUNG/); assert.match(en.preview, /TEST ENVIRONMENT/);
});

test("published source is disabled with fallback, no uncontrolled native submit or PII names", () => {
  assert.equal(config.mode, "disabled");
  const html = read("index.html");
  assert.match(html, /form-action 'none'/);
  assert.match(html, /id="entry"[^>]*hidden/);
  assert.match(html, /id="entry-fields" disabled/);
  assert.match(html, /id="confirm-button"[^>]*disabled/);
  assert.match(html, /href="mailto:support@filalog.de"/);
  const fields = [...html.matchAll(/<(?:input|textarea)\b[^>]*>/g)].map((m) => m[0]);
  assert.equal(fields.length, 3);
  assert.ok(fields.every((tag) => /\brequired\b/.test(tag) && !/\bname=/.test(tag)));
  assert.doesNotMatch(html, /src="https?:/);
  assert.doesNotMatch(read("form.mjs"), /innerHTML|sessionStorage|document\.cookie/);
  assert.deepEqual([...read("form.mjs").matchAll(/localStorage\.setItem\(([^)]+)\)/g)].map((m) => m[1]), ['"filalog-language", lang']);
});

test("language query takes priority without requiring persisted language", () => {
  assert.equal(model.initialLanguage({requested: "en", saved: "de", browser: "de-DE"}), "en");
  assert.equal(model.initialLanguage({requested: "other", saved: "de", browser: "en-US"}), "de");
  assert.equal(model.initialLanguage({requested: null, saved: null, browser: "en-GB"}), "en");
  assert.equal(model.initialLanguage({browser: "de-DE"}), "de");
});

test("browser validation matches server normalization for Unicode and IDN addresses", () => {
  const raw = {name: "  A\u0308nne 😀  ", contract: "  Vertrag\r\nTeil  ", email: "  Änne+Tag@bücher.example  "};
  const validation = model.validateFields(raw);
  assert.deepEqual(validation.errors, []);
  const server = normalizeWithdrawalRequest({requestId: ID, ...raw, locale: "de", confirmed: true});
  assert.deepEqual(validation.values, {name: server.name, contract: server.contract, email: server.email});
  assert.equal(validation.values.email, "Änne+Tag@xn--bcher-kva.example");
});

test("client validation rejects invalid fields and aligns with backend size and control limits", () => {
  assert.deepEqual(model.validateFields({}).errors, ["name", "contract", "email"]);
  for (const change of [{name: "a".repeat(161)}, {name: "A\nB"}, {contract: "a".repeat(601)},
    {contract: "A\u0000B"}, {email: "bad@example"}, {email: "a..b@example.test"},
    {email: "a@example.test\r\nBcc: other@example.test"}, {email: "a@example.test/other"}]) {
    const field = Object.keys(change)[0];
    assert.ok(model.validateFields({...input, ...change}).errors.includes(field));
    assert.throws(() => normalizeWithdrawalRequest({requestId: ID, ...input, ...change, confirmed: true, locale: "en"}));
  }
  assert.equal(model.validateFields({...input, name: "😀".repeat(160), contract: "😀".repeat(600)}).errors.length, 0);
});

test("review and editing never send a declaration, final confirmation sends only whitelisted fields", async () => {
  const f = flowFixture();
  assert.equal(f.flow.state().phase, "editing");
  assert.deepEqual(f.flow.review({...input, extra: "ignored"}).errors, []);
  assert.equal(f.flow.state().phase, "review"); assert.equal(f.calls.length, 0);
  f.flow.edit(); f.flow.review({...input, contract: "Revised contract"});
  assert.equal(f.calls.length, 0); assert.equal(f.generated, 0);
  const result = await f.flow.submit("de");
  assert.equal(result.phase, "accepted"); assert.equal(f.generated, 1);
  assert.deepEqual(f.calls, [{requestId: ID, ...input, contract: "Revised contract", locale: "de", confirmed: true}]);
  assert.equal(result.receipt.receivedAt, time);
});

test("double confirmation while sending produces only one submission", async () => {
  let release;
  const f = flowFixture([() => new Promise((resolve) => { release = resolve; })]);
  f.flow.review(input);
  const pending = f.flow.submit("de");
  assert.equal(f.flow.state().phase, "sending");
  await f.flow.submit("en"); f.flow.edit();
  assert.equal(f.calls.length, 1); assert.equal(f.generated, 1);
  release(ok()); await pending;
  assert.equal(f.flow.state().phase, "accepted");
  await f.flow.submit("de"); assert.equal(f.calls.length, 1);
});

test("network error freezes same UUID and original language on explicit retry", async () => {
  const f = flowFixture([new Error("network unavailable"), ok()]);
  f.flow.review(input); await f.flow.submit("de");
  assert.equal(f.flow.state().phase, "unconfirmed");
  assert.equal(f.flow.canRetry(), true);
  assert.equal(f.flow.edit().phase, "unconfirmed");
  await f.flow.submit("en");
  assert.equal(f.calls.length, 2); assert.equal(f.generated, 1);
  assert.strictEqual(f.calls[0], f.calls[1]);
  assert.equal(f.calls[1].locale, "de"); assert.equal(f.flow.state().phase, "accepted");
});

test("rate limit stays unconfirmed, retains request identity, and exposes only bounded retry hint", async () => {
  const f = flowFixture([rejection(429, "rate-limited", null, 3600), ok()]);
  f.flow.review(input); const s = await f.flow.submit("en");
  assert.equal(s.phase, "unconfirmed"); assert.equal(s.receipt, null);
  assert.equal(s.issue.retryAfter, 3600);
  await f.flow.submit("en"); assert.strictEqual(f.calls[0], f.calls[1]);
});

test("conflict with existing reference is not converted into a new submission", async () => {
  const f = flowFixture([rejection(409, "request-conflict")]);
  f.flow.review(input); await f.flow.submit("en");
  assert.equal(f.flow.state().phase, "unconfirmed"); assert.equal(f.flow.canRetry(), false);
  await f.flow.submit("en"); f.flow.edit();
  assert.equal(f.calls.length, 1); assert.equal(f.generated, 1);
});

test("definitive first validation rejection allows deliberate correction with a fresh ID", async () => {
  const f = flowFixture([rejection(400, "invalid-request", "email"), ok("smtp-accepted", {requestId: ID2})], [ID,ID2]);
  f.flow.review(input); await f.flow.submit("de");
  assert.equal(f.flow.state().phase, "correctable");
  f.flow.edit(); f.flow.review({...input, email: "another@example.test"});
  await f.flow.submit("de"); assert.equal(f.flow.state().phase, "accepted");
  assert.equal(f.calls[0].requestId, ID); assert.equal(f.calls[1].requestId, ID2);
});

test("a validation error after uncertain transmission does not unlock a new payload", async () => {
  const f = flowFixture([new Error("uncertain"), rejection(400, "invalid-request", "email")]);
  f.flow.review(input); await f.flow.submit("de"); await f.flow.submit("en");
  assert.equal(f.flow.state().phase, "unconfirmed");
  assert.equal(f.flow.edit().phase, "unconfirmed"); assert.strictEqual(f.calls[0],f.calls[1]);
});

test("unavailable secure UUID never sends any request", async () => {
  const f = flowFixture([], ["not-a-uuid"]);
  f.flow.review(input); const result = await f.flow.submit("de");
  assert.equal(result.phase, "review"); assert.equal(result.issue.code, "id-error"); assert.equal(f.calls.length, 0);
});

test("invalid receipts never claim acceptance", async () => {
  for (const result of [ok("unknown"), ok("pending", {requestId: ID2}), ok("pending", {receivedAt: "yesterday"}),
    {httpStatus: 503, body: ok().body}, {httpStatus: 200, body: {status: "accepted"}}, null]) {
    const f = flowFixture([result]); f.flow.review(input);
    const state = await f.flow.submit("de"); assert.equal(state.phase, "unconfirmed"); assert.equal(state.receipt, null);
  }
});

test("confirmed receipt persists through status-refresh failure and unchanged timestamp on recovery", async () => {
  const f = flowFixture([ok("pending"), new Error("offline"), ok("smtp-accepted", {receivedAt: "2026-12-18T13:00:00.000Z"}), ok()]);
  f.flow.review(input);
  let result = await f.flow.submit("de"); assert.equal(result.receipt.confirmation, "pending");
  result = await f.flow.submit("en"); assert.equal(result.phase,"accepted"); assert.equal(result.receipt.receivedAt,time);
  assert.equal(result.receipt.confirmation,"pending");
  result = await f.flow.submit("en"); assert.equal(result.receipt.receivedAt,time); assert.equal(result.receipt.confirmation,"pending");
  result = await f.flow.submit("en"); assert.equal(result.receipt.confirmation,"smtp-accepted");
  assert.equal(f.generated,1); assert.ok(f.calls.every((p)=>p===f.calls[0]));
});

test("download text contains the confirmed original content, timestamp and distinct SMTP state with test label", async () => {
  const f = flowFixture([ok("not-confirmed")]); f.flow.review({...input, contract: "first\nsecond"});
  const s = await f.flow.submit("en");
  const text = model.receiptText({payload: s.payload, receipt: s.receipt, strings: copies.copy.de, preview: true});
  assert.match(text, /^TESTNACHWEIS/); assert.ok(text.includes(ID)); assert.ok(text.includes(time));
  assert.ok(text.includes(s.payload.contract)); assert.ok(text.includes(input.email));
  assert.ok(text.includes(copies.copy.de.declaration)); assert.ok(text.includes(copies.copy.de.mailUnconfirmed));
  assert.ok(!text.includes(copies.copy.de.mailAccepted));
});

test("transport uses fixed same-origin POST, no cookies, no redirect, no query or repeated fetch", async () => {
  const calls = [];
  const send = client.createWithdrawalClient({fetchImpl: async (url, opts) => {
    calls.push({url, opts}); return new Response(JSON.stringify(ok().body), {status: 200, headers: {"content-type":"application/json"}});
  }});
  const payload = {requestId:ID,...input,locale:"de",confirmed:true};
  assert.equal((await send(payload)).httpStatus,200); assert.equal(calls.length,1);
  const {url,opts}=calls[0]; assert.equal(url,"/api/withdrawal"); assert.equal(opts.method,"POST");
  assert.equal(opts.credentials,"omit"); assert.equal(opts.redirect,"error"); assert.equal(opts.cache,"no-store");
  assert.equal(opts.referrerPolicy,"no-referrer"); assert.deepEqual(JSON.parse(opts.body),payload);
});

test("only explicit isolated preview permits existing same-origin gateway credentials", async () => {
  const calls = [];
  const fetchImpl = async (url, opts) => {
    calls.push({url, opts});
    return new Response(JSON.stringify(ok().body), {status:200, headers:{"content-type":"application/json"}});
  };
  const payload = {requestId:ID,...input,locale:"de",confirmed:true};
  for (const [options, expected] of [[{}, "omit"], [{preview:false}, "omit"], [{preview:true}, "same-origin"]]) {
    const send = client.createWithdrawalClient({...options, fetchImpl});
    assert.equal((await send(payload)).httpStatus,200);
    const {url,opts}=calls.at(-1);
    assert.equal(url,"/api/withdrawal"); assert.equal(opts.credentials,expected);
    assert.equal(opts.redirect,"error"); assert.equal(opts.cache,"no-store");
    assert.equal(opts.referrerPolicy,"no-referrer"); assert.deepEqual(JSON.parse(opts.body),payload);
  }
  assert.throws(() => client.createWithdrawalClient({preview:"true"}), /invalid-withdrawal-client/);
  assert.match(read("form.mjs"), /import \{mode\} from "\.\/config\.mjs"/);
  assert.match(read("form.mjs"), /const preview = mode === "preview";/);
  assert.match(read("form.mjs"), /send: createWithdrawalClient\(\{preview\}\)/);
  assert.equal(config.mode, "disabled");
});

test("preview and live treat gateway redirect failures as unknown without automatic resubmission", async () => {
  for (const preview of [false,true]) {
    let calls=0;
    const send=client.createWithdrawalClient({preview,fetchImpl:async(_url,opts)=>{
      calls++; assert.equal(opts.redirect,"error"); throw new TypeError("fetch rejected a redirect");
    }});
    assert.deepEqual(await send({requestId:ID,...input,locale:"de",confirmed:true}),
      {httpStatus:0,body:null,retryAfter:null});
    assert.equal(calls,1);
  }
});

test("transport refuses HTML fallback, large response and bad JSON without fabricating a receipt", async () => {
  for (const response of [new Response("<html>app shell</html>",{headers:{"content-type":"text/html"}}),
    new Response("x".repeat(4097),{headers:{"content-type":"application/json"}}),
    new Response("bad-json",{headers:{"content-type":"application/json"}})]) {
    const send=client.createWithdrawalClient({fetchImpl:async()=>response});
    assert.equal((await send({})).body,null);
  }
});

test("transport timeout is unknown outcome without automatic retry", async () => {
  let calls=0;
  const send=client.createWithdrawalClient({timeoutMs:10,fetchImpl:async(_url,opts)=>{
    calls++; return new Promise((_,reject)=>opts.signal.addEventListener("abort",()=>reject(new Error("aborted")),{once:true}));
  }});
  assert.deepEqual(await send({}),{httpStatus:0,body:null,retryAfter:null}); assert.equal(calls,1);
});

test("transport parses only bounded numeric retry hint", async () => {
  for (const [value,expected] of [["3600",3600],["86400",86400],["86401",null],["invalid",null]]) {
    const send=client.createWithdrawalClient({fetchImpl:async()=>new Response(JSON.stringify(rejection(429,"rate-limited").body),
      {status:429,headers:{"content-type":"application/json","retry-after":value}})});
    assert.equal((await send({})).retryAfter,expected);
  }
});

async function preview(scenario, callback) {
  const server=createPreviewServer({scenario});
  await new Promise((resolve,reject)=>{server.once("error",reject); server.listen(0,"127.0.0.1",resolve);});
  const base=`http://127.0.0.1:${server.address().port}`;
  try { await callback(base); } finally {
    await new Promise((resolve)=>{server.close(resolve); server.closeAllConnections();});
  }
}
function post(base, payload) { return fetch(base+"/api/withdrawal",{method:"POST",headers:{"content-type":"application/json"},body:JSON.stringify(payload)}); }
const declaration = (changes={})=>({requestId:ID,...input,locale:"de",confirmed:true,...changes});

test("isolated preview exposes test mode while disabled source does not accept POST", async () => {
  await preview("disabled",async(base)=>{
    assert.match(await (await fetch(base+"/withdrawal/form/config.mjs")).text(),/mode = "disabled"/);
    assert.equal((await post(base,declaration())).status,404);
  });
  await preview("accepted",async(base)=>{
    assert.match(await (await fetch(base+"/withdrawal/form/config.mjs")).text(),/mode = "preview"/);
    const page=await fetch(base+"/withdrawal/form/"); assert.equal(page.status,200); assert.match(await page.text(),/TESTUMGEBUNG/);
    const denied=await post(base,declaration({email:"test@example.com"}));
    assert.equal(denied.status,400); assert.equal((await denied.json()).field,"email");
  });
});

test("local preview simulates lost confirmation and returns same receipt on explicit same-ID retry", async () => {
  await preview("retry",async(base)=>{
    const payload=declaration(); assert.equal((await post(base,payload)).status,503);
    const second=await post(base,payload); const receipt=await second.json(); assert.equal(second.status,200);
    assert.equal(receipt.requestId,ID); assert.equal(receipt.confirmation,"smtp-accepted");
    assert.deepEqual(await (await post(base,payload)).json(),receipt);
    assert.equal((await post(base,declaration({contract:"changed"}))).status,409);
  });
});

test("local preview simulates pending and uncertain email without losing accepted receipt", async () => {
  for (const [scenario,confirmation] of [["pending","pending"],["uncertain","not-confirmed"]]) {
    await preview(scenario,async(base)=>{
      const res=await post(base,declaration()); assert.equal(res.status,200); assert.equal((await res.json()).confirmation,confirmation);
    });
  }
});
