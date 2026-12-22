"use strict";

const assert = require("node:assert/strict");
const {test} = require("node:test");
const {randomUUID} = require("node:crypto");
const {acceptWithdrawal} = require("./intake");
const {createWithdrawalDeliveryRepository} = require("./delivery_repository");
const {STATUS, LEASE_MS, RETRY_DELAY_MS} = require("./delivery_state");
const {WINDOW_MS} = require("./rate_limits");
const {COLLECTIONS} = require("./firestore_repository");
const {CLEANUP_GRACE_MS, createWithdrawalMaintenanceRepository} = require("./maintenance_repository");
const {createWithdrawalMaintenance} = require("./maintenance");

const start = Date.parse("2026-12-18T10:00:00.000Z");
const accepted = {status: STATUS.accepted, code: "smtp-accepted"};
const retryable = {status: STATUS.retryable, code: "smtp-temporary-rejection"};
const failed = {status: STATUS.failed, code: "smtp-permanent-rejection"};
const uncertain = {status: STATUS.uncertain, code: "smtp-ambiguous"};
const rateId = (n) => `source_${n.toString(16).padStart(64, "0")}`;
const rateRecord = (expiry) => ({schemaVersion: 1, events: [expiry - WINDOW_MS], expiresAt: new Date(expiry)});

function fakeFirestore() {
  const maps = new Map(Object.values(COLLECTIONS).map((name) => [name, new Map()]));
  const stats = {queries: [], tx: 0, deletes: 0, updates: 0};
  let tail = Promise.resolve();
  let beforeTransaction;
  const invalidCommits = new Set();
  const db = {
    maps, stats,
    refreshBeforeNextTransaction(fn) { beforeTransaction = fn; },
    failNextDelete(id) { invalidCommits.add(id); },
    collection(name) {
      assert.ok(maps.has(name));
      const map = maps.get(name);
      const query = (field, op, value, options = {}) => ({
        select(...fields) {
          assert.deepEqual(fields, []);
          return query(field, op, value, {...options, projected: true});
        },
        limit(limit) { return query(field, op, value, {...options, limit}); },
        orderBy(fieldName) {
          assert.equal(fieldName, "__name__");
          return query(field, op, value, {...options, order: fieldName});
        },
        startAfter(id) { return query(field, op, value, {...options, cursor: id}); },
        async get() {
          assert.equal(options.projected, true);
          assert.ok(options.limit > 0);
          stats.queries.push({name, field, op, value, ...options});
          const docs = [...map.entries()].filter(([id, record]) => {
            if (options.cursor && id <= options.cursor) return false;
            const actual = field.split(".").reduce((v, k) => v?.[k], record);
            return op === "==" ? actual === value : actual !== undefined && actual <= value;
          }).sort(([idA], [idB]) => idA.localeCompare(idB)).slice(0, options.limit)
            .map(([id]) => ({id, data: () => { throw new Error("unexpected projection read"); }}));
          return {docs};
        },
      });
      return {
        where: (field, op, value) => query(field, op, value),
        doc: (id) => ({name, id}),
      };
    },
    runTransaction(callback) {
      const job = tail.then(async () => {
        stats.tx += 1;
        if (beforeTransaction) {
          const hook = beforeTransaction;
          beforeTransaction = undefined;
          hook();
        }
        const writes = [];
        const tx = {
          async get(ref) {
            assert.equal(writes.length, 0);
            const record = maps.get(ref.name).get(ref.id);
            return {exists: record !== undefined, data: () => structuredClone(record)};
          },
          update(ref, patch) { writes.push({ref, patch}); },
          delete(ref) { writes.push({ref, delete: true}); },
        };
        const value = await callback(tx);
        if (writes.some((w) => w.delete && invalidCommits.has(w.ref.id))) {
          for (const w of writes) invalidCommits.delete(w.ref.id);
          throw new Error("sensitive fake error");
        }
        for (const w of writes) {
          const map = maps.get(w.ref.name);
          if (w.delete) { map.delete(w.ref.id); stats.deletes += 1; }
          else { map.set(w.ref.id, {...map.get(w.ref.id), ...structuredClone(w.patch)}); stats.updates += 1; }
        }
        return value;
      });
      tail = job.catch(() => {});
      return job;
    },
  };
  return db;
}

