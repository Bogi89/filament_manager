"use strict";

/** FilaLog Monitoring V2: aggregate-only tracking contract tests. */
const assert = require("node:assert/strict");
const {test} = require("node:test");
const {createTrackingHandler} = require("./tracking");
const {validateEvent} = require("./events");

const NOW = new Date("2026-11-16T12:00:00.000Z");
const ADMIN = "monitoring-test-admin";
const USER = "monitoring-test-user";
const ROOT = "monitoringV2Test/test-generation";
const fields = {
  increment: (amount) => ({kind: "increment", amount}),
  serverTimestamp: () => ({kind: "timestamp"}),
};
/**
 * Test helper for materialize.
 * @param {any} oldValue Input value.
 * @param {any} value Input value.
 * @return {any} Helper result.
 */
function materialize(oldValue, value) {
  if (value && value.kind === "increment") {
    return (typeof oldValue === "number" ? oldValue : 0) + value.amount;
  }
  if (value && value.kind === "timestamp") return NOW;
  if (value && typeof value === "object" && !Array.isArray(value) &&
      !(value instanceof Date)) {
    const previous = oldValue && typeof oldValue === "object" ?
      oldValue : {};
    const result = {...previous};
    for (const [key, child] of Object.entries(value)) {
      result[key] = materialize(result[key], child);
    }
    return result;
  }
  return value;
}
/**
 * Test helper for fake firestore.
 * @return {any} Helper result.
 */
function fakeFirestore() {
  const documents = new Map();
  const counters = {transactions: 0, writes: 0};
  const ref = (path) => ({
    path,
    collection: (name) => ({doc: (id) => ref(`${path}/${name}/${id}`)}),
  });
  const db = {
    collection: (name) => ({doc: (id) => ref(`${name}/${id}`)}),
    runTransaction: async (callback) => {
      counters.transactions++;
      const writes = [];
      const tx = {
        get: async (reference) => ({
          exists: documents.has(reference.path),
          data: () => documents.get(reference.path),
        }),
        create: (reference, data) => writes.push({
          type: "create", reference, data,
        }),
        set: (reference, data, options) => writes.push({
          type: "set", reference, data, options,
        }),
      };
      const result = await callback(tx);
      for (const operation of writes) {
        const path = operation.reference.path;
        if (operation.type === "create" && documents.has(path)) {
          throw new Error("Document already exists");
        }
        const previous = operation.type === "set" &&
          !(operation.options && operation.options.merge) ? undefined :
          documents.get(path);
        documents.set(path, materialize(previous, operation.data));
        counters.writes++;
      }
      return result;
    },
  };
  return {db, documents, counters};
}
/**
 * Test helper for config.
 * @param {any} enabled Input value.
 * @return {any} Helper result.
 */
function config(enabled = true) {
  return {
    isMonitoringEnabled: () => enabled,
    isAdmin: (uid) => uid === ADMIN,
    MONITORING_START_AT: new Date("2026-11-09T13:11:18Z"),
    MONITORING_GENERATION: "test-generation",
    COLLECTIONS: {generations: "monitoringV2Test"},
  };
}
/**
 * Test helper for handler.
 * @param {any} fake Input value.
 * @param {any} options Input value.
 * @return {any} Helper result.
 */
function handler(fake, options = {}) {
  return createTrackingHandler(fake.db, {
    config: config(options.enabled !== false),
    nowProvider: () => options.now || NOW,
    fieldValue: fields,
  });
}
/**
 * Test helper for request.
 * @param {any} eventId Input value.
 * @param {any} eventName Input value.
 * @param {any} platform Input value.
 * @param {any} uid Input value.
 * @param {any} screenName Input value.
 * @return {any} Helper result.
 */
