"use strict";

/** FilaLog Monitoring V2: admin-only aggregate overview contract tests. */
const assert = require("node:assert/strict");
const {test} = require("node:test");
const {createOverviewHandler} = require("./overview");

const NOW = new Date("2026-11-16T12:00:00Z");
const ADMIN = "monitoring-test-admin";
const ROOT = "monitoringV2Test/test-generation";
/**
 * Test helper for config.
 * @param {any} enabled Input value.
 * @return {any} Helper result.
 */
function config(enabled = true) {
  return {
    isMonitoringEnabled: () => enabled,
    isAdmin: (uid) => uid === ADMIN,
    MONITORING_GENERATION: "test-generation",
    COLLECTIONS: {generations: "monitoringV2Test"},
  };
}
/**
 * Test helper for fake firestore.
 * @param {any} purchases Input value.
 * @param {any} appData Input value.
 * @return {any} Helper result.
 */
function fakeFirestore({daily = [], purchases = [], appData = []} = {}) {
  const counters = {reads: 0};
  const entries = new Map([
    [`${ROOT}/daily`, daily],
    ["purchaseAnalytics", purchases],
    ["appData", appData],
  ]);
  /**
   * Test helper for collection.
   * @param {any} path Input value.
   * @return {any} Helper result.
   */
  function collection(path) {
    return {
      doc: (id) => ({
        collection: (name) => collection(`${path}/${id}/${name}`),
      }),
      limit: (maximum) => ({get: async () => {
        counters.reads++;
        const docs = (entries.get(path) || [])
            .slice(0, maximum)
            .map((entry) => ({
              id: entry.id,
              data: () => entry.data,
              ref: {parent: {parent: {id: entry.uid}}},
            }));
        return {size: docs.length, docs};
      }}),
    };
  }
  return {
    db: {
      collection,
      collectionGroup: (name) => collection(name),
    },
    counters,
  };
}
/**
 * Test helper for auth.
 * @param {any} users Input value.
 * @return {any} Helper result.
 */
function auth(users = []) {
  return {listUsers: async () => ({users})};
}
/**
 * Test helper for handler.
 * @param {any} fake Input value.
 * @param {any} options Input value.
 * @return {any} Helper result.
 */
function handler(fake, options = {}) {
  return createOverviewHandler(fake.db, {
    config: config(options.enabled !== false),
    nowProvider: () => NOW,
    auth: options.auth || auth(),
  });
}
/**
 * Test helper for admin request.
 * @return {any} Helper result.
 */
function adminRequest() {
  return {auth: {uid: ADMIN}, data: {}};
}
/**
 * Test helper for day.
 * @param {any} id Input value.
 * @param {any} eventCount Input value.
 * @param {any} events Input value.
 * @param {any} screenViews Input value.
 * @param {any} platforms Input value.
 * @return {any} Helper result.
 */
function day(id, eventCount, events = {}, screenViews = {}, platforms = {}) {
  return {id, data: {eventCount, events, screenViews, platforms}};
}

test("disabled monitoring returns no statistics and performs no reads",
    async () => {
      const fake = fakeFirestore();
      const result = await handler(fake, {enabled: false})(adminRequest());
      assert.deepEqual(result, {
        enabled: false, version: 2, reason: "monitoring_disabled",
      });
      assert.equal(fake.counters.reads, 0);
    });

test("unauthenticated requests are rejected", async () => {
  const fake = fakeFirestore();
  await assert.rejects(handler(fake)({data: {}}),
      (error) => error.code === "unauthenticated");
  assert.equal(fake.counters.reads, 0);
});

test("non-admin requests are rejected before reading statistics", async () => {
  const fake = fakeFirestore();
  await assert.rejects(handler(fake)({auth: {uid: "other"}}),
      (error) => error.code === "permission-denied");
  assert.equal(fake.counters.reads, 0);
});

test("empty overview uses aggregate-only schema", async () => {
  const result = await handler(fakeFirestore())(adminRequest());
  assert.equal(result.enabled, true);
  assert.equal(result.version, 2);
  assert.equal(result.scope, "aggregate_events_only");
  assert.equal(result.timezone, "UTC");
  assert.equal(result.usage.totalEvents, 0);
  assert.equal(result.usage.appStartsToday, 0);
  assert.deepEqual(result.guests, {startsToday: 0, startsTotal: 0});
  assert.equal(Object.hasOwn(result, "users"), false);
  assert.equal(Object.hasOwn(result, "retention"), false);
});

