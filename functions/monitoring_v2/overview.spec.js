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
            paddleSubscriptionStatus: "active",
            paddleCurrentPeriodEnd: "2026-12-01T00:00:00Z"}},
          {id: "main", uid: "u2", data: {filaments: [], premiumActive: true,
            premiumProvider: "google_play", premiumPlan: "monthly",
            googlePlaySubscriptionState: "SUBSCRIPTION_STATE_ACTIVE",
            googlePlayExpiryTime: "2026-12-01T00:00:00Z"}},
          {id: "main", uid: "u3", data: {filaments: [], premiumActive: true,
            premiumProvider: "paddle", paddleEnvironment: "sandbox",
            paddleSubscriptionStatus: "active",
            paddleCurrentPeriodEnd: "2026-12-01T00:00:00Z"}},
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
      assert.equal(result.operational.premium.activeManualOrUnverified, 0);
      assert.equal(result.operational.purchases.paddleLive.count, 1);
      assert.equal(result.operational.purchases.paddleLive.amountCents, 1999);
      assert.equal(result.operational.purchases.googlePlay.monthly, 1);
    });

test("administrator inventory and purchases are excluded", async () => {
  const fake = fakeFirestore({
    appData: [
      {id: "main", uid: ADMIN, data: {filaments: [{}], premiumActive: true,
        premiumProvider: "paddle", paddleEnvironment: "live",
        paddleSubscriptionStatus: "active",
            paddleCurrentPeriodEnd: "2026-12-01T00:00:00Z"}},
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

test("premium overview evaluates expiry, manual access and overlapping providers",
    async () => {
      const paddle = {paddleEnvironment: "live",
        paddleSubscriptionStatus: "active",
        paddleCurrentPeriodEnd: "2026-12-01T00:00:00Z"};
      const google = {googlePlaySubscriptionState: "SUBSCRIPTION_STATE_CANCELED",
        googlePlayExpiryTime: "2026-12-01T00:00:00Z",
        googlePlayBasePlanId: "monthly"};
      const rows = [
        {...paddle, ...google, premiumActive: false},
        {...paddle, premiumActive: true, paddleCurrentPeriodEnd: NOW.toISOString()},
        {...google, premiumActive: true, googlePlayExpiryTime: "invalid"},
        {...paddle, paddleEnvironment: "sandbox", premiumActive: true},
        {manualPremium: true},
        {premiumActive: true, premiumProvider: "paypal"},
        {premiumActive: true},
        {...google, googlePlaySubscriptionState: "SUBSCRIPTION_STATE_ON_HOLD"},
      ];
      const fake = fakeFirestore({appData: rows.map((data, i) => ({
        id: "main", uid: `user-${i}`, data,
      }))});
      const {premium} = (await handler(fake)(adminRequest())).operational;
      assert.equal(premium.activeTotal, 4);
      assert.equal(premium.activePaid, 1);
      assert.equal(premium.activeManualOrUnverified, 3);
      assert.equal(premium.paddleLiveActive, 1);
      assert.equal(premium.googlePlayActive, 1);
      assert.equal(premium.googlePlayMonthlyActive, 1);
    });

test("overview reports today's resumes separately from starts and historical resumes",
    async () => {
      const fake = fakeFirestore({daily: [
        day("2026-11-15", 5, {app_resumed: 5}),
        day("2026-11-16", 4, {app_started: 1, app_resumed: 3}),
      ]});
      const result = await handler(fake)(adminRequest());
      assert.equal(result.usage.appStartsToday, 1);
      assert.equal(result.usage.appResumesToday, 3);
      assert.equal(result.usage.events.app_resumed, 8);
    });


test("UTC periods use inclusive calendar dates and existing reads", async () => {
  const fake = fakeFirestore({daily: [
    day("2026-10-17", 9, {app_started: 9}),
    day("2026-10-18", 4, {app_started: 4}),
    day("2026-11-10", 2, {app_started: 2}),
    day("2026-11-15", 3, {app_started: 3}),
    day("2026-11-16", 1, {app_started: 1}),
  ]});
  const result = await handler(fake)(adminRequest());
  assert.equal(result.periods.today.totalEvents, 1);
  assert.equal(result.periods.yesterday.totalEvents, 3);
  assert.equal(result.periods.last7Days.totalEvents, 6);
  assert.equal(result.periods.last30Days.totalEvents, 10);
  assert.equal(result.periods.last7Days.observedDays, 3);
  assert.equal(fake.counters.reads, 3);
});

test("daily series exposes only allowed aggregate fields", async () => {
  const fake = fakeFirestore({daily: [
    day("2026-11-17", 9), day("2026-02-30", 9),
    day("2026-11-16", 3, {app_started: 2, privateField: 1},
        {dashboard: 1, privateField: 9}, {
          web: {totalEvents: 2, events: {app_started: 2}, uid: "private"},
          privatePlatform: {totalEvents: 1},
        }),
  ]});
  const result = await handler(fake)(adminRequest());
  assert.equal(result.dailySeries.length, 1);
  assert.equal(result.dailySeries[0].date, "2026-11-16");
  assert.equal(result.periods.today.platforms.web.events.app_started, 2);
  assert.equal(result.periods.today.unclassifiedEvents, 1);
  assert.equal(JSON.stringify(result.dailySeries).includes("private"), false);
});

test("missing daily documents are not represented as observed zero days", async () => {
  const result = await handler(fakeFirestore())(adminRequest());
  assert.deepEqual(result.dailySeries, []);
  assert.equal(result.periods.last30Days.observedDays, 0);
  assert.equal(result.periods.last30Days.totalEvents, 0);
});

const inventoryFilament = (extra = {}) => ({
  brand: "private brand", material: "PLA", diameter: 1.75,
  totalWeight: 1000, remainingWeight: 500, price: 20,
  nozzleTemp: 200, bedTemp: 60, ...extra,
});
const inventoryJob = {projectName: "private project", color: 0,
  weightUsed: 20, totalCost: 1, date: "2026-11-15T00:00:00Z"};

test("inventory totals count multiple spools and legacy fallback", async () => {
  const fake = fakeFirestore({appData: [
    {id: "main", uid: "u1", data: {filaments: [
      inventoryFilament({spools: [{weight: 0}, {weight: 500}]}),
      inventoryFilament(), inventoryFilament({spools: []}),
    ], jobs: [inventoryJob]}},
    {id: "main", uid: "u2", data: {filaments: [], jobs: [inventoryJob]}},
  ]});
  const result = await handler(fake)(adminRequest());
  assert.deepEqual(result.operational.inventory,
      {filaments: 3, spools: 4, printJobs: 2});
  assert.equal(JSON.stringify(result).includes("private project"), false);
  assert.equal(JSON.stringify(result).includes("private brand"), false);
  assert.equal(fake.counters.reads, 3);
});

test("inventory excludes malformed entries and invalid spool weights", async () => {
  const fake = fakeFirestore({appData: [
    {id: "main", uid: "u1", data: {filaments: [null, {},
      inventoryFilament({spools: [{weight: -1}, {weight: "500"}, {weight: 5}]}),
    ], jobs: [null, {}, inventoryJob]}},
    {id: "main", uid: "u2", data: {filaments: {}, jobs: "invalid"}},
  ]});
  const result = await handler(fake)(adminRequest());
  assert.deepEqual(result.operational.inventory,
      {filaments: 1, spools: 1, printJobs: 1});
});

test("inventory excludes admin and duplicate or non-main documents", async () => {
  const data = {filaments: [inventoryFilament()], jobs: [inventoryJob]};
  const fake = fakeFirestore({appData: [
    {id: "main", uid: ADMIN, data}, {id: "other", uid: "u2", data},
    {id: "main", uid: "u1", data}, {id: "main", uid: "u1", data},
  ]});
  const result = await handler(fake)(adminRequest());
  assert.deepEqual(result.operational.inventory,
      {filaments: 1, spools: 1, printJobs: 1});
});


test("premium classifies selected Google tokens without exposing identifiers", async () => {
  const google = {googlePlaySubscriptionState: "SUBSCRIPTION_STATE_ACTIVE",
    googlePlayExpiryTime: "2027-01-01T00:00:00Z"};
  const fake = fakeFirestore({appData: [true, false, null, null].map((v, i) =>
    ({id: "main", uid: `u${i}`, data: {...google,
      googlePlayPurchaseTokenHash: `token${i}`}})), purchases: [
    {data: {provider: "google_play", uid: "u0", purchaseTokenHash: "token0", testPurchase: true}},
    {data: {provider: "google_play", uid: "u1", purchaseTokenHash: "token1", testPurchase: false}},
    {data: {provider: "google_play", uid: "u2", purchaseTokenHash: "token2"}},
    {data: {provider: "google_play", uid: "other", purchaseTokenHash: "token3", testPurchase: false}},
  ]});
  const {operational} = await handler(fake)(adminRequest());
  assert.equal(operational.premium.googlePlayTestActive, 1);
  assert.equal(operational.premium.googlePlayNonTestActive, 1);
  assert.equal(operational.premium.googlePlayUnclassifiedActive, 2);
  assert.equal(operational.premium.activeTotal, 4);
  assert.equal(fake.counters.reads, 3);
  assert.ok(!JSON.stringify(operational).includes("token0"));
});

test("recorded trials expire at seven days and premium takes precedence", async () => {
  const active = {trialUsed: true, trialStart: "2026-11-10T12:00:00Z"};
  const fake = fakeFirestore({appData: [active,
    {trialUsed: true, trialStart: "2026-11-09T12:00:00Z"},
    {...active, manualPremium: true}, {trialUsed: true},
    {trialUsed: true, trialStart: "2026-11-17T12:00:00Z"}, {},
  ].map((data, i) => ({id: "main", uid: `u${i}`, data}))});
  const {premium} = (await handler(fake)(adminRequest())).operational;
  assert.equal(premium.recordedTrialActive, 1);
  assert.equal(premium.recordedTrialExpired, 1);
  assert.equal(premium.trialUnclassified, 3);
  assert.equal(premium.manualActive, 1);
});

test("premium separates legacy and manual access while deduplicating totals", async () => {
  const fake = fakeFirestore({appData: [
    {premiumActive: true, premiumProvider: "paypal", manualPremium: true},
    {premiumActive: true},
    {paddleEnvironment: "live", paddleSubscriptionStatus: "active",
      paddleCurrentPeriodEnd: "2027-01-01T00:00:00Z", manualPremium: true},
  ].map((data, i) => ({id: "main", uid: `u${i}`, data}))});
  const {premium} = (await handler(fake)(adminRequest())).operational;
  assert.equal(premium.activeTotal, 3);
  assert.equal(premium.manualActive, 2);
  assert.equal(premium.legacyPayPalActive, 1);
  assert.equal(premium.legacyUnverifiedActive, 1);
  assert.equal(premium.paddleYearlyActive, 1);
});

test("financial totals separate classified purchases and recorded refunds", async () => {
  const paddle = {provider: "paddle", environment: "live", currency: "EUR", amount: 1999};
  const google = {provider: "google_play", currency: "EUR", amount: 249, plan: "monthly"};
  const fake = fakeFirestore({purchases: [
    {...paddle, refundedAmount: 500, refundAdjustments: [{id: "private", amount: 500}]},
    {...paddle, refundedAmount: 100}, {...paddle, environment: "sandbox"},
    {...google, testPurchase: false}, {...google, testPurchase: true}, google,
    {...google, uid: ADMIN, testPurchase: false},
  ].map((data) => ({data}))});
  const financial = (await handler(fake)(adminRequest())).operational.purchases.financial;
  const totals = financial.totals;
  assert.equal(totals.paddleLive.grossAmountCents, 3998);
  assert.equal(totals.paddleLive.recordedRefundAmountCents, 600);
  assert.equal(totals.paddleLive.amountAfterRecordedRefundsCents, 3398);
  assert.equal(totals.paddleLive.refundedPurchaseCount, 2);
  assert.equal(totals.paddleLive.recordedRefundAdjustmentCount, 1);
  assert.equal(totals.paddleLive.refundAdjustmentCountUnknownPurchases, 1);
  assert.equal(totals.googlePlayNonTest.count, 1);
  assert.equal(totals.googlePlayUnclassified.count, 1);
  assert.equal(totals.googlePlayNonTest.recordedRefundAmountCents, null);
  assert.equal(totals.combinedGrossAmountCents, 4247);
  assert.equal(JSON.stringify(financial).includes("private"), false);
  assert.equal(fake.counters.reads, 3);
});

test("financial UTC purchase cohorts exclude missing and future timestamps", async () => {
  const base = {provider: "google_play", currency: "EUR", amount: 249, testPurchase: false};
  const dates = [{toDate: () => new Date("2026-11-16T00:00:00Z")},
    "2026-11-15T23:59:59Z", "2026-11-10T00:00:00Z", "2026-11-01T00:00:00Z",
    "2026-10-18T00:00:00Z", "2026-10-17T00:00:00Z", undefined,
    "invalid", "2026-11-16T13:00:00Z"];
  const fake = fakeFirestore({purchases: dates.map((purchasedAt) => ({data: {...base, purchasedAt}}))});
  const f = (await handler(fake)(adminRequest())).operational.purchases.financial;
  assert.equal(f.totals.googlePlayNonTest.count, 9);
  assert.equal(f.undated.googlePlayNonTest.count, 3);
  for (const [key, count] of Object.entries({today: 1, yesterday: 1,
    last7Days: 3, last30Days: 5, currentMonth: 4})) {
    assert.equal(f.purchaseCohorts[key].googlePlayNonTest.count, count);
  }
});

test("financial refund cohorts do not imply refund dates or invent adjustment counts", async () => {
  const data = {provider: "paddle", environment: "live", currency: "EUR", amount: 1999,
    purchasedAt: "2026-11-15T00:00:00Z", refundedAmount: 500,
    refundAdjustments: [{id: "same", amount: 250}, {id: "same", amount: 250}]};
  const f = (await handler(fakeFirestore({purchases: [{data}]}))(adminRequest())).operational.purchases.financial;
  assert.equal(f.refundDateAvailable, false);
  assert.equal(f.googlePlayRefundDataAvailable, false);
  assert.equal(f.purchaseCohorts.yesterday.paddleLive.recordedRefundAmountCents, 500);
  assert.equal(f.purchaseCohorts.today.paddleLive.recordedRefundAmountCents, 0);
  assert.equal(f.totals.paddleLive.refundAdjustmentCountUnknownPurchases, 1);
});


test("invalid and future days are excluded from every aggregate", async () => {
  const invalid = (id) => day(id, 100, {guest_started: 20, app_started: 30},
      {dashboard: 50}, {web: {totalEvents: 80, events: {app_started: 30},
        screenViews: {dashboard: 50}}});
  const valid = day("2026-11-16", 4, {guest_started: 1, app_started: 2},
      {dashboard: 1}, {web: {totalEvents: 3, events: {app_started: 2},
        screenViews: {dashboard: 1}}});
  const baseline = await handler(fakeFirestore({daily: [valid]}))(adminRequest());
  const fake = fakeFirestore({daily: [valid, invalid("2026-11-17"),
    invalid("2026-02-30"), invalid("2026-13-01"), invalid("invalid"),
    invalid("2026-1-01")]});
  const result = await handler(fake)(adminRequest());
  assert.deepEqual(result, baseline);
  assert.equal(fake.counters.reads, 3);
});

test("valid historical days remain in lifetime totals outside recent periods", async () => {
  const result = await handler(fakeFirestore({daily: [
    day("2026-09-25", 2, {guest_started: 2}),
    day("2026-11-16", 1, {app_started: 1}),
    day("2026-11-17", 100, {guest_started: 100}),
  ]}))(adminRequest());
  assert.equal(result.usage.totalEvents, 3);
  assert.equal(result.guests.startsTotal, 2);
  assert.equal(result.periods.last30Days.totalEvents, 1);
  assert.equal(result.dailySeries.length, 2);
  assert.equal(result.unclassifiedEvents, 3);
});
