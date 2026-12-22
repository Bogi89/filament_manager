"use strict";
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

const inventoryFilament = (extra = {}) => ({
  brand: "private brand", material: "PLA", diameter: 1.75,
  totalWeight: 1000, remainingWeight: 500, price: 20,
  nozzleTemp: 200, bedTemp: 60, ...extra,
});
const inventoryJob = {projectName: "private project", color: 0,
  weightUsed: 20, totalCost: 1, date: "2026-11-15T00:00:00Z"};


async function createFixture() {
  const google = {provider: "google_play", currency: "EUR", amount: 249, plan: "monthly", purchasedAt: "2026-11-16T00:00:00Z"};
  const fake = fakeFirestore({daily: [
    day("2026-11-15", 1, {guest_started: 1}),
    day("2026-11-16", 3, {app_started: 1, screen_viewed: 1, guest_started: 1}, {dashboard: 1}, {web: {totalEvents: 2, events: {app_started: 1, screen_viewed: 1}, screenViews: {dashboard: 1}}, android: {totalEvents: 1, events: {guest_started: 1}}}),
  ], appData: [{id: "main", uid: "fixture-user", data: {filaments: [inventoryFilament({spools: [{weight: 0}, {weight: 500}]})], jobs: [inventoryJob], googlePlaySubscriptionState: "SUBSCRIPTION_STATE_ACTIVE", googlePlayExpiryTime: "2027-01-01T00:00:00Z", googlePlayPurchaseTokenHash: "fixture-token"}}], purchases: [
    {data: {...google, uid: "fixture-user", purchaseTokenHash: "fixture-token", testPurchase: true}},
    {data: {...google, testPurchase: false}}, {data: google},
    {data: {provider: "paddle", environment: "live", currency: "EUR", amount: 1999, refundedAmount: 500, purchasedAt: "2026-11-15T00:00:00Z"}},
  ]});
  const enabled = await handler(fake, {auth: auth([{uid: "fixture-user", email: "fixture@example.test", metadata: {creationTime: "2026-11-16T08:00:00Z"}}])})(adminRequest());
  const disabled = await handler(fakeFirestore(), {enabled: false})(adminRequest());
  return {enabled, disabled};
}
module.exports = {createFixture};
if (require.main === module) {
  createFixture().then((value) => process.stdout.write(JSON.stringify(value, null, 2) + "\n")).catch((error) => {console.error(error); process.exitCode = 1;});
}
