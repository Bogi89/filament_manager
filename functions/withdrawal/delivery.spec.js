"use strict";

const assert = require("node:assert/strict");
const {randomUUID} = require("node:crypto");
const {test} = require("node:test");
const {acceptWithdrawal} = require("./intake");
const {
  STATUS, MAX_ATTEMPTS, LEASE_MS, RETRY_DELAY_MS,
  messageIdFor, planClaim, planFinish,
} = require("./delivery_state");
const {createWithdrawalDeliveryRepository} = require("./delivery_repository");
const {createWithdrawalDispatcher} = require("./dispatcher");
const {createStratoWithdrawalTransport, smtpFailure} = require("./strato_transport");

const start = Date.parse("2026-12-18T10:00:00.000Z");
const accepted = {status: STATUS.accepted, code: "smtp-accepted"};
const retryable = {status: STATUS.retryable, code: "smtp-temporary-rejection"};

async function fixture(changes = {}) {
  const request = {
    requestId: randomUUID(), name: "Testperson", contract: "Direktes FilaLog-Konto",
    email: "example@example.test", locale: "de", confirmed: true, ...changes,
  };
  const record = await acceptWithdrawal(request, {
    repository: {createOrRead: async (value) => structuredClone(value)},
    clock: () => new Date(start),
  });
  let stored = structuredClone(record);
  let now = start;
  let tail = Promise.resolve();
  let failCommit = false;
  const stats = {writes: 0};
  const firestore = {
    collection(name) {
      assert.equal(name, "withdrawalRequests");
      return {doc: (id) => ({id})};
    },
    runTransaction(callback) {
      const job = tail.then(async () => {
        let patch;
        const tx = {
          async get(ref) {
            assert.equal(patch, undefined);
            return {
              exists: stored !== null && ref.id === stored.id,
              data: () => structuredClone(stored),
            };
          },
          update(ref, updated) {
            assert.equal(ref.id, record.id);
            patch = structuredClone(updated);
          },
        };
        const value = await callback(tx);
        if (failCommit && patch) {
          failCommit = false;
          throw new Error("fake-failed-commit");
        }
        if (patch) {
          stored = {...stored, ...patch};
          stats.writes += 1;
        }
        return value;
      });
      tail = job.catch(() => {});
      return job;
    },
  };
  const repository = createWithdrawalDeliveryRepository({firestore, clock: () => now});
  return {
    id: record.id,
    original: record,
    repository,
    stats,
    get record() { return structuredClone(stored); },
    advance(ms) { now += ms; },
    failNextCommit() { failCommit = true; },
  };
}

function fakeTransport(resultOrFunction = accepted) {
  const calls = [];
  return {
    calls,
    async send(record, kind) {
      calls.push({id: record.id, kind, email: record.email});
      return typeof resultOrFunction === "function" ?
        resultOrFunction(record, kind) : resultOrFunction;
    },
  };
}

test("accepted declaration sends customer first and independent support second", async () => {
  const f = await fixture();
  const transport = fakeTransport();
  const dispatch = createWithdrawalDispatcher({repository: f.repository, transport});
  assert.deepEqual(await dispatch(f.id), {
    customerConfirmation: STATUS.accepted, supportNotification: STATUS.accepted,
  });
  assert.deepEqual(transport.calls.map((call) => call.kind), ["customer", "support"]);
  assert.equal(f.record.delivery.customer.attempts, 1);
  assert.equal(f.record.delivery.support.attempts, 1);
  assert.equal(f.record.delivery.customer.resultCode, "smtp-accepted");
  assert.equal(f.record.delivery.customer.completedAt, start);
  assert.equal(Object.hasOwn(f.record.delivery.customer, "leaseToken"), false);
  for (const key of ["name", "email", "contract", "receivedAt", "fingerprint", "id"]) {
    assert.equal(f.record[key], f.original[key]);
  }
});

test("idempotent redispatch makes no duplicate accepted SMTP calls or writes", async () => {
  const f = await fixture();
  const transport = fakeTransport();
  const dispatch = createWithdrawalDispatcher({repository: f.repository, transport});
  await dispatch(f.id);
  const writes = f.stats.writes;
  await dispatch(f.id);
  assert.equal(transport.calls.length, 2);
  assert.equal(f.stats.writes, writes);
});

