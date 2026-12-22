"use strict";

const assert = require("node:assert/strict");
const {randomUUID} = require("node:crypto");
const {test} = require("node:test");
const {acceptWithdrawal} = require("./intake");
const {COLLECTIONS, createFirestoreWithdrawalRepository} = require("./firestore_repository");
const {LIMITS, WINDOW_MS, createRateKeyFactory, createRecipientRateKeyFactory} = require("./rate_limits");
const {GLOBAL_RATE_ID, GLOBAL_LIMITS, GLOBAL_SCHEMA_VERSION, DAY_MS, advanceGlobalWindow} = require("./public_rate_limits");
const {createPublicWithdrawalRepository} = require("./public_repository");
const {createPublicWithdrawalEndpoint} = require("./public_endpoint");
const {createWithdrawalAdmission} = require("./admission");
const {createWithdrawalMaintenance} = require("./maintenance");
const {CLEANUP_GRACE_MS} = require("./maintenance_repository");
const {WITHDRAWAL_PATH} = require("./http_handler");
const {STATUS} = require("./delivery_state");

const start = Date.parse("2026-12-18T10:00:00.000Z");
const rateKey = Buffer.alloc(32, 0x4a); // Fixture only.
const globalPath = `${COLLECTIONS.rateLimits}/${GLOBAL_RATE_ID}`;
const recipientPath = (email) => `${COLLECTIONS.rateLimits}/recipient_${createRecipientRateKeyFactory(rateKey)(email)}`;
const declaration = (changes = {}) => ({requestId: randomUUID(), name: "Private test name",
  contract: "Private contract", email: "test@example.test", locale: "en", confirmed: true, ...changes});
const globalState = (events) => ({schemaVersion: GLOBAL_SCHEMA_VERSION, events,
  expiresAt: new Date(Math.max(...events) + DAY_MS)});

function fakeFirestore() {
  const data = new Map();
  const stats = {reads: 0, writes: 0, transactions: 0, queries: 0};
  let tail = Promise.resolve();
  let fail = false;
  let beforeTransaction;
  const db = {
    data, stats,
    failNextCommit() { fail = true; },
    beforeNextTransaction(fn) { beforeTransaction = fn; },
    collection(name) {
      return {
        doc: (id) => ({path: `${name}/${id}`, id}),
        where(field, op, value) {
          assert.equal(field, "expiresAt"); assert.equal(op, "<=");
          return {select() { return {limit(limit) { return {async get() {
            stats.queries++;
            const docs = [...data].filter(([key, record]) => key.startsWith(`${name}/`) && record[field] <= value)
              .slice(0, limit).map(([key]) => ({id: key.split("/")[1]}));
            return {docs};
          }}; }}; }};
        },
      };
    },
    runTransaction(callback) {
      const job = tail.then(async () => {
        stats.transactions++;
        if (beforeTransaction) { const hook = beforeTransaction; beforeTransaction = undefined; hook(); }
        const writes = new Map();
        const tx = {
          async get(ref) {
            assert.equal(writes.size, 0);
            stats.reads++;
            return {exists: data.has(ref.path), data: () => structuredClone(data.get(ref.path))};
          },
          create(ref, value) { assert.ok(!data.has(ref.path)); writes.set(ref.path, structuredClone(value)); },
          set(ref, value) { writes.set(ref.path, structuredClone(value)); },
          update(ref, patch) { writes.set(ref.path, {...data.get(ref.path), ...structuredClone(patch)}); },
          delete(ref) { writes.set(ref.path, undefined); },
        };
        const result = await callback(tx);
        if (fail) { fail = false; throw new Error("test commit failed"); }
        for (const [path, value] of writes) { if (value === undefined) data.delete(path); else data.set(path, value); }
        stats.writes += writes.size;
        return structuredClone(result);
      });
      tail = job.catch(() => {});
      return job;
    },
  };
  return db;
}

function submit(db, input, at = start) {
  return acceptWithdrawal(input, {repository: createPublicWithdrawalRepository({firestore: db, rateKey}),
    clock: () => new Date(at)});
}

