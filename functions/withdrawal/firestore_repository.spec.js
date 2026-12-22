"use strict";

const assert = require("node:assert/strict");
const {randomUUID} = require("node:crypto");
const {test} = require("node:test");
const {acceptWithdrawal} = require("./intake");
const {
  LIMITS, WINDOW_MS, createRateKeyFactory, advanceRateWindow,
} = require("./rate_limits");
const {
  COLLECTIONS, createFirestoreWithdrawalRepository,
} = require("./firestore_repository");

const rateKey = Buffer.alloc(32, 0x42); // Test secret only.
const start = Date.parse("2026-12-18T09:00:00.000Z");
const request = (changes = {}) => ({
  requestId: randomUUID(),
  name: "Testperson",
  contract: "Direktes, kostenloses FilaLog-Konto",
  email: "example@example.test",
  locale: "de",
  confirmed: true,
  ...changes,
});

// A serial, atomic in-memory model of the transaction contract.
// Actual SDK and security rules are exercised separately in the emulator.
function fakeFirestore() {
  const data = new Map();
  const stats = {reads: 0, writes: 0, transactions: 0};
  let tail = Promise.resolve();
  let failCommit = false;
  return {
    data,
    stats,
    failNextCommit() { failCommit = true; },
    collection(name) {
      return {doc: (id) => ({path: `${name}/${id}`})};
    },
    runTransaction(callback) {
      const job = tail.then(async () => {
        stats.transactions += 1;
        const writes = new Map();
        const transaction = {
          async get(ref) {
            assert.equal(writes.size, 0, "reads must precede writes");
            stats.reads += 1;
            return {
              exists: data.has(ref.path),
              data: () => structuredClone(data.get(ref.path)),
            };
          },
          create(ref, value) {
            assert.equal(data.has(ref.path), false, "create must not overwrite");
            writes.set(ref.path, structuredClone(value));
          },
          set(ref, value) {
            writes.set(ref.path, structuredClone(value));
          },
        };
        const result = await callback(transaction);
        if (failCommit) {
          failCommit = false;
          throw new Error("simulated-commit-failed");
        }
        for (const [path, value] of writes) data.set(path, value);
        stats.writes += writes.size;
        return structuredClone(result);
      });
      tail = job.catch(() => {});
      return job;
    },
  };
}

function submit(firestore, input, {
  sourceAddress = "192.0.2.42", at = start,
} = {}) {
  const repository = createFirestoreWithdrawalRepository({
    firestore, rateKey, sourceAddress,
  });
  return acceptWithdrawal(input, {repository, clock: () => new Date(at)});
}

test("source and recipient keys contain no cleartext and separate namespaces", () => {
  const address = "192.0.2.42";
  const email = "test+tag@example.test";
  const keys = createRateKeyFactory(rateKey, address)(email);
  assert.match(keys.source, /^[a-f0-9]{64}$/);
  assert.match(keys.recipient, /^[a-f0-9]{64}$/);
  assert.notEqual(keys.source, keys.recipient);
  assert.notEqual(createRateKeyFactory(Buffer.alloc(32, 1), address)(email).source,
      keys.source);
  assert.equal(createRateKeyFactory(rateKey, address)(email.toUpperCase()).recipient,
      keys.recipient);
});

test("mapped IPv6 and corresponding IPv4 use the same source budget", () => {
  const key = (address) => createRateKeyFactory(rateKey, address)("a@example.test").source;
  assert.equal(key("192.0.2.42"), key("::ffff:192.0.2.42"));
  assert.equal(key("192.0.2.42"), key("::ffff:c000:22a"));
  assert.notEqual(key("192.0.2.42"), key("192.0.2.43"));
});

test("IPv6 interface rotations within a /64 share a budget", () => {
  const key = (address) => createRateKeyFactory(rateKey, address)("a@example.test").source;
  assert.equal(key("2001:db8:0:1::1"), key("2001:0db8:0000:0001:abcd::2"));
  assert.notEqual(key("2001:db8:0:1::1"), key("2001:db8:0:2::1"));
});

test("invalid source or missing or weakly shaped secret fails before storage", () => {
  for (const address of ["", "unknown", "192.0.2.1,192.0.2.2", "fe80::1%eth0"]) {
    assert.throws(() => createRateKeyFactory(rateKey, address),
        /invalid-trusted-source-address/);
  }
  for (const key of [null, "password", Buffer.alloc(31), Buffer.alloc(33)]) {
    assert.throws(() => createRateKeyFactory(key, "192.0.2.1"),
        /invalid-withdrawal-rate-key/);
  }
});

test("rolling window expires old events without retaining raw identifiers", () => {
  const value = advanceRateWindow({
    schemaVersion: 1, events: [start - WINDOW_MS, start - 1],
  }, start, 2);
  assert.deepEqual(value.events, [start - 1, start]);
  assert.equal(value.expiresAt.toISOString(), new Date(start + WINDOW_MS).toISOString());
  assert.deepEqual(Object.keys(value).sort(), ["events", "expiresAt", "schemaVersion"]);
});

test("rolling window keeps future events under clock skew and rejects corrupted state", () => {
  const state = {schemaVersion: 1, events: [start + 1000]};
  assert.throws(() => advanceRateWindow(state, start, 1), {code: "rate-limited"});
  for (const invalid of [{}, {schemaVersion: 1, events: [NaN]},
    {schemaVersion: 1, events: "not-an-array"}]) {
    assert.throws(() => advanceRateWindow(invalid, start, 2), /invalid-stored-rate-window/);
  }
});