test("concurrent dispatchers claim each message at most once", async () => {
  const f = await fixture();
  const transport = fakeTransport();
  const dispatch = createWithdrawalDispatcher({repository: f.repository, transport});
  await Promise.all(Array.from({length: 8}, () => dispatch(f.id)));
  assert.equal(transport.calls.filter((call) => call.kind === "customer").length, 1);
  assert.equal(transport.calls.filter((call) => call.kind === "support").length, 1);
  assert.equal(f.record.customerConfirmation, STATUS.accepted);
  assert.equal(f.record.supportNotification, STATUS.accepted);
});

test("explicit temporary customer rejection does not prevent support attempt", async () => {
  const f = await fixture();
  const transport = fakeTransport((_, kind) => kind === "customer" ? retryable : accepted);
  const dispatch = createWithdrawalDispatcher({repository: f.repository, transport});
  const result = await dispatch(f.id);
  assert.deepEqual(result, {
    customerConfirmation: STATUS.retryable, supportNotification: STATUS.accepted,
  });
  assert.equal(f.record.delivery.customer.nextAttemptAt, start + RETRY_DELAY_MS);
});

test("safe retry waits for the cooldown and keeps the original message ID", async () => {
  const f = await fixture();
  let customerCalls = 0;
  const transport = fakeTransport((_, kind) =>
    kind === "customer" && ++customerCalls === 1 ? retryable : accepted);
  const dispatch = createWithdrawalDispatcher({repository: f.repository, transport});
  await dispatch(f.id);
  const messageId = f.record.delivery.customer.messageId;
  await dispatch(f.id);
  assert.equal(customerCalls, 1);
  f.advance(RETRY_DELAY_MS);
  await dispatch(f.id);
  assert.equal(customerCalls, 2);
  assert.equal(f.record.customerConfirmation, STATUS.accepted);
  assert.equal(f.record.delivery.customer.messageId, messageId);
  assert.equal(f.record.delivery.customer.attempts, 2);
});

test("temporary rejections cannot cause unlimited attempts", async () => {
  const f = await fixture();
  const transport = fakeTransport(retryable);
  const dispatch = createWithdrawalDispatcher({repository: f.repository, transport});
  for (let i = 0; i < MAX_ATTEMPTS + 2; i++) {
    await dispatch(f.id);
    f.advance(RETRY_DELAY_MS);
  }
  assert.equal(transport.calls.length, MAX_ATTEMPTS * 2);
  assert.equal(f.record.customerConfirmation, STATUS.failed);
  assert.equal(f.record.supportNotification, STATUS.failed);
  assert.equal(f.record.delivery.customer.resultCode, "attempt-limit");
});

test("permanent SMTP rejection is not automatically retried", async () => {
  const f = await fixture();
  const transport = fakeTransport({status: STATUS.failed, code: "smtp-permanent-rejection"});
  const dispatch = createWithdrawalDispatcher({repository: f.repository, transport});
  await dispatch(f.id);
  f.advance(RETRY_DELAY_MS);
  await dispatch(f.id);
  assert.equal(transport.calls.length, 2);
  assert.equal(f.record.customerConfirmation, STATUS.failed);
});

test("unknown transport error creates uncertain state without leaking the error", async () => {
  const f = await fixture();
  const rawError = "password=secret; customer=example@example.test";
  const transport = fakeTransport(() => { throw new Error(rawError); });
  const dispatch = createWithdrawalDispatcher({repository: f.repository, transport});
  const status = await dispatch(f.id);
  assert.equal(status.customerConfirmation, STATUS.uncertain);
  assert.equal(f.record.delivery.customer.resultCode, "transport-failed");
  assert.ok(!JSON.stringify(f.record).includes(rawError));
  await dispatch(f.id);
  assert.equal(transport.calls.length, 2);
});

test("unknown result never reports acceptance or stores arbitrary code", async () => {
  const f = await fixture();
  const dispatch = createWithdrawalDispatcher({
    repository: f.repository,
    transport: fakeTransport({status: STATUS.accepted, code: "private-server-response"}),
  });
  const result = await dispatch(f.id);
  assert.equal(result.customerConfirmation, STATUS.uncertain);
  assert.equal(f.record.delivery.customer.resultCode, "transport-failed");
});