test("daily aggregates sum allowed event and screen counters", async () => {
  const fake = fakeFirestore({daily: [
    day("2026-11-15", 3, {app_started: 1, screen_viewed: 2},
        {dashboard: 1, calculator: 1}),
    day("2026-11-16", 4, {app_started: 2, guest_started: 1,
      calculation_completed: 1}, {dashboard: 1}),
  ]});
  const result = await handler(fake)(adminRequest());
  assert.equal(result.usage.totalEvents, 7);
  assert.equal(result.usage.events.app_started, 3);
  assert.equal(result.usage.events.screen_viewed, 2);
  assert.equal(result.usage.events.calculation_completed, 1);
  assert.equal(result.usage.screenViews.dashboard, 2);
  assert.equal(result.usage.screenViews.calculator, 1);
  assert.equal(result.usage.appStartsToday, 2);
  assert.deepEqual(result.guests, {startsToday: 1, startsTotal: 1});
});

test("guest starts are events, not unique guest counts", async () => {
  const fake = fakeFirestore({daily: [
    day("2026-11-15", 2, {guest_started: 2}),
    day("2026-11-16", 3, {guest_started: 3}),
  ]});
  const result = await handler(fake)(adminRequest());
  assert.deepEqual(result.guests, {startsToday: 3, startsTotal: 5});
  assert.equal(Object.hasOwn(result.guests, "totalTracked"), false);
});

test("platform metrics remain separate and reconcile to totals", async () => {
  const fake = fakeFirestore({daily: [day("2026-11-16", 5,
      {app_started: 2, screen_viewed: 3}, {dashboard: 1, calculator: 2}, {
        android: {totalEvents: 2, events: {app_started: 1, screen_viewed: 1},
          screenViews: {dashboard: 1}},
        web: {totalEvents: 3, events: {app_started: 1, screen_viewed: 2},
          screenViews: {calculator: 2}},
      })]});
  const result = await handler(fake)(adminRequest());
  assert.equal(result.platforms.android.usage.totalEvents, 2);
  assert.equal(result.platforms.web.usage.totalEvents, 3);
  assert.equal(result.platforms.android.usage.screenViews.dashboard, 1);
  assert.equal(result.platforms.web.usage.screenViews.calculator, 2);
  assert.equal(result.unclassifiedEvents, 0);
});

test("unclassified events are reported without inventing user counts",
    async () => {
      const fake = fakeFirestore({daily: [day("2026-11-16", 4,
          {app_started: 4}, {}, {web: {
            totalEvents: 2, events: {app_started: 2},
          }})]});
      const result = await handler(fake)(adminRequest());
      assert.equal(result.unclassifiedEvents, 2);
      assert.equal(result.platforms.web.usage.totalEvents, 2);
      assert.equal(result.usage.totalEvents, 4);
    });

test("unexpected aggregate event and screen names are ignored", async () => {
  const fake = fakeFirestore({daily: [day("2026-11-16", 3,
      {app_started: 1, private_event: 999},
      {dashboard: 1, private_screen: 999})]});
  const result = await handler(fake)(adminRequest());
  assert.equal(result.usage.events.app_started, 1);
  assert.equal(Object.hasOwn(result.usage.events, "private_event"), false);
  assert.equal(
      Object.hasOwn(result.usage.screenViews, "private_screen"), false);
});

test("invalid or negative aggregate counters do not increase totals",
    async () => {
      const fake = fakeFirestore({daily: [day("2026-11-16", -5,
          {app_started: -1, guest_started: "5", screen_viewed: 1.5})]});
      const result = await handler(fake)(adminRequest());
      assert.equal(result.usage.totalEvents, 0);
      assert.equal(result.usage.events.app_started, 0);
      assert.equal(result.guests.startsToday, 0);
    });

test("more than 1500 daily documents is rejected", async () => {
  const fake = fakeFirestore({daily: Array.from({length: 1501}, (_, i) =>
    day(`day-${i}`, 1))});
  await assert.rejects(handler(fake)(adminRequest()),
      (error) => error.code === "resource-exhausted");
});

