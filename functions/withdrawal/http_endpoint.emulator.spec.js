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
if (
  process.env.GCLOUD_PROJECT !== PROJECT_ID ||
  process.env.FIRESTORE_EMULATOR_HOST !== `${HOST}:${FIRESTORE_PORT}` ||
  process.env.FIREBASE_AUTH_EMULATOR_HOST !== `${HOST}:${AUTH_PORT}`
) {
  throw new Error("Safety stop: use --project demo-filalog-deletion, " +
      "--config firebase.emulator.json, --only auth,firestore.");
}

const {initializeTestEnvironment} = require("@firebase/rules-unit-testing");
const {initializeApp, deleteApp} = require("firebase-admin/app");
const {getFirestore} = require("firebase-admin/firestore");
const {createDirectWithdrawalEndpoint} = require("./endpoint");
const {WITHDRAWAL_PATH} = require("./http_handler");
const {STATUS, RETRY_DELAY_MS} = require("./delivery_state");
const {COLLECTIONS} = require("./firestore_repository");
const {LIMITS, WINDOW_MS, createRateKeyFactory} = require("./rate_limits");

const start = Date.parse("2026-12-18T10:00:00.000Z");
const rateKey = Buffer.alloc(32, 0x37); // Emulator-only fixture.
const verifiedSource = "192.0.2.17"; // Injected demo source, not a production proxy resolver.
const accepted = {status: STATUS.accepted, code: "smtp-accepted"};
const retryable = {status: STATUS.retryable, code: "smtp-temporary-rejection"};

let environment;
let adminApp;
let firestore;
let now;

const declaration = (changes = {}) => ({
  requestId: randomUUID(), name: "Emulator-Testperson",
  contract: "Direktes, kostenloses FilaLog-Konto",
  email: "example@example.test", locale: "de", confirmed: true, ...changes,
});

function endpoint(options = {}) {
  const calls = [];
  const handler = createDirectWithdrawalEndpoint({
    firestore, rateKey, clock: () => now,
    getTrustedSource: () => verifiedSource,
    transport: {send: async (record, kind) => {
      calls.push({id: record.id, kind});
      return accepted;
    }},
    ...options,
  });
  return {handler, calls};
}

async function invoke(handler, input, additionalHeaders = {}) {
  const headers = {"content-type": "application/json", origin: "https://filalog.de",
    ...additionalHeaders};
  const req = {
    method: "POST", path: WITHDRAWAL_PATH, originalUrl: WITHDRAWAL_PATH,
    rawBody: Buffer.from(JSON.stringify(input)),
    get: (name) => headers[name.toLowerCase()],
  };
  const response = {statusCode: null, body: null, headers: {}};
  const res = {
    set(name, value) { response.headers[name.toLowerCase()] = value; return this; },
    status(code) { response.statusCode = code; return this; },
    json(body) { assert.equal(response.body, null); response.body = body; return this; },
  };
  await handler(req, res);
  assert.notEqual(response.statusCode, null);
  return response;
}

