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
const {acceptWithdrawal} = require("./intake");
const {COLLECTIONS, createFirestoreWithdrawalRepository} = require("./firestore_repository");
const {createWithdrawalDeliveryRepository} = require("./delivery_repository");
const {createWithdrawalMaintenance} = require("./maintenance");
const {CLEANUP_GRACE_MS} = require("./maintenance_repository");
const {STATUS, LEASE_MS, RETRY_DELAY_MS} = require("./delivery_state");
const {WINDOW_MS} = require("./rate_limits");

const start = Date.parse("2026-12-18T10:00:00.000Z");
const rateKey = Buffer.alloc(32, 0x45); // Emulator fixture only.
const accepted = {status: STATUS.accepted, code: "smtp-accepted"};
const retryable = {status: STATUS.retryable, code: "smtp-temporary-rejection"};
const failed = {status: STATUS.failed, code: "smtp-permanent-rejection"};
const uncertain = {status: STATUS.uncertain, code: "smtp-ambiguous"};
let environment;
let adminApp;
let firestore;
let now;
let delivery;

function recordRef(id) { return firestore.collection(COLLECTIONS.requests).doc(id); }
function rates() { return firestore.collection(COLLECTIONS.rateLimits); }
function worker(options = {}) {
  const calls = [];
  const maintenance = createWithdrawalMaintenance({
    firestore, clock: () => now,
    transport: {send: async (record, kind) => { calls.push({id: record.id, kind}); return accepted; }},
    ...options,
  });
  return {maintenance, calls};
}

async function submit(changes = {}, sourceAddress = "192.0.2.1") {
  const input = {requestId: randomUUID(), name: "Emulator-Testperson",
    contract: "Direktes kostenloses FilaLog-Konto", email: "test@example.test", locale: "de",
    confirmed: true, ...changes};
  const repository = createFirestoreWithdrawalRepository({firestore, rateKey, sourceAddress});
  return acceptWithdrawal(input, {repository, clock: () => new Date(now)});
}

async function finish(id, kind, outcome) {
  const claim = await delivery.claim(id, kind);
  assert.ok(claim.leaseToken);
  assert.equal((await delivery.finish(id, kind, claim.leaseToken, outcome)).committed, true);
}

function original(record) {
  const {customerConfirmation, supportNotification, delivery: unused, ...rest} = record;
  return rest;
}