async function fixture() {
  const firestore = fakeFirestore();
  const requests = firestore.maps.get(COLLECTIONS.requests);
  const rates = firestore.maps.get(COLLECTIONS.rateLimits);
  let now = start;
  const clock = () => now;
  const calls = [];
  let outcome = () => accepted;
  const transport = {send: async (record, kind) => { calls.push({id: record.id, kind}); return outcome(record, kind); }};
  const worker = createWithdrawalMaintenance({firestore, transport, clock});
  const delivery = createWithdrawalDeliveryRepository({firestore, clock});
  return {
    firestore, requests, rates, calls, worker, delivery,
    get now() { return now; },
    advance(ms) { now += ms; },
    nextOutcome(fn) { outcome = fn; },
    async create() {
      const record = await acceptWithdrawal({requestId: randomUUID(), name: "Private test name",
        contract: "Private test contract", email: "private@example.test", locale: "en", confirmed: true},
      {repository: {createOrRead: async (v) => { requests.set(v.id, structuredClone(v)); return v; }},
        clock: () => new Date(now)});
      return record;
    },
    async finish(id, kind, result) {
      const claim = await delivery.claim(id, kind);
      assert.ok(claim.leaseToken);
      await delivery.finish(id, kind, claim.leaseToken, result);
    },
  };
}

test("no transport or database operations occur when maintenance is constructed", async () => {
  const f = await fixture();
  const worker = createWithdrawalMaintenance({firestore: f.firestore});
  await assert.rejects(worker.recover(), /transport-required/);
  assert.equal(f.firestore.stats.tx, 0);
  assert.equal(f.firestore.stats.queries.length, 0);
  assert.equal(f.calls.length, 0);
});

test("pending declaration is recovered without a repeat HTTP request", async () => {
  const f = await fixture();
  const record = await f.create();
  assert.deepEqual(await f.worker.recover(), {processed: 1, results: [{requestId: record.id,
    customerConfirmation: STATUS.accepted, supportNotification: STATUS.accepted}]});
  assert.deepEqual(f.calls, [{id: record.id, kind: "customer"}, {id: record.id, kind: "support"}]);
  assert.equal(f.requests.get(record.id).receivedAt, record.receivedAt);
  assert.equal(f.requests.get(record.id).fingerprint, record.fingerprint);
  assert.deepEqual(await f.worker.recover(), {processed: 0, results: []});
});

test("due streams are deduplicated and have a hard per-invocation document limit", async () => {
  const f = await fixture();
  for (let i = 0; i < 6; i++) await f.create();
  const result = await f.worker.recover({limit: 2});
  assert.equal(result.processed, 2);
  assert.equal(new Set(result.results.map((r) => r.requestId)).size, 2);
  assert.equal(f.calls.length, 4);
  assert.equal(f.firestore.stats.queries.length, 6);
  assert.ok(f.firestore.stats.queries.every((query) => query.limit === 2 && query.projected));
  assert.equal((await f.worker.recover({limit: 4})).processed, 4);
  assert.equal((await f.worker.recover()).processed, 0);
});

test("temporary rejection is not retried until due and accepted support is not resent", async () => {
  const f = await fixture();
  const r = await f.create();
  await f.finish(r.id, "customer", retryable);
  await f.finish(r.id, "support", accepted);
  assert.equal((await f.worker.recover()).processed, 0);
  f.advance(RETRY_DELAY_MS - 1);
  assert.equal((await f.worker.recover()).processed, 0);
  f.advance(1);
  assert.equal((await f.worker.recover()).processed, 1);
  assert.deepEqual(f.calls, [{id: r.id, kind: "customer"}]);
  assert.equal(f.requests.get(r.id).delivery.customer.attempts, 2);
});

