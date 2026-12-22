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
 * Builds a sanitized daily aggregate without returning source documents.
 * @param {string} date UTC date.
 * @param {Object} data Stored aggregate.
 * @return {Object} Daily summary.
 */
function summarizeDay(date, data) {
  const summary = {date, totalEvents: safeCount(data.eventCount),
    events: {}, screenViews: {}, platforms: {}, unclassifiedEvents: 0};
  addAllowedCounts(summary.events, data.events, EVENT_SET);
  addAllowedCounts(summary.screenViews, data.screenViews, SCREEN_SET);
  let classified = 0;
  for (const name of PLATFORM_NAMES) {
    const source = data.platforms && data.platforms[name];
    if (!source) continue;
    const target = {totalEvents: safeCount(source.totalEvents),
      events: {}, screenViews: {}};
    addAllowedCounts(target.events, source.events, EVENT_SET);
    addAllowedCounts(target.screenViews, source.screenViews, SCREEN_SET);
    summary.platforms[name] = target;
    classified += target.totalEvents;
  }
  summary.unclassifiedEvents = Math.max(0, summary.totalEvents - classified);
  return summary;
}
/**
 * Summarizes observed days in an inclusive UTC date range.
 * @param {Array} days Sanitized daily summaries.
 * @param {string} from First date.
 * @param {string} to Last date.
 * @return {Object} Range summary.
 */
