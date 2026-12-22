"use strict";

const crypto = require("node:crypto");
const {FieldValue} = require("firebase-admin/firestore");
const {assertAccountNotDeletingInTransaction} =
    require("./account_deletion_lock");
const {inspectPaddleTransactionTotals} =
    require("./monitoring_v2/paddle_amounts");

const {createPaddleRefundProcessor} = require("./paddle_refunds");

const LEASE_MS = 5 * 60 * 1000;
const SUPPORTED_LIFECYCLE = new Set([
  "subscription.activated", "subscription.updated", "subscription.canceled",
  "subscription.paused", "subscription.resumed", "subscription.past_due",
]);

/**
 * requiredString: Paddle webhook helper.
 * @param {*} value Input.
 * @param {*} name Input.
 * @return {*} Result.
 */
function requiredString(value, name) {
  if (typeof value !== "string" || !value.trim() || value.length > 512) {
    throw new Error(`Invalid Paddle ${name}`);
  }
  return value;
}
/**
 * validTime: Paddle webhook helper.
 * @param {*} value Input.
 * @param {*} name Input.
 * @return {*} Result.
 */
function validTime(value, name) {
  const parsed = typeof value === "string" ? Date.parse(value) : NaN;
  if (!Number.isFinite(parsed)) throw new Error(`Invalid Paddle ${name}`);
  return parsed;
}
/**
 * asDate: Paddle webhook helper.
 * @param {*} value Input.
 * @return {*} Result.
 */
function asDate(value) {
  if (value && typeof value.toMillis === "function") return value.toMillis();
  if (value instanceof Date) return value.getTime();
  return NaN;
}
/**
 * sameEvent: Paddle webhook helper.
 * @param {*} existing Input.
 * @param {*} eventId Input.
 * @param {*} eventType Input.
 * @param {*} environment Input.
 * @return {*} Result.
 */
function sameEvent(existing, eventId, eventType, environment) {
  return existing.eventId === eventId && existing.eventType === eventType &&
    existing.environment === environment;
}

/**
 * Returns a leased owner token, "complete", or "busy". Never acknowledges a
 * processing event as completed. A crashed worker can be reclaimed after TTL.
 * @return {object} Webhook processor.
 */