describe("Direct withdrawal maintenance – local Firestore emulator", {concurrency: false}, () => {
  before(async () => {
    environment = await initializeTestEnvironment({projectId: PROJECT_ID,
      firestore: {host: HOST, port: FIRESTORE_PORT,
        rules: readFileSync(path.resolve(__dirname, "../../firestore.rules"), "utf8")}});
    adminApp = initializeApp({projectId: PROJECT_ID}, "withdrawal-maintenance-emulator");
    firestore = getFirestore(adminApp);
  });
  beforeEach(async () => {
    await environment.clearFirestore();
    now = start;
    delivery = createWithdrawalDeliveryRepository({firestore, clock: () => now});
  });
  after(async () => {
    try { if (adminApp) await deleteApp(adminApp); }
    finally { if (environment) await environment.cleanup(); }
  });

  it("recovers pending declarations in bounded batches without altering original content", async () => {
    const records = await Promise.all([submit({email: "one@example.test"}),
      submit({email: "two@example.test"}), submit({email: "three@example.test"})]);
    const {maintenance, calls} = worker();
    assert.equal((await maintenance.recover({limit: 2})).processed, 2);
    assert.equal(calls.length, 4);
    assert.equal((await maintenance.recover({limit: 2})).processed, 1);
    assert.equal((await maintenance.recover()).processed, 0);
    for (const record of records) {
      const stored = (await recordRef(record.id).get()).data();
      assert.deepEqual(original(stored), original(record));
      assert.equal(stored.customerConfirmation, STATUS.accepted);
      assert.equal(stored.supportNotification, STATUS.accepted);
      assert.equal(calls.filter((call) => call.id === record.id).length, 2);
    }
  });

  it("concurrent recovery workers cannot repeat an accepted SMTP submission", async () => {
    const record = await submit();
    const {maintenance, calls} = worker();
    await Promise.all([maintenance.recover(), maintenance.recover()]);
    assert.equal(calls.filter((call) => call.kind === "customer").length, 1);
    assert.equal(calls.filter((call) => call.kind === "support").length, 1);
    assert.equal((await recordRef(record.id).get()).data().customerConfirmation, STATUS.accepted);
  });

  it("real due-time queries only recover definite temporary failures after the cooldown", async () => {
    const record = await submit();
    await finish(record.id, "customer", retryable);
    await finish(record.id, "support", accepted);
    const {maintenance, calls} = worker();
    now += RETRY_DELAY_MS - 1;
    assert.equal((await maintenance.recover()).processed, 0);
    now += 1;
    assert.equal((await maintenance.recover()).processed, 1);
    assert.deepEqual(calls, [{id: record.id, kind: "customer"}]);
    assert.equal((await recordRef(record.id).get()).data().delivery.customer.attempts, 2);
  });

  it("expired lease becomes uncertain, with no second SMTP call and private review ID", async () => {
    const record = await submit();
    const claim = await delivery.claim(record.id, "customer");
    await finish(record.id, "support", accepted);
    const {maintenance, calls} = worker();
    assert.equal((await maintenance.recover()).processed, 0);
    now += LEASE_MS;
    assert.equal((await maintenance.recover()).results[0].customerConfirmation, STATUS.uncertain);
    assert.equal((await delivery.finish(record.id, "customer", claim.leaseToken, accepted)).committed, false);
    assert.deepEqual(calls, []);
    assert.equal((await maintenance.recover()).processed, 0);
    assert.deepEqual((await maintenance.review({kind: "customer", status: STATUS.uncertain})).ids, [record.id]);
  });

  it("operator review uses bounded pages and does not send terminal messages", async () => {
    const records = [await submit(), await submit(), await submit()];
    for (const r of records) {
      await finish(r.id, "customer", failed);
      await finish(r.id, "support", uncertain);
    }
    const {maintenance, calls} = worker();
    const page = await maintenance.review({kind: "customer", status: STATUS.failed, limit: 2});
    assert.equal(page.ids.length, 2);
    assert.equal(page.nextAfterId, page.ids[1]);
    const next = await maintenance.review({kind: "customer", status: STATUS.failed, limit: 2,
      afterId: page.nextAfterId});
    assert.equal(next.ids.length, 1);
    assert.deepEqual(new Set([...page.ids, ...next.ids]), new Set(records.map((r) => r.id)));
    assert.equal(next.nextAfterId, null);
    assert.equal((await maintenance.review({kind: "support", status: STATUS.uncertain})).ids.length, 3);
    assert.equal((await maintenance.recover()).processed, 0);
    assert.deepEqual(calls, []);
  });

  it("cleanup respects Firestore Timestamp expiry, grace and limits; never deletes declarations", async () => {
    const old = await submit();
    now += WINDOW_MS + CLEANUP_GRACE_MS - 1;
    const fresh = await submit({email: "fresh@example.test"}, "192.0.2.2");
    const {maintenance, calls} = worker({transport: undefined});
    assert.equal((await maintenance.cleanup()).deleted, 0);
    now += 1;
    assert.equal((await maintenance.cleanup({limit: 1})).deleted, 1);
    assert.equal((await maintenance.cleanup({limit: 1})).deleted, 1);
    assert.equal((await maintenance.cleanup()).deleted, 0);
    assert.equal((await rates().get()).size, 2);
    assert.deepEqual((await recordRef(old.id).get()).data(), old);
    assert.deepEqual((await recordRef(fresh.id).get()).data(), fresh);
    assert.deepEqual(calls, []);
  });

  it("a counter refreshed after the cleanup query is preserved by the real transaction", async () => {
    const older = await submit();
    now += WINDOW_MS + CLEANUP_GRACE_MS;
    let refreshed;
    const wrapped = {
      collection: (...args) => firestore.collection(...args),
      async runTransaction(...args) {
        if (!refreshed) refreshed = await submit();
        return firestore.runTransaction(...args);
      },
    };
    const {maintenance} = worker({firestore: wrapped, transport: undefined});
    const result = await maintenance.cleanup();
    assert.equal(result.scanned, 2);
    assert.equal(result.retained, 2);
    assert.equal(result.deleted, 0);
    const counters = await rates().get();
    assert.equal(counters.size, 2);
    for (const counter of counters.docs) {
      assert.deepEqual(counter.data().events, [now]);
      assert.equal(counter.data().expiresAt.toMillis(), now + WINDOW_MS);
    }
    assert.deepEqual((await recordRef(older.id).get()).data(), older);
    assert.deepEqual((await recordRef(refreshed.id).get()).data(), refreshed);
  });
});
