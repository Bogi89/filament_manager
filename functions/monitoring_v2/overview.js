"use strict";

/** Admin-only aggregate overview; does not read monitoring user profiles. */
const {HttpsError} = require("firebase-functions/v2/https");
const defaultConfig = require("./config");
const {ALLOWED_EVENTS, PLATFORM_NAMES, SCREEN_NAMES} = require("./events");
const {countAuthAccounts} = require("./auth_accounts");
const EVENT_SET = new Set(ALLOWED_EVENTS);
const SCREEN_SET = new Set(SCREEN_NAMES);
const MAX_DAILY = 1500;
/**
 * Returns a nonnegative safe integer count.
 * @param {*} value Candidate count.
 * @return {number} Safe count.
 */
function safeCount(value) {
  return Number.isSafeInteger(value) && value >= 0 ? value : 0;
}
/**
 * Adds counts for allowed monitoring event names.
 * @param {Object} target Destination counts.
 * @param {Object} source Incoming counts.
 * @param {Set<string>} allowed Allowed event names.
 * @return {void}
 */
function addAllowedCounts(target, source, allowed) {
  if (!source || typeof source !== "object" || Array.isArray(source)) return;
  for (const [key, value] of Object.entries(source)) {
    if (allowed.has(key)) target[key] = (target[key] || 0) + safeCount(value);
  }
}
/**
 * Reads a bounded Firestore query.
 * @param {Object} ref Firestore query.
 * @param {number} max Maximum documents.
 * @return {Promise<Array>} Documents.
 */
async function readLimited(ref, max) {
  const snapshot = await ref.limit(max + 1).get();
  if (snapshot.size > max) {
    throw new HttpsError("resource-exhausted", "Monitoring limit exceeded.");
  }
  return snapshot.docs;
}
/**
 * Collects aggregate operational metrics from Firestore.
 * @param {Object} db Firestore instance.
 * @param {Object} config Monitoring configuration.
 * @return {Promise<Object>} Aggregate metrics.
 */
async function readOperationalMetrics(db, config) {
  const max = 5000;
  const purchases = await readLimited(db.collection("purchaseAnalytics"), max);
  const appData = await readLimited(db.collectionGroup("appData"), max);

  const result = {
    source: "existing_firestore_collections",
    registered: {
      withFilaments: 0,
      withoutFilaments: 0,
      totalWithAppData: 0,
    },
    premium: {
      activeTotal: 0,
      activePaid: 0,
      activeManualOrUnverified: 0,
      paddleLiveActive: 0,
      googlePlayActive: 0,
      googlePlayMonthlyActive: 0,
      googlePlayYearlyActive: 0,
    },
    purchases: {
      source: "purchaseAnalytics_first_recorded_transactions_not_renewals",
      paddleLive: {count: 0, amountCents: 0},
      googlePlay: {
        count: 0,
        amountCents: 0,
        monthly: 0,
        yearly: 0,
      },
    },
  };

  const entitledGooglePlay = new Set([
    "SUBSCRIPTION_STATE_ACTIVE",
    "SUBSCRIPTION_STATE_IN_GRACE_PERIOD",
    "SUBSCRIPTION_STATE_CANCELED",
  ]);

  const seenRegistered = new Set();

  for (const doc of appData) {
    if (doc.id !== "main") continue;

    const parent = doc.ref && doc.ref.parent && doc.ref.parent.parent;
    const uid = parent && parent.id;

    if (!uid || seenRegistered.has(uid) || config.isAdmin(uid)) {
      continue;
    }

    seenRegistered.add(uid);
    const data = doc.data();

    result.registered.totalWithAppData++;

    if (Array.isArray(data.filaments)) {
      if (data.filaments.length > 0) {
        result.registered.withFilaments++;
      } else {
        result.registered.withoutFilaments++;
      }
    }

    if (data.premiumActive !== true) continue;

    result.premium.activeTotal++;

    const paddle = data.premiumProvider === "paddle" &&
      data.paddleEnvironment === "live" &&
      data.paddleSubscriptionStatus === "active";

    const google = data.premiumProvider === "google_play" &&
      entitledGooglePlay.has(data.googlePlaySubscriptionState);

    if (paddle || google) {
      result.premium.activePaid++;
    } else {
      result.premium.activeManualOrUnverified++;
    }

    if (paddle) result.premium.paddleLiveActive++;

    if (google) {
      result.premium.googlePlayActive++;

      if (data.premiumPlan === "monthly") {
        result.premium.googlePlayMonthlyActive++;
      } else if (data.premiumPlan === "yearly") {
        result.premium.googlePlayYearlyActive++;
      }
    }
  }

  for (const doc of purchases) {
    const data = doc.data();
    if (!data || typeof data !== "object") continue;
    // Anonymized purchase records (UID removed on account deletion) remain
    // eligible for aggregate revenue. Known administrator purchases do not.
    if (typeof data.uid === "string" && config.isAdmin(data.uid)) {
      continue;
    }

    if (data.currency !== "EUR" ||
        typeof data.amount !== "number" ||
        !Number.isSafeInteger(data.amount) ||
        data.amount < 0) {
      continue;
    }

    if (data.provider === "paddle" && data.environment === "live") {
      result.purchases.paddleLive.count++;
      result.purchases.paddleLive.amountCents += data.amount;
    } else if (data.provider === "google_play") {
      result.purchases.googlePlay.count++;
      result.purchases.googlePlay.amountCents += data.amount;

      if (data.plan === "monthly") {
        result.purchases.googlePlay.monthly++;
      } else if (data.plan === "yearly") {
        result.purchases.googlePlay.yearly++;
      }
    }
  }

  return result;
}
/**
 * Creates the administrator monitoring overview handler.
 * @param {Object} db Firestore instance.
 * @param {Object} options Handler options.
 * @return {Function} Callable overview handler.
 */
