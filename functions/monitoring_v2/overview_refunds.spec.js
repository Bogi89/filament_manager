"use strict";

const test = require("node:test");
const assert = require("node:assert/strict");
const fs = require("node:fs");
const vm = require("node:vm");
const path = require("node:path");

function handler(purchases) {
  const config = {
    isAdmin: (uid) => uid === "admin",
    isMonitoringEnabled: () => true,
    COLLECTIONS: {generations: "generations"},
    MONITORING_GENERATION: "test",
  };
  const query = (rows) => ({
    limit: () => ({get: async () => ({
      size: rows.length, docs: rows.map((data) => ({data: () => data})),
    })}),
  });
  const db = {
    collection: (name) => name === "purchaseAnalytics" ? query(purchases) :
      {doc: () => ({collection: () => query([])})},
    collectionGroup: () => query([]),
  };
  const module = {exports: {}};
  const source = fs.readFileSync(path.join(__dirname, "overview.js"), "utf8");
  const factory = vm.runInThisContext(`(function(require,module,exports){${source}\n})`);
  factory((name) => {
    if (name === "firebase-functions/v2/https") return {HttpsError: class extends Error { constructor(code, message) { super(message); this.code = code; } }};
    if (name === "./config") return config;
    if (name === "./events") return {
      ALLOWED_EVENTS: [], PLATFORM_NAMES: [], SCREEN_NAMES: [],
    };
    if (name === "./auth_accounts") return {countAuthAccounts: async () => null};
    throw new Error(name);
  }, module, module.exports);
  return module.exports.createOverviewHandler(db, {config});
}

test("overview deducts refunds without changing purchase counts or Google totals", async () => {
  const paddle = {provider: "paddle", environment: "live", currency: "EUR", amount: 1999};
  const get = handler([
    paddle, {...paddle, refundedAmount: 500}, {...paddle, refundedAmount: 1999},
    {...paddle, environment: "sandbox"}, {...paddle, uid: "admin"},
    {provider: "google_play", currency: "EUR", amount: 249, plan: "monthly"},
  ]);
  const result = await get({auth: {uid: "admin"}});
  assert.equal(result.operational.purchases.paddleLive.count, 3);
  assert.equal(result.operational.purchases.paddleLive.amountCents, 3498);
  assert.equal(result.operational.purchases.googlePlay.amountCents, 249);
});

test("overview rejects inconsistent refund amounts", async () => {
  const get = handler([{provider: "paddle", environment: "live",
    currency: "EUR", amount: 1999, refundedAmount: 2000}]);
  await assert.rejects(get({auth: {uid: "admin"}}), /Invalid Paddle refund totals/);
});

test("overview excludes classified Google test purchases", async () => {
  const purchase = {provider: "google_play", currency: "EUR", amount: 249, plan: "monthly"};
  const result = await handler([{...purchase, testPurchase: true}, {...purchase, testPurchase: false}, purchase])({auth: {uid: "admin"}});
  assert.equal(result.operational.purchases.googlePlay.count, 2);
  assert.equal(result.operational.purchases.googlePlay.amountCents, 498);
});