test("claim failure keeps customer pending and does not send without persistence", async () => {
  const f = await fixture();
  f.failNextCommit();
  const transport = fakeTransport();
  const dispatch = createWithdrawalDispatcher({repository: f.repository, transport});
  const result = await dispatch(f.id);
  assert.equal(result.customerConfirmation, "storage-unavailable");
  assert.equal(f.record.customerConfirmation, STATUS.pending);
  assert.deepEqual(transport.calls.map((call) => call.kind), ["support"]);
});

test("SMTP success with failed finish does not falsely report persisted acceptance", async () => {
  const f = await fixture();
  const transport = fakeTransport((_, kind) => {
    if (kind === "customer") f.failNextCommit();
    return accepted;
  });
  const dispatch = createWithdrawalDispatcher({repository: f.repository, transport});
  const result = await dispatch(f.id);
  assert.equal(result.customerConfirmation, "storage-unavailable");
  assert.equal(f.record.customerConfirmation, STATUS.sending);
  assert.equal(f.record.supportNotification, STATUS.accepted);
  f.advance(LEASE_MS);
  assert.equal((await dispatch(f.id)).customerConfirmation, STATUS.uncertain);
  assert.equal(transport.calls.filter((call) => call.kind === "customer").length, 1);
});

test("active claim blocks re-send, expired claim becomes uncertain without a new send", async () => {
  const f = await fixture();
  const first = await f.repository.claim(f.id, "customer");
  assert.ok(first.leaseToken);
  assert.deepEqual(await f.repository.claim(f.id, "customer"), {status: STATUS.sending});
  f.advance(LEASE_MS);
  assert.deepEqual(await f.repository.claim(f.id, "customer"), {status: STATUS.uncertain});
  const late = await f.repository.finish(f.id, "customer", first.leaseToken, accepted);
  assert.equal(late.committed, false);
  assert.equal(f.record.delivery.customer.resultCode, "lease-expired");
});

test("wrong lease token cannot finish or overwrite a claim", async () => {
  const f = await fixture();
  const claim = await f.repository.claim(f.id, "customer");
  const wrong = await f.repository.finish(f.id, "customer", randomUUID(), accepted);
  assert.equal(wrong.committed, false);
  assert.equal(f.record.customerConfirmation, STATUS.sending);
  const right = await f.repository.finish(f.id, "customer", claim.leaseToken, accepted);
  assert.equal(right.committed, true);
});

test("missing request and invalid kinds cannot invoke a mail transport", async () => {
  const f = await fixture();
  const transport = fakeTransport();
  const dispatch = createWithdrawalDispatcher({repository: f.repository, transport});
  assert.deepEqual(await dispatch(randomUUID()), {
    customerConfirmation: "not-found", supportNotification: "not-found",
  });
  await assert.rejects(f.repository.claim(f.id, "arbitrary"), /invalid-delivery-kind/);
  assert.equal(transport.calls.length, 0);
});

test("corrupted immutable declaration or malformed status fails closed", async () => {
  const f = await fixture();
  assert.throws(() => planClaim({...f.original, email: "other@example.test"},
      "customer", start, randomUUID()), /invalid-accepted-record/);
  assert.throws(() => planClaim({...f.original, customerConfirmation: "unexpected"},
      "customer", start, randomUUID()), /invalid-delivery-state/);
  assert.throws(() => planFinish({...f.original, customerConfirmation: STATUS.sending},
      "customer", start, randomUUID(), accepted), /invalid-delivery-state/);
  assert.throws(() => planClaim({...f.original, delivery: "bad"},
      "customer", start, randomUUID()), /invalid-delivery-state/);
});

function stratoFixture(sendMail) {
  const options = [];
  const messages = [];
  const transport = createStratoWithdrawalTransport({
    password: "fake-test-password",
    createTransport: (config) => {
      options.push(config);
      return {
        async sendMail(message) {
          messages.push(message);
          if (sendMail) return sendMail(message);
          return {accepted: message.envelope.to, rejected: []};
        },
      };
    },
  });
  return {transport, options, messages};
}