test("active leases are ignored and expired leases become reviewable without resend", async () => {
  const f = await fixture();
  const r = await f.create();
  const lease = await f.delivery.claim(r.id, "customer");
  await f.finish(r.id, "support", accepted);
  f.advance(LEASE_MS - 1);
  assert.equal((await f.worker.recover()).processed, 0);
  f.advance(1);
  const result = await f.worker.recover();
  assert.equal(result.results[0].customerConfirmation, STATUS.uncertain);
  assert.deepEqual(f.calls, []);
  assert.equal((await f.delivery.finish(r.id, "customer", lease.leaseToken, accepted)).committed, false);
  const review = await f.worker.review({kind: "customer", status: STATUS.uncertain});
  assert.deepEqual(review.ids, [r.id]);
});

test("failed and uncertain messages never re-enter automatic recovery", async () => {
  const f = await fixture();
  const r = await f.create();
  await f.finish(r.id, "customer", failed);
  await f.finish(r.id, "support", uncertain);
  f.advance(10 * LEASE_MS);
  assert.equal((await f.worker.recover()).processed, 0);
  assert.deepEqual((await f.worker.review({kind: "customer", status: STATUS.failed})).ids, [r.id]);
  assert.deepEqual((await f.worker.review({kind: "support", status: STATUS.uncertain})).ids, [r.id]);
  assert.equal(f.calls.length, 0);
});

test("terminal customer failure does not suppress recovery of independent support", async () => {
  const f = await fixture();
  const r = await f.create();
  await f.finish(r.id, "customer", failed);
  const result = await f.worker.recover();
  assert.equal(result.results[0].customerConfirmation, STATUS.failed);
  assert.deepEqual(f.calls, [{id: r.id, kind: "support"}]);
});

test("overlapping recovery runs share claims and do not duplicate SMTP sends", async () => {
  const f = await fixture();
  const r = await f.create();
  await Promise.all([f.worker.recover(), f.worker.recover()]);
  assert.deepEqual(f.calls, [{id: r.id, kind: "customer"}, {id: r.id, kind: "support"}]);
  assert.equal(f.requests.get(r.id).supportNotification, STATUS.accepted);
});

test("review is bounded, paginated and returns only valid declaration IDs", async () => {
  const f = await fixture();
  for (let i = 0; i < 3; i++) { const r = await f.create(); await f.finish(r.id, "customer", failed); }
  const first = await f.worker.review({kind: "customer", status: STATUS.failed, limit: 2});
  assert.equal(first.ids.length, 2);
  assert.equal(first.nextAfterId, first.ids[1]);
  const second = await f.worker.review({kind: "customer", status: STATUS.failed, limit: 2,
    afterId: first.nextAfterId});
  assert.equal(second.ids.length, 1);
  assert.equal(second.nextAfterId, null);
  assert.equal(new Set([...first.ids, ...second.ids]).size, 3);
  assert.ok(!JSON.stringify([first, second]).includes("Private"));
  assert.equal(f.calls.length, 0);
});

test("failed review configuration and unsafe batch sizes never query Firestore", async () => {
  const f = await fixture();
  await assert.rejects(f.worker.recover({limit: 5}), /invalid-maintenance-limit/);
  await assert.rejects(f.worker.cleanup({limit: 101}), /invalid-maintenance-limit/);
  await assert.rejects(f.worker.review({kind: "customer", status: STATUS.pending}), /invalid-review-status/);
  await assert.rejects(f.worker.review({kind: "other", status: STATUS.failed}), /invalid-delivery-kind/);
  await assert.rejects(f.worker.review({kind: "customer", status: STATUS.failed, afterId: "../private"}), /invalid-delivery-id/);
  assert.equal(f.firestore.stats.queries.length, 0);
});