function createOverviewHandler(db, options = {}) {
  if (!db || typeof db.collection !== "function") {
    throw new TypeError("Invalid Firestore instance.");
  }
  const config = options.config || defaultConfig;
  const nowProvider = options.nowProvider || (() => new Date());
  const auth = options.auth || null;
  return async function getOverview(request) {
    if (!request || !request.auth) {
      throw new HttpsError("unauthenticated", "Authentication required.");
    }
    if (!config.isAdmin(request.auth.uid)) {
      throw new HttpsError("permission-denied", "Monitoring access denied.");
    }
    if (!config.isMonitoringEnabled()) {
      return {enabled: false, version: 2, reason: "monitoring_disabled"};
    }
    const now = nowProvider();
    if (!(now instanceof Date) || !Number.isFinite(now.getTime())) {
      throw new Error("Invalid monitoring clock.");
    }
    const today = now.toISOString().slice(0, 10);
    const generation = db.collection(config.COLLECTIONS.generations)
        .doc(config.MONITORING_GENERATION);
    const docs = await readLimited(generation.collection("daily"), MAX_DAILY);
    const events = Object.fromEntries(ALLOWED_EVENTS.map((e) => [e, 0]));
    const screenViews = {};
    const platforms = Object.fromEntries(PLATFORM_NAMES.map((name) => [
      name, {usage: {totalEvents: 0, events: {}, screenViews: {}}},
    ]));
    let totalEvents = 0;
    let appStartsToday = 0;
    let guestStartsToday = 0;
    let guestStartsTotal = 0;
    let unclassifiedEvents = 0;
    for (const doc of docs) {
      const data = doc.data() || {};
      totalEvents += safeCount(data.eventCount);
      addAllowedCounts(events, data.events, EVENT_SET);
      addAllowedCounts(screenViews, data.screenViews, SCREEN_SET);
      const starts = safeCount(data.events && data.events.guest_started);
      guestStartsTotal += starts;
      if (doc.id === today) {
        guestStartsToday += starts;
        appStartsToday += safeCount(data.events && data.events.app_started);
      }
      let classified = 0;
      for (const platform of PLATFORM_NAMES) {
        const source = data.platforms && data.platforms[platform];
        if (!source) continue;
        const target = platforms[platform].usage;
        const count = safeCount(source.totalEvents);
        classified += count;
        target.totalEvents += count;
        addAllowedCounts(target.events, source.events, EVENT_SET);
        addAllowedCounts(target.screenViews, source.screenViews, SCREEN_SET);
      }
      unclassifiedEvents += Math.max(
          0, safeCount(data.eventCount) - classified);
    }
    const accounts = auth ? await countAuthAccounts(auth, config, now) : null;
    const operational = typeof db.collectionGroup === "function" ?
      await readOperationalMetrics(db, config) : null;
    return {
      enabled: true,
      version: 2,
      generation: config.MONITORING_GENERATION,
      timezone: "UTC",
      calculatedAt: now.toISOString(),
      scope: "aggregate_events_only",
      accounts,
      guests: {startsToday: guestStartsToday, startsTotal: guestStartsTotal},
      usage: {totalEvents, appStartsToday, events, screenViews},
      platforms,
      unclassifiedEvents,
      operational,
    };
  };
}

module.exports = Object.freeze({createOverviewHandler});