test("STRATO transport fixes TLS, sender, runtime limits and disables raw SMTP logs", () => {
  const f = stratoFixture();
  const c = f.options[0];
  assert.equal(c.host, "smtp.strato.de");
  assert.equal(c.port, 465);
  assert.equal(c.secure, true);
  assert.deepEqual(c.auth, {user: "support@filalog.de", pass: "fake-test-password"});
  assert.equal(c.tls.rejectUnauthorized, true);
  assert.equal(c.tls.minVersion, "TLSv1.2");
  assert.equal(c.pool, false);
  assert.equal(c.logger, false);
  assert.equal(c.debug, false);
  assert.equal(c.disableFileAccess, true);
  assert.equal(c.disableUrlAccess, true);
  assert.equal(c.maxRecipients, 1);
  assert.equal(f.messages.length, 0);
});

test("STRATO customer and support emails have exactly one fixed envelope recipient each", async () => {
  const f = stratoFixture();
  const record = (await fixture()).original;
  assert.deepEqual(await f.transport.send(record, "customer"), accepted);
  assert.deepEqual(await f.transport.send(record, "support"), accepted);
  assert.deepEqual(f.messages[0].envelope, {
    from: "support@filalog.de", to: [record.email],
  });
  assert.deepEqual(f.messages[1].envelope, {
    from: "support@filalog.de", to: ["support@filalog.de"],
  });
  for (const message of f.messages) {
    assert.equal(message.from, "support@filalog.de");
    assert.equal(message.replyTo, "support@filalog.de");
    assert.ok(message.signal instanceof AbortSignal);
    assert.ok(message.text.includes(record.receivedAt));
    for (const extra of ["html", "cc", "bcc", "attachments", "headers"]) {
      assert.equal(Object.hasOwn(message, extra), false);
    }
  }
  assert.equal(f.messages[0].messageId, messageIdFor(record.id, "customer"));
  assert.equal(f.messages[1].messageId, messageIdFor(record.id, "support"));
});

test("malicious or altered records and invalid message kind never reach SMTP", async () => {
  const f = stratoFixture();
  const record = (await fixture()).original;
  await assert.rejects(f.transport.send({...record, email: "other@example.test"}, "customer"),
      /invalid-accepted-record/);
  await assert.rejects(f.transport.send(record, "other"), /invalid-delivery-kind/);
  assert.equal(f.messages.length, 0);
});

test("missing SMTP credential fails before any transport is made", () => {
  assert.throws(() => createStratoWithdrawalTransport({
    password: "", createTransport: () => { throw new Error("must-not-call"); },
  }), /invalid-strato-configuration/);
});

test("SMTP acceptance of wrong or multiple recipient(s) cannot report success", async () => {
  const record = (await fixture()).original;
  for (const result of [
    {accepted: ["other@example.test"], rejected: []},
    {accepted: [record.email, "other@example.test"], rejected: []},
    {accepted: [record.email], rejected: ["other@example.test"]},
    {accepted: [], rejected: [record.email]},
    undefined,
  ]) {
    const f = stratoFixture(() => result);
    assert.deepEqual(await f.transport.send(record, "customer"),
        {status: STATUS.uncertain, code: "smtp-ambiguous"});
  }
});

test("explicit SMTP negative replies permit only bounded safe retry or failure", () => {
  assert.deepEqual(smtpFailure({command: "DATA", responseCode: 451}), retryable);
  assert.deepEqual(smtpFailure({command: "AUTH LOGIN", responseCode: 535}),
      {status: STATUS.failed, code: "smtp-permanent-rejection"});
  assert.deepEqual(smtpFailure({code: "EDNS"}),
      {status: STATUS.retryable, code: "smtp-before-connection"});
});

test("timeout or disconnect after possible DATA and cancelled send stay uncertain", () => {
  for (const error of [
    {code: "ETIMEDOUT", command: "DATA"},
    {code: "ECONNECTION", command: "CONN"},
    {code: "EABORT"},
    {command: "QUIT", responseCode: 451},
    {response: "secret@example.test"},
  ]) assert.deepEqual(smtpFailure(error), {status: STATUS.uncertain, code: "smtp-ambiguous"});
});
