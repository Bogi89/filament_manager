"use strict";

/** Isolated tests: no Firebase project, network, or credentials required. */
const assert = require("node:assert/strict");
const {test} = require("node:test");
const Module = require("node:module");
const originalLoad = Module._load;
/** Firebase-compatible error used by isolated tests. */
class HttpsError extends Error {
  /**
   * @param {string} code Error code.
   * @param {string} message Error message.
   */
  constructor(code, message) {
    super(message); this.code = code;
  }
}
const transforms = {
  increment: (amount) => ({kind: "increment", amount}),
  serverTimestamp: () => ({kind: "timestamp"}),
};
Module._load = function(...args) {
  const [name] = args;
  if (name === "firebase-admin/firestore") return {FieldValue: transforms};
  if (name === "firebase-functions/v2/https") return {HttpsError};
  if (name === "../account_deletion_lock") {
    return {
      assertAccountNotDeletingInTransaction: async () => {},
    };
  }
  return originalLoad.apply(this, args);
};
const {createTrackingHandler} = require("./monitoring_v2/tracking");
const {createOverviewHandler} = require("./monitoring_v2/overview");
const {validateEvent} = require("./monitoring_v2/events");
Module._load = originalLoad;

const NOW = new Date("2026-11-13T09:00:00Z");
const config = {
  isMonitoringEnabled: () => true,
  isAdmin: (uid) => uid === "admin",
  MONITORING_START_AT: new Date("2026-11-01T00:00:00Z"),
  MONITORING_GENERATION: "aggregate-test",
  COLLECTIONS: {generations: "monitoringV2Generations"},
};
/**
 * @param {*} old Previous stored value.
 * @param {*} value New value.
 * @return {*} Materialized value.
 */
function materialize(old, value) {
  if (value && value.kind === "increment") return (old || 0) + value.amount;
  if (value && value.kind === "timestamp") return NOW;
  if (value && typeof value === "object" &&
      !Array.isArray(value) && !(value instanceof Date)) {
    const next = {...(old || {})};
    for (const [key, v] of Object.entries(value)) {
      next[key] = materialize(next[key], v);
    }
    return next;
  }
  return value;
}
/** @return {Object} In-memory Firestore mock. */
function fakeDb() {
  const docs = new Map();
  /**
   * @param {string} path Document path.
   * @return {Object} Document reference mock.
   */
  function ref(path) {
    return {
      path,
      collection: (name) => collection(`${path}/${name}`),
    };
  }
  /**
   * @param {string} path Collection path.
   * @return {Object} Collection reference mock.
   */
  function collection(path) {
    return {
      doc: (id) => ref(`${path}/${id}`),
      limit: () => ({get: async () => {
        const entries = [...docs.entries()].filter(([key]) =>
          key.startsWith(`${path}/`) &&
          !key.slice(path.length + 1).includes("/"));
        return {size: entries.length, docs: entries.map(([key, value]) => ({
          id: key.slice(path.length + 1), data: () => value,
        }))};
      }}),
    };
  }
  return {
    docs,
    collection,
    runTransaction: async (fn) => {
      const operations = [];
      const tx = {
        get: async (r) => ({
          exists: docs.has(r.path),
          data: () => docs.get(r.path),
        }),
        create: (r, data) => operations.push(["create", r.path, data]),
        set: (r, data) => operations.push(["set", r.path, data]),
      };
      const result = await fn(tx);
      for (const [type, path, data] of operations) {
        if (type === "create" && docs.has(path)) {
          throw Error("duplicate create");
        }
        docs.set(path, materialize(docs.get(path), data));
      }
      return result;
    },
  };
}
/**
 * @param {string} eventName Event name.
 * @param {string} eventId Event identifier.
 * @param {string=} uid Optional user identifier.
 * @return {Object} Callable request mock.
 */
function request(eventName, eventId, uid) {
  return {
    auth: uid ? {uid} : null,
    data: {eventName, eventId, platform: "web"},
  };
}
/**
 * @param {Object} db In-memory database.
 * @return {Function} Tracking handler.
 */