test("operational metrics count inventory and active subscriptions",
    async () => {
      const fake = fakeFirestore({
        appData: [
          {id: "main", uid: "u1", data: {filaments: [{}], premiumActive: true,
            premiumProvider: "paddle", paddleEnvironment: "live",
            paddleSubscriptionStatus: "active"}},
          {id: "main", uid: "u2", data: {filaments: [], premiumActive: true,
            premiumProvider: "google_play", premiumPlan: "monthly",
            googlePlaySubscriptionState: "SUBSCRIPTION_STATE_ACTIVE"}},
          {id: "main", uid: "u3", data: {filaments: [], premiumActive: true,
            premiumProvider: "paddle", paddleEnvironment: "sandbox",
            paddleSubscriptionStatus: "active"}},
        ],
        purchases: [
          {id: "p1", data: {provider: "paddle", environment: "live",
            currency: "EUR", amount: 1999}},
          {id: "p2", data: {provider: "paddle", environment: "sandbox",
            currency: "EUR", amount: 1999}},
          {id: "p3", data: {provider: "google_play", plan: "monthly",
            currency: "EUR", amount: 249}},
        ],
      });
      const result = await handler(fake)(adminRequest());
      assert.equal(result.operational.registered.totalWithAppData, 3);
      assert.equal(result.operational.registered.withFilaments, 1);
      assert.equal(result.operational.registered.withoutFilaments, 2);
      assert.equal(result.operational.premium.activePaid, 2);
      assert.equal(result.operational.premium.activeManualOrUnverified, 1);
      assert.equal(result.operational.purchases.paddleLive.count, 1);
      assert.equal(result.operational.purchases.paddleLive.amountCents, 1999);
      assert.equal(result.operational.purchases.googlePlay.monthly, 1);
    });

test("administrator inventory and purchases are excluded", async () => {
  const fake = fakeFirestore({
    appData: [
      {id: "main", uid: ADMIN, data: {filaments: [{}], premiumActive: true,
        premiumProvider: "paddle", paddleEnvironment: "live",
        paddleSubscriptionStatus: "active"}},
      {id: "main", uid: "u1", data: {filaments: [], premiumActive: false}},
    ],
    purchases: [
      {id: "p1", data: {uid: ADMIN, provider: "paddle",
        environment: "live", currency: "EUR", amount: 1999}},
      {id: "p2", data: {uid: "u1", provider: "paddle",
        environment: "live", currency: "EUR", amount: 1999}},
    ],
  });
  const result = await handler(fake)(adminRequest());
  assert.equal(result.operational.registered.totalWithAppData, 1);
  assert.equal(result.operational.premium.activeTotal, 0);
  assert.equal(result.operational.purchases.paddleLive.count, 1);
});

test("more than 5000 purchase records is rejected", async () => {
  const fake = fakeFirestore({purchases: Array.from({length: 5001}, (_, i) => ({
    id: `p${i}`, data: {provider: "paddle", environment: "live",
      currency: "EUR", amount: 1999},
  }))});
  await assert.rejects(handler(fake)(adminRequest()),
      (error) => error.code === "resource-exhausted");
});

test("Firebase Auth counts registrations, not daily active users", async () => {
  const users = [
    {uid: ADMIN, email: "admin@example.test",
      metadata: {creationTime: "2026-11-16T01:00:00Z"}},
    {uid: "u1", email: "one@example.test",
      metadata: {creationTime: "2026-11-16T08:00:00Z"}},
    {uid: "u2", providerData: [{providerId: "google.com"}],
      metadata: {creationTime: "2026-11-14T08:00:00Z"}},
    {uid: "guest", providerData: [],
      metadata: {creationTime: "2026-11-16T08:00:00Z"}},
  ];
  const result = await handler(
      fakeFirestore(), {auth: auth(users)})(adminRequest());
  assert.equal(result.accounts.source, "firebase_auth");
  assert.equal(result.accounts.total, 2);
  assert.equal(result.accounts.newToday, 1);
  assert.equal(result.accounts.anonymousAuthAccounts, 1);
});

test("Firebase Auth errors propagate rather than reporting zero accounts",
    async () => {
      const failingAuth = {listUsers: async () => {
        throw new Error("Auth unavailable");
      }};
      await assert.rejects(
          handler(fakeFirestore(), {auth: failingAuth})(adminRequest()),
          /Auth unavailable/);
    });

test("unauthorized requests never call Firebase Auth", async () => {
  let calls = 0;
  const fake = fakeFirestore();
  const trackAuth = {listUsers: async () => {
    calls++; return {users: []};
  }};
  await assert.rejects(handler(fake, {auth: trackAuth})({auth: {uid: "other"}}),
      (error) => error.code === "permission-denied");
  assert.equal(calls, 0);
});
