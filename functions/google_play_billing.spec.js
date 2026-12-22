"use strict";
const {test} = require("node:test");
const assert = require("node:assert/strict");
const crypto = require("node:crypto");
const {createGooglePlayBilling} = require("./google_play_billing");
const hash = (value) => crypto.createHash("sha256").update(value).digest("hex");
class HttpsError extends Error {
  constructor(code, message) { super(message); this.code = code; }
}
function fixture() {
  const records = new Map();
  const logs = [];
  const events = [];
  const ref = (path) => ({path, async get() { return snapshot(this); }});
  const snapshot = (r) => ({exists: records.has(r.path), data: () => records.get(r.path)});
  const state = {locked: false, error: null, calls: 0, subscription: {
    externalAccountIdentifiers: {obfuscatedExternalAccountId: hash("alice")},
    subscriptionState: "SUBSCRIPTION_STATE_ACTIVE",
    lineItems: [{productId: "filalog_premium", expiryTime: "2099-01-01T00:00:00Z", offerDetails: {basePlanId: "monthly"}}],
  }};
  const db = {collection: (name) => ({doc: (id) => ref(`${name}/${id}`), where: (_, __, uid) => ({name, uid})}),
    async runTransaction(fn) {
      const writes = [];
      const result = await fn({get: async (r) => r.name ? {docs: [...records].filter(([key, data]) => key.startsWith(r.name + "/") && data.uid === r.uid).map(([key, data]) => ({id: key.split("/")[1], data: () => data}))} : snapshot(r), set: (r, data, options) => writes.push([r, data, options])});
      for (const [r, data, options] of writes) records.set(r.path, {...(options?.merge ? records.get(r.path) : {}), ...data});
      return result;
    }};
  const logger = Object.fromEntries(["info", "warn", "error"].map((level) => [level, (...args) => logs.push(args)]));
  const handlers = createGooglePlayBilling({db, FieldValue: {serverTimestamp: () => 1}, HttpsError,
    onCall: (_, fn) => fn, onMessagePublished: (_, fn) => fn, logger,
    androidPublisher: {purchases: {subscriptionsv2: {get: async () => {state.calls++; if (state.error) throw state.error; return {data: state.subscription};}}}},
    recordServerEvent: (tx, event) => {events.push(event);},
    getUserAccessReference: (uid) => ref(`access/${uid}`),
    assertAccountNotDeletingInTransaction: async () => {if (state.locked) throw new HttpsError("failed-precondition", "locked");},
  });
  const verify = (uid = "alice", token = "secret-token") => handlers.verifyGooglePlaySubscription({auth: uid ? {uid} : null, data: {purchaseToken: token}});
  const rtdn = (token = "secret-token") => handlers.googlePlayRtdn({data: {message: {messageId: "private-message", json: {packageName: "de.filalog.app", subscriptionNotification: {purchaseToken: token, notificationType: 3}}}}});
  return {state, records, logs, events, verify, rtdn, handlers};
}
test("authentication and token validation precede API access", async () => {
  const f = fixture(); await assert.rejects(f.verify(null), {code: "unauthenticated"}); await assert.rejects(f.verify("alice", ""), {code: "invalid-argument"}); assert.equal(f.state.calls, 0);
});
test("foreign account rejected without writes", async () => {
  const f = fixture(); await assert.rejects(f.verify("bob"), {code: "permission-denied"}); assert.equal(f.records.size, 0);
});
test("verified purchase stored once without raw token", async () => {
  const f = fixture(); assert.equal((await f.verify()).verified, true); await f.verify(); assert.equal(f.records.size, 3); assert.equal(f.records.get("access/alice").premiumActive, true); assert.doesNotMatch(JSON.stringify([...f.records]), /secret-token/); assert.doesNotMatch(JSON.stringify(f.logs), /alice|secret-token|2099/);
});
test("expired purchase rejected", async () => {
  const f = fixture(); f.state.subscription.lineItems[0].expiryTime = "2000-01-01T00:00:00Z"; await assert.rejects(f.verify(), {code: "failed-precondition"}); assert.equal(f.records.size, 0);
});
test("deletion lock prevents writes", async () => {
  const f = fixture(); f.state.locked = true; await assert.rejects(f.verify(), {code: "failed-precondition"}); assert.equal(f.records.size, 0);
});
test("verification API errors expose only numeric HTTP status", async () => {
  const f = fixture(); f.state.error = Object.assign(new Error("secret-token"), {response: {status: 503, data: {uid: "alice", token: "secret-token"}}}); await assert.rejects(f.verify(), {code: "internal"}); assert.deepEqual(f.logs[0][1], {status: 503}); assert.doesNotMatch(JSON.stringify(f.logs), /alice|secret-token/);
});
test("RTDN API failure is sanitized", async () => {
  const f = fixture(); await f.verify(); f.state.error = Object.assign(new Error("secret-token"), {response: {status: 503, data: "alice"}}); await assert.rejects(f.rtdn(), {message: "Google Play RTDN API request failed"}); assert.doesNotMatch(JSON.stringify(f.logs), /alice|secret-token|private-message/);
});
test("RTDN expiry preserves active Paddle entitlement", async () => {
  const f = fixture(); await f.verify(); Object.assign(f.records.get("access/alice"), {paddleEnvironment: "live", paddleSubscriptionStatus: "active", paddleCurrentPeriodEnd: "2099-01-01T00:00:00Z"}); f.state.subscription.subscriptionState = "SUBSCRIPTION_STATE_EXPIRED"; await f.rtdn(); assert.equal(f.records.get("access/alice").premiumProvider, "paddle"); assert.equal(f.records.get("access/alice").premiumActive, true); assert.doesNotMatch(JSON.stringify(f.logs), /alice|secret-token|private-message|2099/);
});