describe("Direct withdrawal HTTP controller – local Firestore emulator", {concurrency: false}, () => {
  before(async () => {
    environment = await initializeTestEnvironment({
      projectId: PROJECT_ID,
      firestore: {
        host: HOST, port: FIRESTORE_PORT,
        rules: readFileSync(path.resolve(__dirname, "../../firestore.rules"), "utf8"),
      },
    });
    adminApp = initializeApp({projectId: PROJECT_ID}, "withdrawal-http-emulator");
    firestore = getFirestore(adminApp);
  });

  beforeEach(async () => {
    await environment.clearFirestore();
    now = start;
  });

  after(async () => {
    try {
      if (adminApp) await deleteApp(adminApp);
    } finally {
      if (environment) await environment.cleanup();
    }
  });

  it("accepts, persists, dispatches and returns the same receipt without duplicate sends", async () => {
    const f = endpoint();
    const input = declaration();
    const first = await invoke(f.handler, input);
    assert.equal(first.statusCode, 200);
    assert.deepEqual(first.body, {
      status: "accepted", requestId: input.requestId,
      receivedAt: new Date(start).toISOString(), confirmation: "smtp-accepted",
    });
    const record = (await firestore.collection(COLLECTIONS.requests).doc(input.requestId).get()).data();
    assert.equal(record.name, input.name);
    assert.equal(record.customerConfirmation, STATUS.accepted);
    assert.equal(record.supportNotification, STATUS.accepted);
    assert.equal(record.delivery.customer.attempts, 1);
    now += 1000;
    const repeat = await invoke(f.handler, input);
    assert.deepEqual(repeat.body, first.body);
    assert.deepEqual(f.calls, [
      {id: input.requestId, kind: "customer"}, {id: input.requestId, kind: "support"},
    ]);
    assert.equal((await firestore.collection(COLLECTIONS.requests).get()).size, 1);
  });

  it("persisted receipt survives temporary mail failure and same-ID retry", async () => {
    let customerCalls = 0;
    let supportCalls = 0;
    const f = endpoint({
      transport: {send: async (_, kind) => {
        if (kind === "customer") return ++customerCalls === 1 ? retryable : accepted;
        supportCalls += 1;
        return accepted;
      }},
    });
    const input = declaration();
    const first = await invoke(f.handler, input);
    assert.equal(first.body.status, "accepted");
    assert.equal(first.body.confirmation, "pending");
    now += RETRY_DELAY_MS;
    const repeat = await invoke(f.handler, input);
    assert.equal(repeat.body.receivedAt, first.body.receivedAt);
    assert.equal(repeat.body.confirmation, "smtp-accepted");
    assert.equal(customerCalls, 2);
    assert.equal(supportCalls, 1);
  });

  it("changed same-ID request is rejected without new writes or sends", async () => {
    const f = endpoint();
    const input = declaration();
    await invoke(f.handler, input);
    const before = (await firestore.collection(COLLECTIONS.requests).doc(input.requestId).get()).data();
    const conflict = await invoke(f.handler, {...input, contract: "Andere Leistung"});
    assert.equal(conflict.statusCode, 409);
    assert.deepEqual(conflict.body, {status: "unconfirmed", code: "request-conflict"});
    assert.equal(f.calls.length, 2);
    assert.deepEqual((await firestore.collection(COLLECTIONS.requests).doc(input.requestId).get()).data(),
        before);
  });

  it("unverified source never accepts even when supplied forwarded headers look valid", async () => {
    const f = endpoint({getTrustedSource: () => undefined});
    const result = await invoke(f.handler, declaration(), {"x-forwarded-for": "192.0.2.99"});
    assert.equal(result.statusCode, 503);
    assert.equal(result.body.status, "unconfirmed");
    assert.equal(f.calls.length, 0);
    assert.equal((await firestore.collection(COLLECTIONS.requests).get()).size, 0);
    assert.equal((await firestore.collection(COLLECTIONS.rateLimits).get()).size, 0);
  });

  it("spoofed source header does not bypass the injected verified-source budget", async () => {
    const f = endpoint();
    const sourceKey = createRateKeyFactory(rateKey, verifiedSource)("test@example.test").source;
    const ref = firestore.collection(COLLECTIONS.rateLimits).doc(`source_${sourceKey}`);
    await ref.set({
      schemaVersion: 1,
      events: Array(LIMITS.source).fill(now),
      expiresAt: new Date(now + WINDOW_MS),
    });
    const result = await invoke(f.handler, declaration(), {
      "x-forwarded-for": "192.0.2.99",
      "x-real-ip": "203.0.113.1",
    });
    assert.equal(result.statusCode, 429);
    assert.equal(result.body.code, "rate-limited");
    assert.equal(f.calls.length, 0);
    assert.equal((await firestore.collection(COLLECTIONS.requests).get()).size, 0);
    assert.equal((await firestore.collection(COLLECTIONS.rateLimits).get()).size, 1);
  });
});