function endpoint(db, calls = [], options = {}) {
  return createPublicWithdrawalEndpoint({firestore: db, rateKey, clock: () => start,
    transport: {send: async (record, kind) => { calls.push({id: record.id, kind});
      return {status: STATUS.accepted, code: "smtp-accepted"}; }},
    ...options});
}

async function invoke(handler, input, headers = {}) {
  const result = {statusCode: null, body: null, headers: {}};
  const res = {set(name, value) { result.headers[name.toLowerCase()] = value; return this; },
    status(code) { result.statusCode = code; return this; },
    json(body) { assert.equal(result.body, null); result.body = body; return this; }};
  const req = {method: "POST", path: WITHDRAWAL_PATH, originalUrl: WITHDRAWAL_PATH,
    rawBody: Buffer.from(JSON.stringify(input)),
    get(name) { if (["x-forwarded-for", "forwarded", "x-real-ip"].includes(name)) throw new Error("untrusted header read");
      return {"content-type": "application/json", origin: "https://filalog.de", ...headers}[name]; },
    get ip() { throw new Error("untrusted IP read"); },
    get socket() { throw new Error("untrusted socket read"); }};
  await handler(req, res);
  return result;
}

test("recipient HMAC is identical to verified-IP mode and does not store raw address", () => {
  const email = "Test+Tag@example.test";
  const key = createRecipientRateKeyFactory(rateKey)(email);
  assert.match(key, /^[a-f0-9]{64}$/);
  assert.equal(key, createRateKeyFactory(rateKey, "192.0.2.1")(email).recipient);
  assert.equal(key, createRecipientRateKeyFactory(rateKey)(email.toLowerCase()));
  assert.notEqual(key, createRecipientRateKeyFactory(Buffer.alloc(32, 3))(email));
});

test("global budget expires only elapsed events out of the corresponding windows", () => {
  const result = advanceGlobalWindow(globalState([start - DAY_MS, start - WINDOW_MS, start - 1]), start);
  assert.deepEqual(result.events, [start - WINDOW_MS, start - 1, start]);
  assert.equal(result.expiresAt.getTime(), start + DAY_MS);
});

test("hour cap returns a bounded wait and admits an event exactly on expiry", () => {
  const state = globalState(Array(GLOBAL_LIMITS.hour).fill(start));
  assert.throws(() => advanceGlobalWindow(state, start), {code: "rate-limited", retryAfter: 3600});
  assert.throws(() => advanceGlobalWindow(state, start + WINDOW_MS - 1), {code: "rate-limited", retryAfter: 1});
  assert.equal(advanceGlobalWindow(state, start + WINDOW_MS).events.length, GLOBAL_LIMITS.hour + 1);
});

test("daily cap remains active after the hourly cap expires", () => {
  const events = Array.from({length: GLOBAL_LIMITS.day}, (_, i) => start - 4 * WINDOW_MS + Math.floor(i / 25) * WINDOW_MS);
  const state = globalState(events);
  assert.throws(() => advanceGlobalWindow(state, start), {code: "rate-limited", retryAfter: 72000});
  assert.equal(advanceGlobalWindow(state, start - 4 * WINDOW_MS + DAY_MS).events.length, 76);
});

test("future timestamps are retained under backwards clock movement", () => {
  const state = globalState(Array(GLOBAL_LIMITS.hour).fill(start + 5000));
  assert.throws(() => advanceGlobalWindow(state, start), {code: "rate-limited", retryAfter: 3605});
});

test("invalid global state or clock fails closed", () => {
  for (const record of [{schemaVersion: 1, events: [start]}, {schemaVersion: 2, events: []},
    {schemaVersion: 2, events: [NaN]}, {schemaVersion: 2, events: Array(101).fill(start)}]) {
    assert.throws(() => advanceGlobalWindow(record, start), /invalid-global-rate-state/);
  }
  assert.throws(() => advanceGlobalWindow(null, NaN), /invalid-global-rate-clock/);
});