test("new accepted request commits one declaration and two counters", async () => {
  const db = fakeFirestore();
  const input = request();
  const result = await submit(db, input);
  assert.equal(db.stats.reads, 3);
  assert.equal(db.stats.writes, 3);
  const stored = db.data.get(`${COLLECTIONS.requests}/${input.requestId}`);
  assert.deepEqual(stored, result);
  assert.equal(stored.customerConfirmation, "pending");
  assert.equal(stored.supportNotification, "pending");
  assert.equal(db.data.size, 3);
  for (const [path, value] of db.data) {
    if (!path.startsWith(COLLECTIONS.rateLimits + "/")) continue;
    assert.match(path, /^withdrawalRateLimits\/(source|recipient)_[a-f0-9]{64}$/);
    assert.deepEqual(Object.keys(value).sort(), ["events", "expiresAt", "schemaVersion"]);
    assert.ok(!JSON.stringify(value).includes(input.email));
    assert.ok(!JSON.stringify(value).includes("192.0.2.42"));
  }
  assert.equal(Object.hasOwn(stored, "sourceAddress"), false);
  assert.equal(Object.hasOwn(stored, "rateKey"), false);
});

test("invalid input does not read or write Firestore", async () => {
  const db = fakeFirestore();
  await assert.rejects(submit(db, request({confirmed: false})), {field: "confirmed"});
  assert.deepEqual(db.stats, {reads: 0, writes: 0, transactions: 0});
});

test("retry costs a single record read and makes no additional writes", async () => {
  const db = fakeFirestore();
  const input = request();
  const original = await submit(db, input);
  const retry = await submit(db, input, {at: start + 1000, sourceAddress: "192.0.2.99"});
  assert.deepEqual(retry, original);
  assert.deepEqual(db.stats, {reads: 4, writes: 3, transactions: 2});
});

test("conflicting retry preserves declaration and does not charge rate budget", async () => {
  const db = fakeFirestore();
  const input = request();
  const first = await submit(db, input);
  await assert.rejects(submit(db, {...input, contract: "Andere Leistung"}),
      {code: "request-conflict"});
  assert.deepEqual(db.data.get(`${COLLECTIONS.requests}/${input.requestId}`), first);
  assert.equal(db.stats.writes, 3);
});

test("recipient limit applies across source addresses and case variants", async () => {
  const db = fakeFirestore();
  for (let i = 0; i < LIMITS.recipient; i++) {
    await submit(db, request(), {sourceAddress: `192.0.2.${i + 1}`});
  }
  const rejected = request({email: "EXAMPLE@example.test"});
  await assert.rejects(submit(db, rejected, {sourceAddress: "192.0.2.99"}),
      {code: "rate-limited"});
  assert.equal(db.stats.writes, LIMITS.recipient * 3);
  assert.equal(db.data.has(`${COLLECTIONS.requests}/${rejected.requestId}`), false);
});

test("source limit applies despite changing recipient addresses", async () => {
  const db = fakeFirestore();
  for (let i = 0; i < LIMITS.source; i++) {
    await submit(db, request({email: `test${i}@example.test`}));
  }
  await assert.rejects(submit(db, request({email: "other@example.test"})),
      {code: "rate-limited"});
  assert.equal(db.stats.writes, LIMITS.source * 3);
});

test("idempotent retry continues working after new-request limit is reached", async () => {
  const db = fakeFirestore();
  const input = request();
  const first = await submit(db, input);
  for (let i = 1; i < LIMITS.recipient; i++) await submit(db, request());
  const retry = await submit(db, input);
  assert.deepEqual(retry, first);
  assert.equal(db.stats.writes, LIMITS.recipient * 3);
});

test("expiration allows a new withdrawal and reuses bounded counter documents", async () => {
  const db = fakeFirestore();
  for (let i = 0; i < LIMITS.recipient; i++) await submit(db, request());
  await submit(db, request(), {at: start + WINDOW_MS});
  const counters = [...db.data].filter(([path]) => path.startsWith(COLLECTIONS.rateLimits + "/"));
  assert.equal(counters.length, 2);
  for (const [, value] of counters) assert.deepEqual(value.events, [start + WINDOW_MS]);
});

test("failed commit leaves no declaration or partial quota updates", async () => {
  const db = fakeFirestore();
  const input = request();
  db.failNextCommit();
  await assert.rejects(submit(db, input), /simulated-commit-failed/);
  assert.equal(db.data.size, 0);
  assert.equal(db.stats.writes, 0);
  await submit(db, input);
  assert.equal(db.data.size, 3);
});

test("simultaneous duplicate submissions commit exactly one declaration", async () => {
  const db = fakeFirestore();
  const input = request();
  const results = await Promise.all(Array.from({length: 8}, () => submit(db, input)));
  assert.equal(db.stats.writes, 3);
  assert.ok(results.every((record) => record.id === input.requestId));
});

test("simultaneous new submissions cannot exceed recipient quota", async () => {
  const db = fakeFirestore();
  const results = await Promise.allSettled(Array.from({length: LIMITS.recipient + 3},
      () => submit(db, request())));
  assert.equal(results.filter((result) => result.status === "fulfilled").length,
      LIMITS.recipient);
  assert.ok(results.filter((result) => result.status === "rejected")
      .every((result) => result.reason.code === "rate-limited"));
  assert.equal(db.stats.writes, LIMITS.recipient * 3);
});
