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

const {initializeTestEnvironment, assertFails} = require("@firebase/rules-unit-testing");
const {initializeApp, deleteApp} = require("firebase-admin/app");
const {getFirestore} = require("firebase-admin/firestore");
const {acceptWithdrawal} = require("./intake");
const {createFirestoreWithdrawalRepository, COLLECTIONS} = require("./firestore_repository");
const {createWithdrawalDeliveryRepository} = require("./delivery_repository");
const {createWithdrawalDispatcher} = require("./dispatcher");
const {STATUS, RETRY_DELAY_MS, LEASE_MS} = require("./delivery_state");

const start = Date.parse("2026-12-18T10:00:00.000Z");
const accepted = {status: STATUS.accepted, code: "smtp-accepted"};
const retryable = {status: STATUS.retryable, code: "smtp-temporary-rejection"};

let environment;
let adminApp;
let firestore;
let now;
let deliveryRepository;

async function createRequest() {
  const input = {
    requestId: randomUUID(),
    name: "Emulator-Testperson",
    contract: "Direktes FilaLog-Konto",
    email: "test@example.test",
    locale: "de",
    confirmed: true,
  };
  const repository = createFirestoreWithdrawalRepository({
    firestore, sourceAddress: "192.0.2.1", rateKey: Buffer.alloc(32, 0x43),
  });
  const record = await acceptWithdrawal(input, {
    repository, clock: () => new Date(now),
  });
  return {input, record, repository};
}

function recordRef(id) {
  return firestore.collection(COLLECTIONS.requests).doc(id);
}

describe("Direct withdrawal delivery state – local Firestore emulator", {concurrency: false}, () => {
  before(async () => {
    environment = await initializeTestEnvironment({
      projectId: PROJECT_ID,
      firestore: {
        host: HOST, port: FIRESTORE_PORT,
        rules: readFileSync(path.resolve(__dirname, "../../firestore.rules"), "utf8"),
      },
    });
    adminApp = initializeApp({projectId: PROJECT_ID}, "withdrawal-delivery-emulator");
    firestore = getFirestore(adminApp);
  });

  beforeEach(async () => {
    await environment.clearFirestore();
    now = start;
    deliveryRepository = createWithdrawalDeliveryRepository({firestore, clock: () => now});
  });

  after(async () => {
    try {
      if (adminApp) await deleteApp(adminApp);
    } finally {
      if (environment) await environment.cleanup();
    }
  });

  it("persists two independent acceptance states without changing the original declaration", async () => {
    const {input, record, repository} = await createRequest();
    const calls = [];
    const dispatch = createWithdrawalDispatcher({
      repository: deliveryRepository,
      transport: {send: async (value, kind) => {
        assert.equal(value.id, record.id);
        calls.push(kind);
        return accepted;
      }},
    });
    const first = await dispatch(record.id);
    assert.deepEqual(first, {
      customerConfirmation: STATUS.accepted, supportNotification: STATUS.accepted,
    });
    const stored = (await recordRef(record.id).get()).data();
    const {delivery, customerConfirmation, supportNotification, ...original} = stored;
    const {
      customerConfirmation: originalCustomer, supportNotification: originalSupport, ...comparison
    } = record;
    assert.deepEqual(original, comparison);
    assert.equal(delivery.customer.attempts, 1);
    assert.equal(delivery.support.attempts, 1);
    assert.equal(customerConfirmation, STATUS.accepted);
    assert.equal(supportNotification, STATUS.accepted);
    const repeat = await acceptWithdrawal(input, {
      repository, clock: () => new Date(now + 1000),
    });
    assert.deepEqual(repeat, stored);
    await dispatch(record.id);
    assert.deepEqual(calls, ["customer", "support"]);
  });

  it("concurrent dispatchers do not double-send either message", async () => {
    const {record} = await createRequest();
    const calls = [];
    const dispatch = createWithdrawalDispatcher({
      repository: deliveryRepository,
      transport: {send: async (_, kind) => { calls.push(kind); return accepted; }},
    });
    await Promise.all([dispatch(record.id), dispatch(record.id)]);
    assert.equal(calls.filter((kind) => kind === "customer").length, 1);
    assert.equal(calls.filter((kind) => kind === "support").length, 1);
    const stored = (await recordRef(record.id).get()).data();
    assert.equal(stored.customerConfirmation, STATUS.accepted);
    assert.equal(stored.supportNotification, STATUS.accepted);
  });

  it("temporary failure persists, permits a later retry and does not resend support", async () => {
    const {record} = await createRequest();
    let customerAttempts = 0;
    let supportAttempts = 0;
    const dispatch = createWithdrawalDispatcher({
      repository: deliveryRepository,
      transport: {send: async (_, kind) => {
        if (kind === "customer") return ++customerAttempts === 1 ? retryable : accepted;
        supportAttempts += 1;
        return accepted;
      }},
    });
    await dispatch(record.id);
    const beforeRetry = (await recordRef(record.id).get()).data();
    assert.equal(beforeRetry.customerConfirmation, STATUS.retryable);
    await dispatch(record.id);
    assert.equal(customerAttempts, 1);
    now += RETRY_DELAY_MS;
    await dispatch(record.id);
    const afterRetry = (await recordRef(record.id).get()).data();
    assert.equal(afterRetry.customerConfirmation, STATUS.accepted);
    assert.equal(afterRetry.delivery.customer.attempts, 2);
    assert.equal(afterRetry.delivery.customer.messageId, beforeRetry.delivery.customer.messageId);
    assert.equal(supportAttempts, 1);
  });

  it("expired in-flight mail is uncertain and stale lease cannot overwrite it", async () => {
    const {record} = await createRequest();
    const first = await deliveryRepository.claim(record.id, "customer");
    assert.ok(first.leaseToken);
    now += LEASE_MS;
    assert.deepEqual(await deliveryRepository.claim(record.id, "customer"),
        {status: STATUS.uncertain});
    const late = await deliveryRepository.finish(record.id, "customer", first.leaseToken, accepted);
    assert.equal(late.committed, false);
    const stored = (await recordRef(record.id).get()).data();
    assert.equal(stored.customerConfirmation, STATUS.uncertain);
    assert.equal(stored.delivery.customer.resultCode, "lease-expired");
  });

  it("client cannot inspect or forge delivery state or lease fields", async () => {
    const {record} = await createRequest();
    await deliveryRepository.claim(record.id, "customer");
    for (const client of [
      environment.unauthenticatedContext().firestore(),
      environment.authenticatedContext("test-user").firestore(),
    ]) {
      const ref = client.collection(COLLECTIONS.requests).doc(record.id);
      await assertFails(ref.get());
      await assertFails(ref.update({
        customerConfirmation: STATUS.accepted,
        "delivery.customer.leaseToken": randomUUID(),
      }));
    }
  });
});
