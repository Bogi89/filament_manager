"use strict";

const test = require("node:test");
const assert = require("node:assert/strict");
const fs = require("node:fs");
const vm = require("node:vm");
const path = require("node:path");

/**
 * Builds an isolated in-memory Firestore fixture for Paddle webhook tests.
 * @return {object} Test database, documents, processor, and event factory.
 */
function fixture() {
  const records = new Map();
  const versions = new Map();
  const increment = (n) => ({inc: n});
  const FieldValue = {
    serverTimestamp: () => new Date(),
    increment,
  };

  /**
   * Creates a Firestore-like document reference.
   * @param {string} key Document path.
   * @return {object} Document reference.
   */
  function ref(key) {
    return {
      key,
      collection: (c) => ({doc: (id) => ref(`${key}/${c}/${id}`)}),
      get: async () => snap(key),
    };
  }

  /**
   * Creates a Firestore-like document snapshot.
   * @param {string} key Document path.
   * @return {object} Document snapshot.
   */
  function snap(key) {
    return {
      exists: records.has(key),
      data: () => records.get(key),
    };
  }

  const db = {
    collection: (c) => ({doc: (id) => ref(`${c}/${id}`)}),
    async runTransaction(fn) {
      const reads = new Map();
      const writes = [];
      const tx = {
        get: async (r) => {
          reads.set(r.key, versions.get(r.key) || 0);
          return snap(r.key);
        },
        set: (r, d) => writes.push([r.key, d, "set"]),
        update: (r, d) => writes.push([r.key, d, "update"]),
        create: (r, d) => writes.push([r.key, d, "create"]),
      };
      const result = await fn(tx);
      for (const [key, version] of reads) {
        if ((versions.get(key) || 0) !== version) {
          throw Error("conflict");
        }
      }
      for (const [key, data, mode] of writes) {
        if (mode === "create" && records.has(key)) {
          throw Error("already exists");
        }
        if (mode === "update" && !records.has(key)) {
          throw Error("missing");
        }
        const next = {...(records.get(key) || {})};
        for (const [field, value] of Object.entries(data)) {
          next[field] = value && value.inc !== undefined ?
            (next[field] || 0) + value.inc : value;
        }
        records.set(key, next);
        versions.set(key, (versions.get(key) || 0) + 1);
      }
      return result;
    },
  };

  /**
   * Loads the processor with local Firebase dependency substitutes.
   * @param {string} filename Module filename.
   * @return {object} Processor module exports.
   */
  function loader(filename) {
    const source = fs.readFileSync(path.join(__dirname, filename), "utf8");
    const module = {exports: {}};
    const wrapper = `(function(require,module,exports){${source}\n})`;
    const factory = vm.runInNewContext(wrapper, {
      Date, Error, TypeError, Set, Number, Promise, Map, NaN,
    }, {filename});
    factory((name) => {
      if (name === "node:crypto") {
        return require(name);
      }
      if (name === "firebase-admin/firestore") {
        return {FieldValue};
      }
      if (name === "./account_deletion_lock") {
        return {
          assertAccountNotDeletingInTransaction: async (tx, uid, db) => {
            const lock = await tx.get(
                db.collection("accountDeletionLocks").doc(uid));
            if (lock.exists) {
              throw Error("account-deletion-locked");
            }
          },
        };
      }
      if (name === "./monitoring_v2/paddle_amounts") {
        return {
          inspectPaddleTransactionTotals: () => ({
            valid: true,
            isPositiveAmount: true,
            totalMinor: 1999,
          }),
        };
      }
      throw Error(name);
    }, module, module.exports);
    return module.exports;
  }

  const api = loader("paddle_webhook_processor.js")
      .createPaddleWebhookProcessor({
        db,
        recordServerEvent: () => {},
        logger: {error: () => {}},
        prices: {live: {priceId: "price", productId: "product"}},
      });

  /**
   * Creates a valid Paddle transaction event.
   * @param {string} id Event identifier.
   * @return {object} Paddle event.
   */
  function event(id = "evt1") {
    return {
      eventId: id,
      eventType: "transaction.completed",
      occurredAt: "2026-11-17T10:00:00Z",
      data: {
        id: "txn1",
        subscriptionId: "sub1",
        customerId: "cust1",
        status: "completed",
        currencyCode: "EUR",
        customData: {checkoutReference: "checkout1"},
        items: [{
          quantity: 1,
          price: {
            id: "price",
            productId: "product",
            unitPrice: {amount: "1999", currencyCode: "EUR"},
            billingCycle: {interval: "year", frequency: 1},
          },
        }],
      },
    };
  }
  return {db, records, api, event};
}

/**
 * Creates a Paddle subscription lifecycle event.
 * @param {string} id Event identifier.
 * @param {string} type Paddle event type.
 * @param {string} time Event timestamp.
 * @param {string} status Subscription status.
 * @return {object} Paddle event.
 */
function lifecycle(id, type, time, status) {
  return {
    eventId: id,
    eventType: type,
    occurredAt: time,
    data: {
      id: "sub1",
      customerId: "cust1",
      status,
      currentBillingPeriod: {
        startsAt: "2026-11-01T00:00:00Z",
        endsAt: "2026-12-01T00:00:00Z",
      },
    },
  };
}