test("cleanup removes only fully expired rate records after the grace margin", async () => {
  const f = await fixture();
  const declaration = await f.create();
  f.rates.set(rateId(1), rateRecord(start - CLEANUP_GRACE_MS));
  f.rates.set(rateId(2), rateRecord(start - CLEANUP_GRACE_MS + 1));
  f.rates.set(rateId(3), rateRecord(start + WINDOW_MS));
  const result = await f.worker.cleanup();
  assert.deepEqual(result, {scanned: 1, deleted: 1, retained: 0, missing: 0, invalid: 0, unavailable: 0});
  assert.deepEqual([...f.rates.keys()], [rateId(2), rateId(3)]);
  assert.deepEqual(f.requests.get(declaration.id), declaration);
  assert.equal(f.calls.length, 0);
});

test("cleanup is separately executable without SMTP credentials", async () => {
  const f = await fixture();
  f.rates.set(rateId(1), rateRecord(start - CLEANUP_GRACE_MS));
  const worker = createWithdrawalMaintenance({firestore: f.firestore, clock: () => start});
  assert.equal((await worker.cleanup()).deleted, 1);
});

test("cleanup re-reads in a transaction and retains a concurrently refreshed counter", async () => {
  const f = await fixture();
  const id = rateId(1);
  f.rates.set(id, rateRecord(start - CLEANUP_GRACE_MS));
  const fresh = rateRecord(start + WINDOW_MS);
  f.firestore.refreshBeforeNextTransaction(() => f.rates.set(id, fresh));
  const result = await f.worker.cleanup();
  assert.equal(result.retained, 1);
  assert.equal(result.deleted, 0);
  assert.deepEqual(f.rates.get(id), fresh);
});

test("cleanup refuses malformed IDs and inconsistent expiration metadata", async () => {
  const f = await fixture();
  f.rates.set("unrelated", rateRecord(start - CLEANUP_GRACE_MS));
  f.rates.set(rateId(1), {...rateRecord(start + WINDOW_MS), expiresAt: new Date(start - CLEANUP_GRACE_MS)});
  f.rates.set(rateId(2), {schemaVersion: 1, events: [], expiresAt: new Date(start - CLEANUP_GRACE_MS)});
  assert.equal((await f.worker.cleanup()).invalid, 3);
  assert.equal(f.rates.size, 3);
  assert.equal(f.firestore.stats.deletes, 0);
});

test("cleanup is bounded and subsequent passes finish the remaining eligible counters", async () => {
  const f = await fixture();
  for (let i = 1; i <= 5; i++) f.rates.set(rateId(i), rateRecord(start - CLEANUP_GRACE_MS));
  assert.equal((await f.worker.cleanup({limit: 2})).deleted, 2);
  assert.equal((await f.worker.cleanup({limit: 2})).deleted, 2);
  assert.equal((await f.worker.cleanup({limit: 2})).deleted, 1);
  assert.equal((await f.worker.cleanup({limit: 2})).deleted, 0);
});

test("a vanished counter and a failed delete are distinguished without leaking exception text", async () => {
  const f = await fixture();
  f.rates.set(rateId(1), rateRecord(start - CLEANUP_GRACE_MS));
  f.rates.set(rateId(2), rateRecord(start - CLEANUP_GRACE_MS));
  f.firestore.refreshBeforeNextTransaction(() => f.rates.delete(rateId(1)));
  f.firestore.failNextDelete(rateId(2));
  const result = await f.worker.cleanup();
  assert.equal(result.missing, 1);
  assert.equal(result.unavailable, 1);
  assert.equal(result.deleted, 0);
  assert.ok(!JSON.stringify(result).includes("sensitive"));
  assert.ok(f.rates.has(rateId(2)));
});

test("invalid server clock stops recovery and cleanup before database work", async () => {
  const f = await fixture();
  const repo = createWithdrawalMaintenanceRepository({firestore: f.firestore});
  await assert.rejects(repo.listDue({now: NaN, limit: 1}), /invalid-maintenance-clock/);
  await assert.rejects(repo.cleanupRateLimits({now: -1, limit: 1}), /invalid-maintenance-clock/);
  assert.equal(f.firestore.stats.queries.length, 0);
  assert.equal(f.firestore.stats.tx, 0);
});