function request(eventId = "test_event_00000001", eventName = "app_started",
    platform = "web", uid = USER, screenName) {
  const data = {eventId, eventName, platform};
  if (screenName !== undefined) data.screenName = screenName;
  return {auth: uid ? {uid} : null, data};
}
/**
 * Test helper for daily.
 * @param {any} fake Input value.
 * @param {any} date Input value.
 * @return {any} Helper result.
 */
function daily(fake, date = "2026-11-16") {
  return fake.documents.get(`${ROOT}/daily/${date}`);
}
/**
 * Test helper for dedup entries.
 * @param {any} fake Input value.
 * @return {any} Helper result.
 */
function dedupEntries(fake) {
  return [...fake.documents.entries()].filter(([path]) =>
    path.startsWith(`${ROOT}/dedup/`));
}

test("disabled monitoring does not read or write Firestore", async () => {
  const fake = fakeFirestore();
  assert.deepEqual(await handler(fake, {enabled: false})(request()), {
    recorded: false, reason: "monitoring_disabled",
  });
  assert.equal(fake.counters.transactions, 0);
  assert.equal(fake.counters.writes, 0);
});

test("administrator events are excluded without Firestore writes", async () => {
  const fake = fakeFirestore();
  assert.deepEqual(await handler(fake)(request(
      "admin_event_000001", "app_started",
      "web", ADMIN)), {recorded: false, reason: "administrator_excluded"});
  assert.equal(fake.counters.transactions, 0);
});

test("first event writes one aggregate and one dedup document", async () => {
  const fake = fakeFirestore();
  assert.deepEqual(await handler(fake)(request()), {
    recorded: true, duplicate: false,
  });
  assert.equal(fake.counters.writes, 2);
  assert.equal(daily(fake).eventCount, 1);
  assert.equal(daily(fake).events.app_started, 1);
  assert.equal(daily(fake).platforms.web.totalEvents, 1);
  assert.equal(daily(fake).platforms.web.events.app_started, 1);
  assert.equal(dedupEntries(fake).length, 1);
  assert.equal(dedupEntries(fake)[0][1].expiresAt.getTime() - NOW.getTime(),
      48 * 60 * 60 * 1000);
  assert.equal(dedupEntries(fake)[0][1].createdAt instanceof Date, true);
  assert.equal(fake.documents.size, 2);
});

test("duplicate event ID does not increment aggregates", async () => {
  const fake = fakeFirestore();
  const track = handler(fake);
  await track(request());
  const writes = fake.counters.writes;
  assert.deepEqual(await track(request()), {recorded: false, duplicate: true});
  assert.equal(fake.counters.writes, writes);
  assert.equal(daily(fake).eventCount, 1);
});

test("different events aggregate without per-user records", async () => {
  const fake = fakeFirestore();
  const track = handler(fake);
  await track(request());
  await track(request(
      "test_event_00000002", "calculation_completed", "android"));
  assert.equal(daily(fake).eventCount, 2);
  assert.equal(daily(fake).events.calculation_completed, 1);
  assert.equal(daily(fake).platforms.android.totalEvents, 1);
  assert.equal(daily(fake).platforms.web.totalEvents, 1);
  assert.equal(fake.documents.size, 3);
  assert.equal([...fake.documents.keys()].some((path) =>
    path.includes("/users/") || path.includes("/events/") ||
    path.includes("/conversions/")), false);
});

test("screen views increment global and platform screen counters", async () => {
  const fake = fakeFirestore();
  await handler(fake)(request("screen_event_000001", "screen_viewed", "web",
      USER, "dashboard"));
  assert.equal(daily(fake).screenViews.dashboard, 1);
  assert.equal(daily(fake).platforms.web.screenViews.dashboard, 1);
});

test("UTC date creates a separate daily aggregate", async () => {
  const fake = fakeFirestore();
  await handler(fake)(request());
  await handler(fake, {now: new Date("2026-11-17T00:00:01Z")})(
      request("test_event_00000002"));
  assert.equal(daily(fake).eventCount, 1);
  assert.equal(daily(fake, "2026-11-17").eventCount, 1);
});