/**
 * Prepares a valid checkout reference.
 * @param {object} f Test fixture.
 * @return {void}
 */
function checkout(f) {
  f.records.set("paddleCheckoutReferences/checkout1", {
    uid: "user1",
    used: false,
  });
}

test("transaction grants entitlement and records one purchase", async () => {
  const f = fixture();
  checkout(f);
  assert.equal((await f.api.handle(f.event(), "live")).processed, true);
  assert.equal(f.records.get("users/user1/appData/main").premiumActive, true);
  assert.equal(f.records.get("purchaseAnalytics/paddle_txn1").uid, "user1");
  assert.equal(f.records.get("paddleCheckoutReferences/checkout1").used, true);
  assert.equal((await f.api.handle(f.event(), "live")).status, "complete");
  const purchases = [...f.records.keys()].filter(
      (key) => key.startsWith("purchaseAnalytics/"));
  assert.equal(purchases.length, 1);
});

test("missing owner is retryable without consuming event", async () => {
  const f = fixture();
  await assert.rejects(f.api.handle(f.event(), "live"),
      /owner not resolved/);
  const webhook = f.records.get("paddleWebhookEvents/live_evt1");
  assert.equal(webhook.processingStatus, "RETRYABLE");
  checkout(f);
  assert.equal((await f.api.handle(f.event(), "live")).processed, true);
});

test("existing mapping cannot be assigned to another user", async () => {
  const f = fixture();
  checkout(f);
  f.records.set("paddleSubscriptions/sub1", {
    uid: "user2",
    customerId: "cust1",
    environment: "live",
  });
  await assert.rejects(f.api.handle(f.event(), "live"),
      /ownership conflict/);
  assert.equal(f.records.has("purchaseAnalytics/paddle_txn1"), false);
});

test("account deletion lock prevents premium grant", async () => {
  const f = fixture();
  checkout(f);
  f.records.set("accountDeletionLocks/user1", {status: "deleting"});
  await assert.rejects(f.api.handle(f.event(), "live"),
      /account-deletion-locked/);
  assert.equal(f.records.has("users/user1/appData/main"), false);
});

test("older activation cannot reverse later cancellation", async () => {
  const f = fixture();
  checkout(f);
  await f.api.handle(f.event(), "live");
  await f.api.handle(lifecycle(
      "cancel", "subscription.canceled", "2026-11-19T10:00:00Z",
      "canceled"), "live");
  assert.equal(f.records.get("users/user1/appData/main").premiumActive, false);
  await f.api.handle(lifecycle(
      "older", "subscription.activated", "2026-11-18T10:00:00Z",
      "active"), "live");
  assert.equal(f.records.get("users/user1/appData/main").premiumActive, false);
});

test("Google Play entitlement survives Paddle cancellation", async () => {
  const f = fixture();
  checkout(f);
  await f.api.handle(f.event(), "live");
  const accessKey = "users/user1/appData/main";
  f.records.set(accessKey, {
    ...f.records.get(accessKey),
    googlePlaySubscriptionState: "SUBSCRIPTION_STATE_ACTIVE",
    googlePlayExpiryTime: "2099-01-01T00:00:00Z",
  });
  await f.api.handle({
    eventId: "cancel",
    eventType: "subscription.canceled",
    occurredAt: "2026-11-19T10:00:00Z",
    data: {id: "sub1", customerId: "cust1", status: "canceled"},
  }, "live");
  assert.equal(f.records.get(accessKey).premiumActive, true);
  assert.equal(f.records.get(accessKey).premiumProvider, "google_play");
});

test("checkout reference cannot be reused", async () => {
  const f = fixture();
  checkout(f);
  await f.api.handle(f.event(), "live");
  const second = f.event("evt2");
  second.data.id = "txn2";
  await assert.rejects(f.api.handle(second, "live"), /already used/);
  assert.equal(f.records.has("purchaseAnalytics/paddle_txn2"), false);
});

test("in-flight webhook is busy without granting access", async () => {
  const f = fixture();
  checkout(f);
  f.records.set("paddleWebhookEvents/live_evt1", {
    eventId: "evt1",
    eventType: "transaction.completed",
    environment: "live",
    processingStatus: "PROCESSING",
    leaseOwner: "other-worker",
    leaseExpiresAt: new Date(Date.now() + 60000),
  });
  assert.equal((await f.api.handle(f.event(), "live")).status, "busy");
  assert.equal(f.records.has("users/user1/appData/main"), false);
});

test("expired webhook lease can be reclaimed", async () => {
  const f = fixture();
  checkout(f);
  f.records.set("paddleWebhookEvents/live_evt1", {
    eventId: "evt1",
    eventType: "transaction.completed",
    environment: "live",
    processingStatus: "PROCESSING",
    leaseOwner: "dead-worker",
    leaseExpiresAt: new Date(0),
  });
  assert.equal((await f.api.handle(f.event(), "live")).processed, true);
});
