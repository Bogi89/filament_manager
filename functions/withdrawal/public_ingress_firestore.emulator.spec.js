"use strict";

const assert = require("node:assert/strict");
const {randomUUID} = require("node:crypto");
const {readFileSync} = require("node:fs");
const path = require("node:path");
const {describe, it, before, beforeEach, after} = require("node:test");

const PROJECT_ID = "demo-filalog-deletion";
const HOST = "127.0.0.1";
const FIRESTORE_PORT = 8080;
const AUTH_PORT = 9099;
if (process.env.GCLOUD_PROJECT !== PROJECT_ID ||
    process.env.FIRESTORE_EMULATOR_HOST !== `${HOST}:${FIRESTORE_PORT}` ||
    process.env.FIREBASE_AUTH_EMULATOR_HOST !== `${HOST}:${AUTH_PORT}`) {
  throw new Error("Safety stop: use --project demo-filalog-deletion, " +
    "--config firebase.emulator.json, --only auth,firestore.");
}

const {initializeTestEnvironment, assertFails} = require("@firebase/rules-unit-testing");
const {initializeApp, deleteApp} = require("firebase-admin/app");
const {getFirestore} = require("firebase-admin/firestore");
const {acceptWithdrawal} = require("./intake");
const {COLLECTIONS, createFirestoreWithdrawalRepository} = require("./firestore_repository");
const {createPublicWithdrawalRepository} = require("./public_repository");
const {createPublicWithdrawalEndpoint} = require("./public_endpoint");
const {createWithdrawalMaintenance} = require("./maintenance");
const {CLEANUP_GRACE_MS} = require("./maintenance_repository");
const {GLOBAL_RATE_ID, GLOBAL_LIMITS, GLOBAL_SCHEMA_VERSION, DAY_MS} = require("./public_rate_limits");
const {WINDOW_MS, LIMITS, createRecipientRateKeyFactory} = require("./rate_limits");
const {WITHDRAWAL_PATH} = require("./http_handler");
const {STATUS} = require("./delivery_state");

const start = Date.parse("2026-12-18T10:00:00.000Z");
const rateKey = Buffer.alloc(32, 0x4a); // Emulator fixture only.
const declaration = (changes = {}) => ({requestId: randomUUID(), name: "Emulator-Testperson",
  contract: "Direktes kostenloses FilaLog-Konto", email: "test@example.test", locale: "de",
  confirmed: true, ...changes});
const globalState = (events) => ({schemaVersion: GLOBAL_SCHEMA_VERSION, events,
  expiresAt: new Date(Math.max(...events) + DAY_MS)});
let environment;
let adminApp;
let firestore;
let now;
const records = () => firestore.collection(COLLECTIONS.requests);
const limits = () => firestore.collection(COLLECTIONS.rateLimits);
const globalRef = () => limits().doc(GLOBAL_RATE_ID);
const recipientId = (email) => `recipient_${createRecipientRateKeyFactory(rateKey)(email)}`;

function submit(input) {
  return acceptWithdrawal(input, {repository: createPublicWithdrawalRepository({firestore, rateKey}),
    clock: () => new Date(now)});
}

function endpoint() {
  const calls = [];
  const handler = createPublicWithdrawalEndpoint({firestore, rateKey, clock: () => now,
    transport: {send: async (record, kind) => { calls.push({id: record.id, kind});
      return {status: STATUS.accepted, code: "smtp-accepted"}; }}});
  return {handler, calls};
}

async function invoke(handler, input, forgedAddress = "192.0.2.1") {
  const req = {method: "POST", path: WITHDRAWAL_PATH, originalUrl: WITHDRAWAL_PATH,
    rawBody: Buffer.from(JSON.stringify(input)), ip: forgedAddress,
    get(name) { return {"content-type": "application/json", origin: "https://filalog.de",
      "x-forwarded-for": forgedAddress, "x-real-ip": forgedAddress}[name]; }};
  const result = {statusCode: null, body: null, headers: {}};
  const res = {set(name, value) { result.headers[name.toLowerCase()] = value; return this; },
    status(code) { result.statusCode = code; return this; },
    json(body) { assert.equal(result.body, null); result.body = body; return this; }};
  await handler(req, res);
  return result;
}