function createPaddleWebhookProcessor({db, recordServerEvent, logger, prices}) {
  if (!db || typeof recordServerEvent !== "function") {
    throw new TypeError("Invalid dependencies");
  }
  const processRefund = createPaddleRefundProcessor(db);
  const accessRef = (uid) => db.collection("users").doc(uid)
      .collection("appData").doc("main");
  const eventRef = (environment, eventId) =>
    db.collection("paddleWebhookEvents").doc(`${environment}_${eventId}`);
  const mappingRef = (subscriptionId) =>
    db.collection("paddleSubscriptions").doc(subscriptionId);

  /**
   * reserve: Paddle webhook helper.
   * @param {*} event Input.
   * @param {*} environment Input.
   * @return {Promise<*>} Result.
   */
  async function reserve(event, environment) {
    const eventId = requiredString(event.eventId, "eventId");
    const eventType = requiredString(event.eventType, "eventType");
    const reference = eventRef(environment, eventId);
    const owner = crypto.randomUUID();
    const now = Date.now();
    return db.runTransaction(async (tx) => {
      const snap = await tx.get(reference);
      if (snap.exists) {
        const current = snap.data() || {};
        if (!sameEvent(current, eventId, eventType, environment)) {
          throw new Error("Paddle event identity conflict");
        }
        if (current.processingStatus === "COMPLETED") {
          return {status: "complete"};
        }
        if (current.processingStatus === "PROCESSING" &&
            asDate(current.leaseExpiresAt) > now) return {status: "busy"};
      }
      tx.set(reference, {
        eventId, eventType, environment, processingStatus: "PROCESSING",
        leaseOwner: owner, leaseExpiresAt: new Date(now + LEASE_MS),
        updatedAt: FieldValue.serverTimestamp(),
        ...(!snap.exists ? {createdAt: FieldValue.serverTimestamp()} : {}),
      }, {merge: true});
      return {status: "owned", owner};
    });
  }

  /**
   * finish: Paddle webhook helper.
   * @param {*} event Input.
   * @param {*} environment Input.
   * @param {*} owner Input.
   * @param {*} status Input.
   * @return {Promise<*>} Result.
   */
  async function finish(event, environment, owner, status) {
    const reference = eventRef(environment, event.eventId);
    return db.runTransaction(async (tx) => {
      const snap = await tx.get(reference);
      const data = snap.exists ? snap.data() : null;
      if (!data || data.leaseOwner !== owner ||
          data.processingStatus !== "PROCESSING") {
        throw new Error("Paddle event lease lost");
      }
      if (status === "COMPLETED") {
        tx.update(reference, {processingStatus: "COMPLETED",
          completedAt: FieldValue.serverTimestamp(),
          leaseExpiresAt: new Date(0)});
      } else {
        tx.update(reference, {processingStatus: "RETRYABLE",
          leaseExpiresAt: new Date(0),
          updatedAt: FieldValue.serverTimestamp()});
      }
    });
  }

  /**
   * checkProduct: Paddle webhook helper.
   * @param {*} event Input.
   * @param {*} environment Input.
   * @return {*} Result.
   */
  function checkProduct(event, environment) {
    const data = event.data || {};
    const items = Array.isArray(data.items) ? data.items : [];
    const price = items.length === 1 && items[0] && items[0].price;
    const expected = prices[environment];
    if (!expected || data.status !== "completed" ||
        data.currencyCode !== "EUR" ||
        !price || items[0].quantity !== 1 || price.id !== expected.priceId ||
        price.productId !== expected.productId || !price.unitPrice ||
        price.unitPrice.amount !== "1999" ||
            price.unitPrice.currencyCode !== "EUR" ||
        !price.billingCycle || price.billingCycle.interval !== "year" ||
        price.billingCycle.frequency !== 1) return null;
    const totals = inspectPaddleTransactionTotals(event, {currency: "EUR"});
    return totals.valid ? totals : null;
  }

  /**
   * entitledGoogle: Paddle webhook helper.
   * @param {*} data Input.
   * @return {*} Result.
   */
  function entitledGoogle(data) {
    const expiry = Date.parse(data.googlePlayExpiryTime || "");
    return Number.isFinite(expiry) && expiry > Date.now() &&
      new Set(["SUBSCRIPTION_STATE_ACTIVE",
        "SUBSCRIPTION_STATE_IN_GRACE_PERIOD",
        "SUBSCRIPTION_STATE_CANCELED"]).has(data.googlePlaySubscriptionState);
  }
  /**
   * premiumFields: Paddle webhook helper.
   * @param {*} previous Input.
   * @param {*} paddleActive Input.
   * @return {*} Result.
   */
  function premiumFields(previous, paddleActive) {
    const google = entitledGoogle(previous);
    const paypal = previous.premiumProvider === "paypal" &&
        previous.premiumActive === true;
    const effective = paddleActive || google || paypal;
    return {
      premiumActive: effective,
      premiumProvider: google ? "google_play" : paddleActive ? "paddle" :
        paypal ? "paypal" : previous.premiumProvider || "paddle",
      ...(effective ? {premiumPlan: google ?
        (previous.googlePlayBasePlanId === "monthly" ? "monthly" :
            "yearly") : "yearly"} : {}),
    };
  }

  /**
   * processTransaction: Paddle webhook helper.
   * @param {*} event Input.
   * @param {*} environment Input.
   * @param {*} owner Input.
   * @return {Promise<*>} Result.
   */
  async function processTransaction(event, environment, owner) {
    const totals = checkProduct(event, environment);
    if (!totals) return {ignored: "invalid_transaction"};
    const data = event.data;
    const transactionId = requiredString(data.id, "transactionId");
    const subscriptionId = requiredString(data.subscriptionId,
        "subscriptionId");
    const customerId = requiredString(data.customerId, "customerId");
    const checkoutReference = data.customData &&
        data.customData.checkoutReference;
    const checkoutRef = typeof checkoutReference === "string" &&
        checkoutReference ?
      db.collection("paddleCheckoutReferences").doc(checkoutReference) : null;
    const mapRef = mappingRef(subscriptionId);
    const purchaseRef =
        db.collection("purchaseAnalytics").doc(`paddle_${transactionId}`);
    const evRef = eventRef(environment, event.eventId);
    const occurredAt = validTime(event.occurredAt, "occurredAt");

    return db.runTransaction(async (tx) => {
      // Every read precedes every write, including the deletion lock.
      const ev = await tx.get(evRef);
      if (!ev.exists || ev.data().leaseOwner !== owner ||
          ev.data().processingStatus !== "PROCESSING") {
        throw new Error("Paddle lease lost");
      }
      const [checkout, mapping, purchase] = await Promise.all([
        checkoutRef ? tx.get(checkoutRef) : Promise.resolve(null),
        tx.get(mapRef), tx.get(purchaseRef),
      ]);
      const checkoutData = checkout && checkout.exists ? checkout.data() : null;
      const mappingData = mapping.exists ? mapping.data() : null;
      const purchaseData = purchase.exists ? purchase.data() : null;
      let uid = checkoutData && checkoutData.uid;
      if (!uid && mappingData) uid = mappingData.uid;
      if (!uid && purchaseData) uid = purchaseData.uid;
      if (!uid) {
        throw new Error(
            "Paddle transaction owner not resolved; retry required",
        );
      }
      requiredString(uid, "uid");
      if (mappingData && (mappingData.uid !== uid ||
          mappingData.customerId !== customerId ||
          (mappingData.environment &&
              mappingData.environment !== environment))) {
        throw new Error("Paddle subscription mapping ownership conflict");
      }
      if (purchaseData && (purchaseData.uid !== uid ||
          purchaseData.transactionId !== transactionId ||
          purchaseData.subscriptionId !== subscriptionId ||
              purchaseData.environment !== environment)) {
        throw new Error("Paddle purchase ownership conflict");
      }
      if (checkoutData && !mappingData && !purchaseData) {
        const createdAt = asDate(checkoutData.createdAt);
        const expiresAt = checkoutData.expiresAt == null ?
          createdAt + 24 * 60 * 60 * 1000 : asDate(checkoutData.expiresAt);
        if (!Number.isFinite(createdAt) || !Number.isFinite(expiresAt) ||
            occurredAt < createdAt || occurredAt > expiresAt) {
          return {ignored: "expired_checkout_reference"};
        }
      }
      if (checkoutData) {
        if (checkoutData.used === true &&
            (checkoutData.paddleSubscriptionId !== subscriptionId ||
            (!mappingData && checkoutData.paddleTransactionId !== transactionId))) {
          throw new Error(
              "Paddle checkout reference already used for another purchase",
          );
        }
      }
      await assertAccountNotDeletingInTransaction(tx, uid, db);
      const userRef = accessRef(uid);
      const user = await tx.get(userRef);
      const previous = user.exists ? user.data() || {} : {};
      if (previous.paddleEnvironment === "live" && environment === "sandbox") {
        return {ignored: "live_subscription_exists"};
      }
      if (checkoutData && checkoutData.used !== true) {
        tx.update(checkoutRef, {used: true,
          usedAt: FieldValue.serverTimestamp(),
          paddleEventId: event.eventId, paddleTransactionId: transactionId,
          paddleSubscriptionId: subscriptionId});
      }
      if (!mapping.exists) {
        tx.create(mapRef, {uid, customerId, subscriptionId, environment,
          createdAt: FieldValue.serverTimestamp(),
          updatedAt: FieldValue.serverTimestamp()});
      }
      if (!purchase.exists && totals.isPositiveAmount) {
        tx.create(purchaseRef, {uid, provider: "paddle", environment,
          plan: "yearly",
          amount: totals.totalMinor, currency: "EUR", transactionId,
          subscriptionId,
          purchasedAt: FieldValue.serverTimestamp()});
        if (environment === "live") {
          recordServerEvent(tx, {
            eventName: "premium_purchase_completed", platform: "web", uid,
          });
        }
      }
      return {processed: true};
    });
  }

  /**
   * processLifecycle: Paddle webhook helper.
   * @param {*} event Input.
   * @param {*} environment Input.
   * @param {*} owner Input.
   * @return {Promise<*>} Result.
   */
  async function processLifecycle(event, environment, owner) {
    const data = event.data || {};
    const subscriptionId = requiredString(data.id, "subscriptionId");
    const occurredAt = validTime(event.occurredAt, "occurredAt");
    const mapping = await mappingRef(subscriptionId).get();
    if (!mapping.exists || !mapping.data().uid) {
      throw new Error(
          "Paddle subscription mapping not yet available; retry required",
      );
    }
    const {uid, customerId, environment: mappedEnvironment} = mapping.data();
    if (mappedEnvironment && mappedEnvironment !== environment) {
      throw new Error("Paddle subscription environment mismatch");
    }
    if (data.customerId && data.customerId !== customerId) {
      throw new Error("Paddle subscription customer mismatch");
    }
    const currentStatus = requiredString(data.status, "subscription status");
    const period = data.currentBillingPeriod || {};
    const periodEnd = typeof period.endsAt === "string" ? period.endsAt : null;
    if (periodEnd) validTime(periodEnd, "billing period end");
    if (currentStatus === "active" && !periodEnd) {
      throw new Error(
          "Active Paddle subscription has no verified billing period end",
      );
    }
    if (environment === "sandbox") return {ignored: "sandbox_entitlement"};
    return db.runTransaction(async (tx) => {
      const ev = await tx.get(eventRef(environment, event.eventId));
      if (!ev.exists || ev.data().leaseOwner !== owner ||
          ev.data().processingStatus !== "PROCESSING") {
        throw new Error("Paddle lease lost");
      }
      const currentMapping = await tx.get(mappingRef(subscriptionId));
      if (!currentMapping.exists || currentMapping.data().uid !== uid ||
          currentMapping.data().customerId !== customerId ||
          currentMapping.data().environment !== mappedEnvironment) {
        throw new Error("Paddle subscription mapping changed");
      }
      await assertAccountNotDeletingInTransaction(tx, uid, db);
      const ref = accessRef(uid);
      const snap = await tx.get(ref);
      const previous = snap.exists ? snap.data() || {} : {};
      if (previous.paddleEnvironment === "live" && environment === "sandbox") {
        return {ignored: "live_subscription_exists"};
      }
      const previousAt = Date.parse(previous.paddleLastEventOccurredAt || "");
      const differentSubscription = previous.paddleSubscriptionId &&
          previous.paddleSubscriptionId !== subscriptionId &&
          previous.paddleEnvironment === environment;
      if (differentSubscription &&
          (currentStatus !== "active" ||
           Date.parse(periodEnd || "") <= Date.now() ||
           (previous.paddleSubscriptionStatus === "active" &&
            Date.parse(previous.paddleCurrentPeriodEnd || "") > Date.now()) ||
           !Number.isFinite(previousAt) || occurredAt <= previousAt)) {
        return {ignored: "other_subscription"};
      }
      if (Number.isFinite(previousAt) && previousAt > occurredAt &&
          previous.paddleEnvironment === environment) {
        return {ignored: "older_event"};
      }
      if (Number.isFinite(previousAt) && previousAt === occurredAt &&
          previous.paddleSubscriptionStatus === "canceled" &&
          currentStatus === "active") {
        return {ignored: "equal_time_update"};
      }
      const active = currentStatus === "active" &&
        Date.parse(periodEnd || "") > Date.now();
      tx.set(ref, {
        paddleEnvironment: environment, paddleSubscriptionId: subscriptionId,
        paddleCustomerId: customerId, paddleSubscriptionStatus: currentStatus,
        paddleCurrentPeriodStart: period.startsAt || null,
        paddleCurrentPeriodEnd: periodEnd,
        paddleNextBilledAt: data.nextBilledAt || null,
        paddleScheduledChange: data.scheduledChange || null,
        paddleScheduledAction: data.scheduledChange &&
            data.scheduledChange.action || null,
        paddleLastWebhookEvent: event.eventType,
        paddleLastWebhookEventId: event.eventId,
        paddleLastEventOccurredAt: event.occurredAt,
        paddleUpdatedAt: FieldValue.serverTimestamp(),
        ...premiumFields(previous, active),
      }, {merge: true});
      return {processed: true};
    });
  }

  /**
   * handle: Paddle webhook helper.
   * @param {*} event Input.
   * @param {*} environment Input.
   * @return {Promise<*>} Result.
   */
  async function handle(event, environment) {
    if (environment !== "live" &&
        environment !== "sandbox") throw new Error("Invalid environment");
    const lease = await reserve(event, environment);
    if (lease.status !== "owned") return lease;
    try {
      let result;
      if (event.eventType === "transaction.completed") {
        result = await processTransaction(event, environment, lease.owner);
      } else if (event.eventType === "adjustment.created" ||
          event.eventType === "adjustment.updated") {
        result = await processRefund(event, environment, lease.owner);
      } else if (SUPPORTED_LIFECYCLE.has(event.eventType)) {
        result = await processLifecycle(event, environment, lease.owner);
      } else {
        result = {ignored: "unsupported_event"};
      }
      await finish(event, environment, lease.owner, "COMPLETED");
      return result;
    } catch (error) {
      try {
        await finish(event, environment, lease.owner, "RETRYABLE");
      } catch {
        logger.error("Paddle webhook lease release failed");
      }
      throw error;
    }
  }
  return {handle};
}

module.exports = {createPaddleWebhookProcessor};