function tracking(db) {
  return createTrackingHandler(db, {
    config, nowProvider: () => NOW, fieldValue: transforms,
  });
}
test("guest event counts without guest " +
    "identifiers or user profiles", async () => {
  const db = fakeDb();
  const result = await tracking(db)(
      request("guest_started", "guest_event_00000001"));
  assert.equal(result.recorded, true);
  const paths = [...db.docs.keys()];
  assert.equal(paths.length, 2);
  assert.ok(paths.every((p) => p.includes("/daily/") || p.includes("/dedup/")));
  const daily = db.docs.get(
      "monitoringV2Generations/aggregate-test/daily/2026-11-13");
  assert.equal(daily.events.guest_started, 1);
  const dedup = db.docs.get(paths.find((p) => p.includes("/dedup/")));
  assert.ok(dedup.expiresAt instanceof Date);
  assert.equal(dedup.expiresAt.getTime() - NOW.getTime(), 48 * 3600000);
});
test("retries do not inflate counters", async () => {
  const db = fakeDb();
  const call = tracking(db);
  const req = request("calculation_completed", "calculation_00000001", "user1");
  assert.equal((await call(req)).recorded, true);
  assert.deepEqual(await call(req), {recorded: false, duplicate: true});
  const daily = db.docs.get(
      "monitoringV2Generations/aggregate-test/daily/2026-11-13");
  assert.equal(daily.eventCount, 1);
});
test("expired dedup can be reused before Firestore TTL cleanup", async () => {
  const db = fakeDb();
  const call = tracking(db);
  const req = request("app_started", "reused_event_00000001");
  assert.equal((await call(req)).recorded, true);
  const dedupPath = [...db.docs.keys()].find(
      (path) => path.includes("/dedup/"));
  db.docs.set(dedupPath, {
    ...db.docs.get(dedupPath),
    expiresAt: new Date(NOW.getTime() - 1000),
  });
  assert.equal((await call(req)).recorded, true);
  const daily = db.docs.get(
      "monitoringV2Generations/aggregate-test/daily/2026-11-13");
  assert.equal(daily.eventCount, 2);
  assert.equal(
      db.docs.get(dedupPath).expiresAt.getTime(),
      NOW.getTime() + 48 * 3600000);
});
test("dedup with missing expiry fails closed", async () => {
  const db = fakeDb();
  const call = tracking(db);
  const req = request("app_started", "missing_expiry_000001");
  await call(req);
  const dedupPath = [...db.docs.keys()].find(
      (path) => path.includes("/dedup/"));
  db.docs.set(dedupPath, {createdAt: NOW});
  assert.deepEqual(await call(req), {recorded: false, duplicate: true});
});
test("client purchase and registration counters cannot be forged", async () => {
  const db = fakeDb();
  for (const name of ["premium_purchase_completed", "registration_completed"]) {
    const result = await tracking(db)(
        request(name, `event_${name}_123456`, "user1"));
    assert.equal(result.recorded, false);
  }
  assert.equal(db.docs.size, 0);
});
test("administrators excluded and guest premium event rejected", async () => {
  const db = fakeDb();
  const adminResult = await tracking(db)(
      request("app_started", "admin_event_00000001", "admin"));
  assert.equal(adminResult.recorded, false);
  await assert.rejects(
      tracking(db)(request("premium_purchase_started", "guest_premium_000001")),
      (err) => err.code === "unauthenticated");
  assert.equal(db.docs.size, 0);
});
test("guestId and arbitrary fields are rejected", () => {
  assert.throws(() => validateEvent({
    eventName: "guest_started", eventId: "guest_event_00000001",
    platform: "web", guestId: "0123456789abcdef0123456789abcdef",
    secret: "private",
  }), TypeError);
});
test("overview returns aggregate guest starts " +
    "and no user profiles", async () => {
  const db = fakeDb();
  await tracking(db)(request("guest_started", "guest_event_00000001"));
  const overview = createOverviewHandler(db, {
    config, nowProvider: () => NOW,
    auth: {listUsers: async () => ({users: []})},
  });
  const result = await overview({auth: {uid: "admin"}});
  assert.equal(result.guests.startsToday, 1);
  assert.equal(result.guests.startsTotal, 1);
  assert.equal(result.usage.totalEvents, 1);
  assert.equal(Object.hasOwn(result, "retention"), false);
  assert.equal(Object.hasOwn(result, "users"), false);
});


test("purchase totals exclude administrators but " +
    "retain anonymized purchases", async () => {
  const db = fakeDb();
  db.collectionGroup = () => ({
    limit: () => ({get: async () => ({size: 0, docs: []})}),
  });
  const base = "purchaseAnalytics/";
  db.docs.set(`${base}adminPurchase`, {
    uid: "admin", currency: "EUR", amount: 1999,
    provider: "paddle", environment: "live",
  });
  db.docs.set(`${base}anonymousPurchase`, {
    currency: "EUR", amount: 249,
    provider: "google_play", plan: "monthly",
  });
  db.docs.set(`${base}customerPurchase`, {
    uid: "customer1", currency: "EUR", amount: 1999,
    provider: "paddle", environment: "live",
  });
  const overview = createOverviewHandler(db, {
    config, nowProvider: () => NOW,
    auth: {listUsers: async () => ({users: []})},
  });
  const result = await overview({auth: {uid: "admin"}});
  assert.equal(result.operational.purchases.paddleLive.count, 1);
  assert.equal(result.operational.purchases.paddleLive.amountCents, 1999);
  assert.equal(result.operational.purchases.googlePlay.count, 1);
  assert.equal(result.operational.purchases.googlePlay.amountCents, 249);
});

test("overview counts app starts today separately " +
    "from other events", async () => {
  const db = fakeDb();
  await tracking(db)(request("app_started", "app_today_0000000001"));
  await tracking(db)(
      request("filament_added", "filament_today_000001", "user1"));
  const overview = createOverviewHandler(db, {
    config, nowProvider: () => NOW,
    auth: {listUsers: async () => ({users: []})},
  });
  const result = await overview({auth: {uid: "admin"}});
  assert.equal(result.usage.appStartsToday, 1);
  assert.equal(result.usage.events.app_started, 1);
  assert.equal(result.usage.totalEvents, 2);
});

test("admin overview rejects unauthenticated and " +
    "non-admin access before reading data", async () => {
  const db = fakeDb();
  const overview = createOverviewHandler(db, {
    config,
    nowProvider: () => NOW,
    auth: {listUsers: async () => {
      throw Error("auth must not be read");
    }},
  });
  await assert.rejects(overview({auth: null}),
      (error) => error.code === "unauthenticated");
  await assert.rejects(overview({auth: {uid: "ordinary-user"}}),
      (error) => error.code === "permission-denied");
  assert.equal(db.docs.size, 0);
});

test("disabled overview returns no account or " +
    "operational information", async () => {
  const db = fakeDb();
  const disabledConfig = {...config, isMonitoringEnabled: () => false};
  const overview = createOverviewHandler(db, {
    config: disabledConfig,
    nowProvider: () => NOW,
    auth: {listUsers: async () => {
      throw Error("auth must not be read");
    }},
  });
  assert.deepEqual(await overview({auth: {uid: "admin"}}), {
    enabled: false, version: 2, reason: "monitoring_disabled",
  });
});