describe("IP-independent withdrawal ingress – local Firestore emulator", {concurrency: false}, () => {
  before(async () => {
    environment = await initializeTestEnvironment({projectId: PROJECT_ID,
      firestore: {host: HOST, port: FIRESTORE_PORT,
        rules: readFileSync(path.resolve(__dirname, "../../firestore.rules"), "utf8")}});
    adminApp = initializeApp({projectId: PROJECT_ID}, "withdrawal-public-ingress-emulator");
    firestore = getFirestore(adminApp);
  });
  beforeEach(async () => { await environment.clearFirestore(); now = start; });
  after(async () => {
    try { if (adminApp) await deleteApp(adminApp); }
    finally { if (environment) await environment.cleanup(); }
  });

  it("accepts and dispatches once without recording a source address; retries preserve receipt", async () => {
    const f = endpoint(); const input = declaration();
    const first = await invoke(f.handler, input);
    assert.equal(first.statusCode, 200); assert.equal(first.body.confirmation, "smtp-accepted");
    now += 1;
    assert.deepEqual((await invoke(f.handler, input, "203.0.113.9")).body, first.body);
    assert.equal(f.calls.length, 2);
    const rateDocs = await limits().get();
    assert.deepEqual(new Set(rateDocs.docs.map((d) => d.id)), new Set([GLOBAL_RATE_ID, recipientId(input.email)]));
    assert.deepEqual((await globalRef().get()).data().events, [start]);
    const record = (await records().doc(input.requestId).get()).data();
    assert.ok(!JSON.stringify(record).includes("192.0.2.1"));
    assert.ok(!JSON.stringify(record).includes("203.0.113.9"));
    assert.equal(record.receivedAt, first.body.receivedAt);
  });

  it("different endpoint instances and forged headers share one atomic hourly budget", async () => {
    await globalRef().set(globalState(Array(GLOBAL_LIMITS.hour - 1).fill(start)));
    const a = endpoint(); const b = endpoint();
    const results = await Promise.all([
      invoke(a.handler, declaration({email: "one@example.test"}), "192.0.2.1"),
      invoke(b.handler, declaration({email: "two@example.test"}), "203.0.113.2"),
    ]);
    assert.deepEqual(results.map((r) => r.statusCode).sort(), [200, 429]);
    const rejected = results.find((r) => r.statusCode === 429);
    assert.deepEqual(rejected.body, {status: "unconfirmed", code: "rate-limited"});
    assert.equal(rejected.headers["retry-after"], "3600");
    assert.equal(a.calls.length + b.calls.length, 2);
    assert.equal((await records().get()).size, 1);
    assert.equal((await limits().get()).size, 2);
    assert.equal((await globalRef().get()).data().events.length, GLOBAL_LIMITS.hour);
  });

  it("daily limit applies across hours and accepted same-ID retries remain available", async () => {
    const f = endpoint(); const input = declaration();
    const first = await invoke(f.handler, input);
    await globalRef().set(globalState(Array.from({length: GLOBAL_LIMITS.day}, (_, i) =>
      start - 4 * WINDOW_MS + Math.floor(i / 25) * WINDOW_MS)));
    const rejected = await invoke(f.handler, declaration({email: "other@example.test"}));
    assert.equal(rejected.statusCode, 429); assert.equal(rejected.headers["retry-after"], "72000");
    assert.deepEqual((await invoke(f.handler, input)).body, first.body);
    assert.equal(f.calls.length, 2);
    now = start - 4 * WINDOW_MS + DAY_MS;
    assert.equal((await invoke(f.handler, declaration({email: "other@example.test"}))).statusCode, 200);
    assert.equal((await globalRef().get()).data().events.length, 76);
  });

  it("legacy recipient budget is shared with IP-independent mode without charging rejected global writes", async () => {
    const legacy = createFirestoreWithdrawalRepository({firestore, rateKey, sourceAddress: "192.0.2.4"});
    for (let i = 0; i < LIMITS.recipient; i++) {
      await acceptWithdrawal(declaration(), {repository: legacy, clock: () => new Date(now)});
    }
    const result = await invoke(endpoint().handler, declaration({email: "TEST@example.test"}), "203.0.113.5");
    assert.equal(result.statusCode, 429);
    assert.equal((await globalRef().get()).exists, false);
    assert.equal((await records().get()).size, LIMITS.recipient);
  });

  it("real cleanup preserves the global budget through its longer window and deletes only expired counters", async () => {
    const record = await submit(declaration());
    const maintenance = createWithdrawalMaintenance({firestore, clock: () => now});
    now += WINDOW_MS + CLEANUP_GRACE_MS;
    assert.equal((await maintenance.cleanup()).deleted, 1);
    assert.equal((await globalRef().get()).exists, true);
    now = start + DAY_MS + CLEANUP_GRACE_MS - 1;
    assert.equal((await maintenance.cleanup()).deleted, 0);
    now++;
    assert.equal((await maintenance.cleanup()).deleted, 1);
    assert.equal((await globalRef().get()).exists, false);
    assert.deepEqual((await records().doc(record.id).get()).data(), record);
  });

  it("anonymous and signed-in clients cannot inspect or reset the shared global counter", async () => {
    await globalRef().set(globalState([start]));
    for (const client of [environment.unauthenticatedContext().firestore(),
      environment.authenticatedContext("test-user").firestore()]) {
      const ref = client.collection(COLLECTIONS.rateLimits).doc(GLOBAL_RATE_ID);
      await assertFails(ref.get());
      await assertFails(ref.set({schemaVersion: GLOBAL_SCHEMA_VERSION, events: [], expiresAt: new Date(start)}));
      await assertFails(ref.delete());
    }
    assert.deepEqual((await globalRef().get()).data().events, [start]);
  });
});