test("expiry of older token preserves newer entitlement", async () => {
  const f = fixture(); await f.verify();
  f.state.subscription.lineItems[0].expiryTime = "2099-02-01T00:00:00Z";
  await f.verify("alice", "new-token");
  f.state.subscription.subscriptionState = "SUBSCRIPTION_STATE_EXPIRED";
  await f.rtdn(); await f.rtdn();
  const access = f.records.get("access/alice");
  assert.equal(access.premiumActive, true);
  assert.equal(access.googlePlayPurchaseTokenHash, hash("new-token"));
  assert.equal([...f.records.keys()].filter(k => k.startsWith("purchaseAnalytics/")).length, 2);
  await f.rtdn("new-token");
  assert.equal(f.records.get("access/alice").premiumActive, false);
});


test("renewal extends entitlement without duplicate purchase", async () => {
  const f = fixture(); await f.verify();
  f.state.subscription.lineItems[0].expiryTime = "2099-03-01T00:00:00Z";
  await f.rtdn(); await f.rtdn();
  assert.equal(f.records.get("access/alice").googlePlayExpiryTime, "2099-03-01T00:00:00Z");
  assert.equal(f.records.size, 3);
});
test("cancellation retains access until expiry", async () => {
  const f = fixture(); await f.verify();
  f.state.subscription.subscriptionState = "SUBSCRIPTION_STATE_CANCELED";
  await f.rtdn(); assert.equal(f.records.get("access/alice").premiumActive, true);
  f.state.subscription.lineItems[0].expiryTime = "2000-01-01T00:00:00Z";
  await f.rtdn(); assert.equal(f.records.get("access/alice").premiumActive, false);
});
test("grace period retains access but hold and pause revoke it", async () => {
  const f = fixture(); await f.verify();
  for (const [state, expected] of [["IN_GRACE_PERIOD", true], ["ON_HOLD", false], ["PAUSED", false], ["ACTIVE", true]]) {
    f.state.subscription.subscriptionState = "SUBSCRIPTION_STATE_" + state;
    await f.rtdn(); assert.equal(f.records.get("access/alice").premiumActive, expected);
  }
});
test("voided subscription checks authoritative status instead of assuming revocation", async () => {
  const f = fixture(); await f.verify();
  const event = {data: {message: {json: {packageName: "de.filalog.app", voidedPurchaseNotification: {productType: 1, purchaseToken: "secret-token", refundType: 1}}}}};
  await f.handlers.googlePlayRtdn(event);
  assert.equal(f.records.get("access/alice").premiumActive, true);
  f.state.subscription.subscriptionState = "SUBSCRIPTION_STATE_EXPIRED";
  await f.handlers.googlePlayRtdn(event);
  assert.equal(f.records.get("access/alice").premiumActive, false);
  event.data.message.json.voidedPurchaseNotification.productType = 2;
  const calls = f.state.calls; await f.handlers.googlePlayRtdn(event); assert.equal(f.state.calls, calls);
});
test("malformed RTDN JSON is ignored without exposing payload", async () => {
  const f = fixture(); await f.handlers.googlePlayRtdn({data: {message: {get json() {throw new Error("secret-token");}}}});
  assert.equal(f.state.calls, 0); assert.doesNotMatch(JSON.stringify(f.logs), /secret-token/);
});

test("late RTDN after account deletion cannot recreate removed records", async () => {
  const f = fixture();
  await f.verify();
  f.records.delete(`googlePlaySubscriptions/${hash("secret-token")}`);
  f.records.delete("access/alice");
  for (const [key, data] of f.records) {
    if (key.startsWith("purchaseAnalytics/")) delete data.uid;
  }
  f.state.locked = true;
  const before = JSON.stringify([...f.records]);
  const calls = f.state.calls;
  await f.rtdn();
  assert.equal(f.state.calls, calls);
  assert.equal(JSON.stringify([...f.records]), before);
});

test("RTDN with an existing mapping cannot write during account deletion", async () => {
  const f = fixture();
  await f.verify();
  f.state.locked = true;
  f.state.subscription.lineItems[0].expiryTime = "2099-04-01T00:00:00Z";
  const before = JSON.stringify([...f.records]);
  const calls = f.state.calls;
  await assert.rejects(f.rtdn(), {code: "failed-precondition"});
  assert.equal(f.state.calls, calls);
  assert.equal(JSON.stringify([...f.records]), before);
});

test("live purchase emits one server event across repeated verification", async () => {
  const f = fixture(); await f.verify(); await f.verify();
  assert.deepEqual(f.events, [{eventName: "premium_purchase_completed", platform: "android", uid: "alice"}]);
  assert.equal(f.records.get(`purchaseAnalytics/google_play_${hash("secret-token")}`).testPurchase, false);
});
test("test purchase retains access without emitting a live event", async () => {
  const f = fixture(); f.state.subscription.testPurchase = {};
  await f.verify(); await f.verify();
  assert.equal(f.events.length, 0);
  assert.equal(f.records.get("access/alice").premiumActive, true);
  assert.equal(f.records.get(`purchaseAnalytics/google_play_${hash("secret-token")}`).testPurchase, true);
});
test("legacy purchase is classified on verification without replaying event", async () => {
  const f = fixture(); const key = `purchaseAnalytics/google_play_${hash("secret-token")}`;
  f.records.set(key, {uid: "alice", amount: 249});
  f.state.subscription.testPurchase = {}; await f.verify();
  assert.equal(f.records.get(key).testPurchase, true);
  assert.equal(f.events.length, 0);
});