function summarizePeriod(days, from, to) {
  const result = {from, to, observedDays: 0, totalEvents: 0,
    events: {}, screenViews: {}, platforms: {}, unclassifiedEvents: 0};
  for (const day of days) {
    if (day.date < from || day.date > to) continue;
    result.observedDays++;
    result.totalEvents += day.totalEvents;
    result.unclassifiedEvents += day.unclassifiedEvents;
    addAllowedCounts(result.events, day.events, EVENT_SET);
    addAllowedCounts(result.screenViews, day.screenViews, SCREEN_SET);
    for (const [name, source] of Object.entries(day.platforms)) {
      const target = result.platforms[name] ||
        (result.platforms[name] = {totalEvents: 0, events: {}, screenViews: {}});
      target.totalEvents += source.totalEvents;
      addAllowedCounts(target.events, source.events, EVENT_SET);
      addAllowedCounts(target.screenViews, source.screenViews, SCREEN_SET);
    }
  }
  return result;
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
/** Builds EUR purchase-record statistics, not settlement revenue. */
function summarizePurchaseRecords(records) {
  const bucket = (refundsKnown) => ({count: 0, grossAmountCents: 0,
    recordedRefundAmountCents: refundsKnown ? 0 : null,
    refundedPurchaseCount: refundsKnown ? 0 : null,
    recordedRefundAdjustmentCount: refundsKnown ? 0 : null,
    refundAdjustmentCountUnknownPurchases: refundsKnown ? 0 : null,
    amountAfterRecordedRefundsCents: refundsKnown ? 0 : null,
    monthly: 0, yearly: 0, unclassifiedPlan: 0});
  const result = {paddleLive: bucket(true), googlePlayNonTest: bucket(false),
    googlePlayUnclassified: bucket(false), combinedGrossAmountCents: 0};
  for (const record of records) {
    const target = result[record.category];
    target.count++;
    target.grossAmountCents += record.amount;
    if (record.category !== "googlePlayUnclassified") {
      result.combinedGrossAmountCents += record.amount;
    }
    if (record.plan === "monthly") target.monthly++;
    else if (record.plan === "yearly") target.yearly++;
    else target.unclassifiedPlan++;
    if (record.category === "paddleLive") {
      target.recordedRefundAmountCents += record.refunded;
      target.amountAfterRecordedRefundsCents += record.amount - record.refunded;
      if (record.refunded > 0) {
        target.refundedPurchaseCount++;
        if (record.adjustmentCount === null) {
          target.refundAdjustmentCountUnknownPurchases++;
        } else {
          target.recordedRefundAdjustmentCount += record.adjustmentCount;
        }
      }
    }
  }
  return result;
}
/** Returns the UTC recording date, without guessing missing timestamps. */
function purchaseDate(value, now) {
  let date;
  try {
    date = value && typeof value.toDate === "function" ? value.toDate() :
      value instanceof Date ? value : typeof value === "string" &&
      /^\d{4}-\d{2}-\d{2}T.*(?:Z|[+-]\d{2}:\d{2})$/.test(value) ?
        new Date(value) : null;
  } catch (_) {
    return null;
  }
  return date instanceof Date && Number.isFinite(date.getTime()) &&
    date <= now ? date.toISOString().slice(0, 10) : null;
}
/** Counts validated recorded refund adjustments without exposing IDs. */
function refundAdjustmentCount(data, refunded) {
  if (!Array.isArray(data.refundAdjustments)) return null;
  const seen = new Set();
  let total = 0;
  for (const entry of data.refundAdjustments) {
    if (!entry || typeof entry.id !== "string" || !entry.id ||
        seen.has(entry.id) || !Number.isSafeInteger(entry.amount) ||
        entry.amount <= 0 || entry.amount > refunded - total) return null;
    seen.add(entry.id);
    total += entry.amount;
  }
  return total === refunded ? seen.size : null;
}
/**
 * Collects aggregate operational metrics from Firestore.
 * @param {Object} db Firestore instance.
 * @param {Object} config Monitoring configuration.
 * @param {Date} now Evaluation time.
 * @return {Promise<Object>} Aggregate metrics.
 */
async function readOperationalMetrics(db, config, now) {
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
    inventory: {filaments: 0, spools: 0, printJobs: 0},
    premium: {
      activeTotal: 0,
      activePaid: 0,
      activeManualOrUnverified: 0,
      paddleLiveActive: 0,
      googlePlayActive: 0,
      googlePlayMonthlyActive: 0,
      googlePlayYearlyActive: 0,
      googlePlayTestActive: 0,
      googlePlayNonTestActive: 0,
      googlePlayUnclassifiedActive: 0,
      paddleYearlyActive: 0,
      manualActive: 0,
      legacyPayPalActive: 0,
      legacyUnverifiedActive: 0,
      recordedTrialActive: 0,
      recordedTrialExpired: 0,
      trialUnclassified: 0,
    },
    purchases: {
      source: "purchaseAnalytics_recorded_paddle_payments_and_google_play_purchases",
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

  // Classify only the selected token, using existing purchase records.
  const classifications = new Map();
  for (const doc of purchases) {
    const data = doc.data();
    if (!data || data.provider !== "google_play" ||
        typeof data.uid !== "string" || config.isAdmin(data.uid) ||
        typeof data.purchaseTokenHash !== "string" || !data.purchaseTokenHash) {
      continue;
    }
    const key = JSON.stringify([data.uid, data.purchaseTokenHash]);
    const value = typeof data.testPurchase === "boolean" ?
      data.testPurchase : null;
    classifications.set(key, classifications.has(key) &&
      classifications.get(key) !== value ? null : value);
  }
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

    // Count stored entries only; never return individual inventory data.
    const record = (value) => value !== null &&
      typeof value === "object" && !Array.isArray(value);
    const number = (value) => typeof value === "number" &&
      Number.isFinite(value);
    for (const filament of Array.isArray(data.filaments) ? data.filaments : []) {
      if (!record(filament) || typeof filament.brand !== "string" ||
          typeof filament.material !== "string" ||
          !["diameter", "totalWeight", "remainingWeight", "price",
            "nozzleTemp", "bedTemp"].every((key) => number(filament[key]))) {
        continue;
      }
      result.inventory.filaments++;
      const spools = Array.isArray(filament.spools) ?
        filament.spools.filter(record) : [];
      if (spools.length === 0) {
        // Match the legacy fallback in Filament.fromJson.
        if (filament.remainingWeight >= 0) result.inventory.spools++;
      } else {
        result.inventory.spools += spools.filter((spool) =>
          number(spool.weight) && spool.weight >= 0).length;
      }
    }
    for (const job of Array.isArray(data.jobs) ? data.jobs : []) {
      if (record(job) && number(job.color) && number(job.weightUsed) &&
          number(job.totalCost) && typeof job.date === "string" &&
          Number.isFinite(Date.parse(job.date))) {
        result.inventory.printJobs++;
      }
    }

    const future = (value) => typeof value === "string" &&
      Date.parse(value) > now.getTime();
    const paddle = data.paddleEnvironment === "live" &&
      data.paddleSubscriptionStatus === "active" &&
      future(data.paddleCurrentPeriodEnd);
    const google = entitledGooglePlay.has(data.googlePlaySubscriptionState) &&
      future(data.googlePlayExpiryTime);
    const legacy = data.premiumActive === true &&
      (data.premiumProvider === "paypal" ||
        (data.premiumProvider == null && data.paddleEnvironment == null &&
          data.paddleSubscriptionId == null &&
          data.googlePlaySubscriptionState == null &&
          data.googlePlayExpiryTime == null));

    if (!paddle && !google && !legacy && data.manualPremium !== true) {
      const start = typeof data.trialStart === "string" ?
        Date.parse(data.trialStart) : NaN;
      if (data.trialUsed !== true || !Number.isFinite(start) ||
          start > now.getTime()) {
        result.premium.trialUnclassified++;
      } else if (now.getTime() < start + 7 * 86400000) {
        result.premium.recordedTrialActive++;
      } else {
        result.premium.recordedTrialExpired++;
      }
      continue;
    }
    if (data.manualPremium === true) result.premium.manualActive++;
    if (legacy && data.premiumProvider === "paypal") {
      result.premium.legacyPayPalActive++;
    } else if (legacy) {
      result.premium.legacyUnverifiedActive++;
    }
    result.premium.activeTotal++;

    if (paddle || google) {
      result.premium.activePaid++;
    } else {
      result.premium.activeManualOrUnverified++;
    }

    if (paddle) {
      result.premium.paddleLiveActive++;
      result.premium.paddleYearlyActive++;
    }

    if (google) {
      result.premium.googlePlayActive++;
      const classification = classifications.get(JSON.stringify(
          [uid, data.googlePlayPurchaseTokenHash]));
      if (classification === true) result.premium.googlePlayTestActive++;
      else if (classification === false) result.premium.googlePlayNonTestActive++;
      else result.premium.googlePlayUnclassifiedActive++;

      if ((data.googlePlayBasePlanId ?? data.premiumPlan) === "monthly") {
        result.premium.googlePlayMonthlyActive++;
      } else if ((data.googlePlayBasePlanId ?? data.premiumPlan) === "yearly") {
        result.premium.googlePlayYearlyActive++;
      }
    }
  }

  const purchaseRecords = [];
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
      const refunded = data.refundedAmount === undefined ? 0 :
        data.refundedAmount;
      if (!Number.isSafeInteger(refunded) || refunded < 0 ||
          refunded > data.amount) {
        throw new HttpsError("data-loss", "Invalid Paddle refund totals.");
      }
      result.purchases.paddleLive.amountCents += data.amount - refunded;
      purchaseRecords.push({category: "paddleLive", amount: data.amount,
        plan: "yearly", refunded, adjustmentCount: refundAdjustmentCount(data, refunded),
        date: purchaseDate(data.purchasedAt, now)});
    } else if (data.provider === "google_play" && data.testPurchase !== true) {
      result.purchases.googlePlay.count++;
      result.purchases.googlePlay.amountCents += data.amount;
      purchaseRecords.push({category: data.testPurchase === false ?
        "googlePlayNonTest" : "googlePlayUnclassified", amount: data.amount,
      plan: data.plan, date: purchaseDate(data.purchasedAt, now)});

      if (data.plan === "monthly") {
        result.purchases.googlePlay.monthly++;
      } else if (data.plan === "yearly") {
        result.purchases.googlePlay.yearly++;
      }
    }
  }

  const today = now.toISOString().slice(0, 10);
  const ago = (days) => new Date(Date.parse(today) - days * 86400000)
      .toISOString().slice(0, 10);
  const range = (from) => summarizePurchaseRecords(purchaseRecords.filter(
      (record) => record.date && record.date >= from && record.date <= today));
  result.purchases.financial = {
    currency: "EUR", dateBasis: "server_purchase_recorded_at_utc",
    refundDateAvailable: false, googlePlayRefundDataAvailable: false,
    totals: summarizePurchaseRecords(purchaseRecords),
    undated: summarizePurchaseRecords(purchaseRecords.filter((record) => !record.date)),
    // Period refund totals refer to purchase cohorts, not refund event dates.
    purchaseCohorts: {today: range(today), yesterday: summarizePurchaseRecords(
      purchaseRecords.filter((record) => record.date === ago(1))),
    last7Days: range(ago(6)), last30Days: range(ago(29)),
    currentMonth: range(today.slice(0, 7) + "-01")},
  };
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
    const dailySeries = [];
    let totalEvents = 0;
    let appStartsToday = 0;
    let appResumesToday = 0;
    let guestStartsToday = 0;
    let guestStartsTotal = 0;
    let unclassifiedEvents = 0;
    for (const doc of docs) {
      const date = doc.id;
      if (typeof date !== "string" || !/^\d{4}-\d{2}-\d{2}$/.test(date) ||
          !Number.isFinite(Date.parse(date)) ||
          new Date(date).toISOString().slice(0, 10) !== date || date > today) {
        continue;
      }
      const data = doc.data() || {};
      dailySeries.push(summarizeDay(date, data));
      totalEvents += safeCount(data.eventCount);
      addAllowedCounts(events, data.events, EVENT_SET);
      addAllowedCounts(screenViews, data.screenViews, SCREEN_SET);
      const starts = safeCount(data.events && data.events.guest_started);
      guestStartsTotal += starts;
      if (doc.id === today) {
        guestStartsToday += starts;
        appStartsToday += safeCount(data.events && data.events.app_started);
        appResumesToday += safeCount(data.events && data.events.app_resumed);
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
      unclassifiedEvents += Math.max(0, safeCount(data.eventCount) - classified);
    }
    dailySeries.sort((a, b) => a.date.localeCompare(b.date));
    const dateAgo = (days) => new Date(Date.parse(today) - days * 86400000)
        .toISOString().slice(0, 10);
    const periods = {
      today: summarizePeriod(dailySeries, today, today),
      yesterday: summarizePeriod(dailySeries, dateAgo(1), dateAgo(1)),
      last7Days: summarizePeriod(dailySeries, dateAgo(6), today),
      last30Days: summarizePeriod(dailySeries, dateAgo(29), today),
    };
    const accounts = auth ? await countAuthAccounts(auth, config, now) : null;
    const operational = typeof db.collectionGroup === "function" ?
      await readOperationalMetrics(db, config, now) : null;
    return {
      enabled: true,
      version: 2,
      generation: config.MONITORING_GENERATION,
      timezone: "UTC",
      calculatedAt: now.toISOString(),
      scope: "aggregate_events_only",
      accounts,
      guests: {startsToday: guestStartsToday, startsTotal: guestStartsTotal},
      usage: {totalEvents, appStartsToday, appResumesToday, events, screenViews},
      platforms,
      dailySeries,
      periods,
      unclassifiedEvents,
      operational,
    };
  };
}

module.exports = Object.freeze({createOverviewHandler});