test("expired dedup record is reusable even before TTL deletion", async () => {
  const fake = fakeFirestore();
  await handler(fake)(request());
  const [path] = dedupEntries(fake)[0];
  fake.documents.get(path).expiresAt = new Date("2026-11-15T00:00:00Z");
  assert.deepEqual(await handler(fake)(request()), {
    recorded: true, duplicate: false,
  });
  assert.equal(daily(fake).eventCount, 2);
  assert.equal(dedupEntries(fake).length, 1);
});

test("invalid dedup expiry remains blocked", async () => {
  const fake = fakeFirestore();
  await handler(fake)(request());
  fake.documents.get(dedupEntries(fake)[0][0]).expiresAt = null;
  assert.deepEqual(await handler(fake)(request()), {
    recorded: false, duplicate: true,
  });
  assert.equal(daily(fake).eventCount, 1);
});

test("guest events work without persistent guest ID", async () => {
  const fake = fakeFirestore();
  assert.deepEqual(await handler(fake)(request("guest_event_000001",
      "guest_started", "web", null)), {recorded: true, duplicate: false});
  assert.equal(daily(fake).events.guest_started, 1);
  assert.equal(fake.documents.size, 2);
});

test("unauthenticated client cannot submit restricted events", async () => {
  const fake = fakeFirestore();
  await assert.rejects(handler(fake)(request("guest_event_000002",
      "login_completed", "web", null)),
  (error) => error.code === "unauthenticated");
  assert.equal(fake.counters.writes, 0);
});

test("server-only events cannot be created through client tracking",
    async () => {
      const fake = fakeFirestore();
      for (const name of [
        "registration_completed", "email_verified", "trial_started",
        "trial_expired", "premium_purchase_completed"]) {
        assert.deepEqual(await handler(fake)(request(
            "server_event_000001", name)), {
          recorded: false, reason: "server_verified_only",
        });
      }
      assert.equal(fake.counters.writes, 0);
    });

test("unsupported events and platforms are rejected", async () => {
  const fake = fakeFirestore();
  await assert.rejects(handler(fake)(request("invalid_event_0001", "unknown")),
      (error) => error.code === "invalid-argument");
  await assert.rejects(handler(fake)(request(
      "invalid_event_0002", "app_started",
      "unknown")), (error) => error.code === "invalid-argument");
});

test("screen views require a supported screen", async () => {
  const fake = fakeFirestore();
  await assert.rejects(handler(fake)(request("invalid_screen_0001",
      "screen_viewed")), (error) => error.code === "invalid-argument");
  await assert.rejects(handler(fake)(request("invalid_screen_0002",
      "screen_viewed", "web", USER, "secret")),
  (error) => error.code === "invalid-argument");
});

test("unexpected properties are rejected, never silently discarded",
    async () => {
      const fake = fakeFirestore();
      const payload = request();
      payload.data.guestId = "not-permitted";
      await assert.rejects(handler(fake)(payload),
          (error) => error.code === "invalid-argument");
      assert.throws(() => validateEvent({...request().data, secret: "private"}),
          TypeError);
      assert.equal(fake.counters.writes, 0);
    });

test("events before monitoring start are ignored", async () => {
  const fake = fakeFirestore();
  assert.deepEqual(await handler(fake, {now: new Date("2026-11-09T13:11:17Z")})(
      request()), {recorded: false, reason: "before_monitoring_start"});
  assert.equal(fake.counters.writes, 0);
});

test("account deletion lock prevents event persistence", async () => {
  const fake = fakeFirestore();
  fake.documents.set(`accountDeletionLocks/${USER}`, {status: "deleting"});
  assert.deepEqual(await handler(fake)(request()), {
    recorded: false, reason: "account_deleting",
  });
  assert.equal(daily(fake), undefined);
  assert.equal(dedupEntries(fake).length, 0);
  assert.equal(fake.counters.writes, 0);
});