test("public repository writes exactly one declaration, global budget and HMAC recipient budget", async () => {
  const db = fakeFirestore(); const input = declaration();
  const record = await submit(db, input);
  assert.equal(db.stats.writes, 3); assert.equal(db.stats.reads, 3);
  assert.deepEqual(db.data.get(`${COLLECTIONS.requests}/${input.requestId}`), record);
  assert.equal(db.data.get(globalPath).events.length, 1);
  assert.equal(db.data.get(recipientPath(input.email)).events.length, 1);
  const ids = [...db.data.keys()]; assert.ok(ids.every((id) => !id.includes("source_")));
  for (const [id, value] of db.data) if (id.startsWith(COLLECTIONS.rateLimits + "/")) {
    assert.ok(!JSON.stringify(value).includes(input.email));
    assert.deepEqual(Object.keys(value).sort(), ["events", "expiresAt", "schemaVersion"]);
  }
});

test("missing secret and malformed candidates never start a transaction", async () => {
  const db = fakeFirestore();
  assert.throws(() => createPublicWithdrawalRepository({firestore: db, rateKey: Buffer.alloc(31)}), /invalid-withdrawal-rate-key/);
  await assert.rejects(submit(db, declaration({confirmed: false})), {field: "confirmed"});
  await assert.rejects(createPublicWithdrawalRepository({firestore: db, rateKey}).createOrRead({id: randomUUID()}), /invalid-accepted-record/);
  assert.equal(db.stats.transactions, 0);
});

test("per-recipient budget still applies to case variation", async () => {
  const db = fakeFirestore();
  for (let i = 0; i < LIMITS.recipient; i++) await submit(db, declaration());
  await assert.rejects(submit(db, declaration({email: "TEST@example.test"})), {code: "rate-limited"});
  assert.equal(db.data.get(globalPath).events.length, LIMITS.recipient);
  assert.equal(db.data.get(recipientPath("test@example.test")).events.length, LIMITS.recipient);
});

test("existing verified-mode recipient counter is shared across modes", async () => {
  const db = fakeFirestore();
  const repository = createFirestoreWithdrawalRepository({firestore: db, rateKey, sourceAddress: "192.0.2.1"});
  for (let i = 0; i < LIMITS.recipient; i++) await acceptWithdrawal(declaration(), {repository, clock: () => new Date(start)});
  await assert.rejects(submit(db, declaration()), {code: "rate-limited"});
  assert.equal(db.data.has(globalPath), false);
});

test("shared hour cap cannot be bypassed by switching recipient or invocation", async () => {
  const db = fakeFirestore();
  db.data.set(globalPath, globalState(Array(GLOBAL_LIMITS.hour - 1).fill(start)));
  await submit(db, declaration({email: "one@example.test"}));
  const writes = db.stats.writes;
  await assert.rejects(submit(db, declaration({email: "two@example.test"})), {code: "rate-limited"});
  assert.equal(db.stats.writes, writes);
  assert.equal(db.data.has(recipientPath("two@example.test")), false);
});

test("concurrent new submissions cannot exceed the global limit", async () => {
  const db = fakeFirestore();
  db.data.set(globalPath, globalState(Array(GLOBAL_LIMITS.hour - 1).fill(start)));
  const result = await Promise.allSettled([submit(db, declaration({email: "a@example.test"})),
    submit(db, declaration({email: "b@example.test"}))]);
  assert.equal(result.filter((r) => r.status === "fulfilled").length, 1);
  assert.equal(result.filter((r) => r.status === "rejected" && r.reason.code === "rate-limited").length, 1);
  assert.equal(db.data.get(globalPath).events.length, GLOBAL_LIMITS.hour);
});

