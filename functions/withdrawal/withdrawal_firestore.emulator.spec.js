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
  throw new Error(
      "Safety stop: use --project demo-filalog-deletion, " +
      "--config firebase.emulator.json, --only auth,firestore.",
  );
}

const {
  initializeTestEnvironment, assertFails,
} = require("@firebase/rules-unit-testing");
const {initializeApp, deleteApp} = require("firebase-admin/app");
const {getFirestore} = require("firebase-admin/firestore");
const {acceptWithdrawal} = require("./intake");
const {LIMITS, WINDOW_MS} = require("./rate_limits");
const {
  COLLECTIONS, createFirestoreWithdrawalRepository,
} = require("./firestore_repository");

const rateKey = Buffer.alloc(32, 0x71); // Emulator-only fixture.
const now = Date.parse("2026-12-18T09:00:00.000Z");
const request = (changes = {}) => ({
  requestId: randomUUID(),
  name: "Emulator-Testperson",
  contract: "Direktes, kostenloses FilaLog-Konto",
  email: "withdrawal@example.test",
  locale: "de",
  confirmed: true,
  ...changes,
});

let environment;
let adminApp;
let firestore;

function submit(input, sourceAddress = "192.0.2.1") {
  const repository = createFirestoreWithdrawalRepository({
    firestore, rateKey, sourceAddress,
  });
  return acceptWithdrawal(input, {repository, clock: () => new Date(now)});
}

function clients() {
  return [
    environment.unauthenticatedContext().firestore(),
    environment.authenticatedContext("test-user").firestore(),
  ];
}

describe("Direct withdrawal storage – local Firestore emulator", {concurrency: false}, () => {
  before(async () => {
    environment = await initializeTestEnvironment({
      projectId: PROJECT_ID,
      firestore: {
        host: HOST,
        port: FIRESTORE_PORT,
        rules: readFileSync(path.resolve(__dirname, "../../firestore.rules"), "utf8"),
      },
    });
    adminApp = initializeApp({projectId: PROJECT_ID}, "withdrawal-emulator");
    firestore = getFirestore(adminApp);
  });

  beforeEach(async () => {
    await environment.clearFirestore();
  });

  after(async () => {
    try {
      if (adminApp) await deleteApp(adminApp);
    } finally {
      if (environment) await environment.cleanup();
    }
  });

  it("atomically persists a new request and two pseudonymous limit records", async () => {
    const input = request();
    const record = await submit(input);
    const snapshot = await firestore.collection(COLLECTIONS.requests).doc(record.id).get();
    assert.ok(snapshot.exists);
    assert.deepEqual(snapshot.data(), record);
    assert.equal(record.receivedAt, new Date(now).toISOString());
    assert.equal(record.customerConfirmation, "pending");
    const rateDocs = await firestore.collection(COLLECTIONS.rateLimits).get();
    assert.equal(rateDocs.size, 2);
    for (const doc of rateDocs.docs) {
      assert.match(doc.id, /^(recipient|source)_[a-f0-9]{64}$/);
      assert.deepEqual(doc.data().events, [now]);
      assert.equal(doc.data().expiresAt.toMillis(), now + WINDOW_MS);
      assert.deepEqual(Object.keys(doc.data()).sort(),
          ["events", "expiresAt", "schemaVersion"]);
    }
  });

  it("concurrent retry preserves one original document and one count per budget", async () => {
    const input = request();
    const [first, second] = await Promise.all([submit(input), submit(input)]);
    assert.deepEqual(first, second);
    assert.equal((await firestore.collection(COLLECTIONS.requests).get()).size, 1);
    const rateDocs = await firestore.collection(COLLECTIONS.rateLimits).get();
    assert.equal(rateDocs.size, 2);
    for (const doc of rateDocs.docs) assert.deepEqual(doc.data().events, [now]);
    await assert.rejects(submit({...input, contract: "Geändert"}), {code: "request-conflict"});
    assert.deepEqual((await firestore.collection(COLLECTIONS.requests)
        .doc(input.requestId).get()).data(), first);
  });

  it("recipient limit across addresses prevents partial writes for rejected requests", async () => {
    for (let i = 0; i < LIMITS.recipient; i++) {
      await submit(request(), `192.0.2.${i + 1}`);
    }
    const blocked = request();
    await assert.rejects(submit(blocked, "192.0.2.99"), {code: "rate-limited"});
    const requests = await firestore.collection(COLLECTIONS.requests).get();
    assert.equal(requests.size, LIMITS.recipient);
    assert.ok(!requests.docs.some((doc) => doc.id === blocked.requestId));
    // One recipient bucket plus one source bucket per accepted request.
    assert.equal((await firestore.collection(COLLECTIONS.rateLimits).get()).size,
        LIMITS.recipient + 1);
  });

  it("guest and authenticated client cannot read, list or modify withdrawal records", async () => {
    const record = await submit(request());
    for (const client of clients()) {
      const collection = client.collection(COLLECTIONS.requests);
      const ref = collection.doc(record.id);
      await assertFails(ref.get());
      await assertFails(collection.get());
      await assertFails(ref.update({customerConfirmation: "sent"}));
      await assertFails(ref.delete());
      await assertFails(collection.doc(randomUUID()).set({name: "unauthorized"}));
    }
  });

  it("guest and authenticated client cannot read, list or alter abuse counters", async () => {
    await submit(request());
    const snapshot = await firestore.collection(COLLECTIONS.rateLimits).get();
    const id = snapshot.docs[0].id;
    for (const client of clients()) {
      const collection = client.collection(COLLECTIONS.rateLimits);
      const ref = collection.doc(id);
      await assertFails(ref.get());
      await assertFails(collection.get());
      await assertFails(ref.update({events: []}));
      await assertFails(ref.delete());
      await assertFails(collection.doc("fake-counter").set({events: []}));
    }
  });
});