test("same ID retry and conflict remain independent of exhausted public budgets", async () => {
  const db = fakeFirestore(); const input = declaration();
  const record = await submit(db, input);
  db.data.set(globalPath, globalState(Array(GLOBAL_LIMITS.hour).fill(start)));
  const reads = db.stats.reads; const writes = db.stats.writes;
  assert.deepEqual(await submit(db, input, start + 1), record);
  await assert.rejects(submit(db, {...input, contract: "changed"}), {code: "request-conflict"});
  assert.equal(db.stats.reads, reads + 2); assert.equal(db.stats.writes, writes);
});

test("failed atomic commit leaves neither declaration nor budget updates", async () => {
  const db = fakeFirestore(); db.failNextCommit();
  await assert.rejects(submit(db, declaration()), /test commit failed/);
  assert.equal(db.data.size, 0);
});

test("HTTP mode does not read client IP, socket or forwarded headers and keeps receipt idempotent", async () => {
  const db = fakeFirestore(); const calls = []; const handler = endpoint(db, calls);
  const input = declaration();
  const first = await invoke(handler, input, {"x-forwarded-for": "fake"});
  assert.equal(first.statusCode, 200); assert.equal(first.body.confirmation, "smtp-accepted");
  assert.deepEqual((await invoke(handler, input, {"x-forwarded-for": "other"})).body, first.body);
  assert.deepEqual(calls, [{id: input.requestId, kind: "customer"}, {id: input.requestId, kind: "support"}]);
  assert.ok(!JSON.stringify(first.body).includes(input.email));
});

test("global exhaustion produces 429, bounded Retry-After and no SMTP call", async () => {
  const db = fakeFirestore(); const calls = [];
  db.data.set(globalPath, globalState(Array(GLOBAL_LIMITS.hour).fill(start)));
  const res = await invoke(endpoint(db, calls), declaration(), {"x-forwarded-for": "192.0.2.1"});
  assert.equal(res.statusCode, 429); assert.equal(res.headers["retry-after"], "3600");
  assert.deepEqual(res.body, {status: "unconfirmed", code: "rate-limited"});
  assert.deepEqual(calls, []); assert.equal(db.stats.writes, 0);
});

test("local request admission still protects public Firestore before any database read", async () => {
  const db = fakeFirestore(); const admission = createWithdrawalAdmission({burst: 1, perMinute: 1, clock: () => 0});
  const handler = endpoint(db, [], {admission});
  assert.equal((await invoke(handler, declaration())).statusCode, 200);
  const reads = db.stats.reads;
  const rejected = await invoke(handler, declaration());
  assert.equal(rejected.statusCode, 429); assert.equal(rejected.body.code, "temporarily-busy");
  assert.equal(db.stats.reads, reads);
});

test("cleanup retains global daily history through the full day plus grace", async () => {
  const db = fakeFirestore(); await submit(db, declaration());
  const worker = (now) => createWithdrawalMaintenance({firestore: db, clock: () => now});
  assert.equal((await worker(start + WINDOW_MS + CLEANUP_GRACE_MS).cleanup()).deleted, 1);
  assert.equal(db.data.has(globalPath), true);
  assert.equal((await worker(start + DAY_MS + CLEANUP_GRACE_MS - 1).cleanup()).deleted, 0);
  assert.equal((await worker(start + DAY_MS + CLEANUP_GRACE_MS).cleanup()).deleted, 1);
  assert.equal(db.data.has(globalPath), false);
  assert.equal([...db.data.keys()].filter((id) => id.startsWith(COLLECTIONS.requests + "/")).length, 1);
});

test("cleanup refuses malformed global schema and mismatching expiration metadata", async () => {
  const db = fakeFirestore();
  db.data.set(globalPath, {schemaVersion: 1, events: [start - DAY_MS], expiresAt: new Date(start - WINDOW_MS)});
  const worker = createWithdrawalMaintenance({firestore: db, clock: () => start});
  assert.equal((await worker.cleanup()).invalid, 1);
  db.data.set(globalPath, {...globalState([start - WINDOW_MS]), expiresAt: new Date(start - WINDOW_MS)});
  assert.equal((await worker.cleanup()).invalid, 1);
  assert.equal(db.data.has(globalPath), true);
});
