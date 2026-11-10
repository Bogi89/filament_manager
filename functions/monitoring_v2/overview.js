
"use strict";

/**
 * FilaLog Monitoring 2.0 – geschützte, plattformbezogene Auswertung.
 *
 * Administratoren werden aus den V2-Nutzer- und Ereigniszahlen
 * ausgeschlossen. Operative Bestands- und Zahlungsdaten bleiben
 * von den V2-Aktivitätskohorten getrennt.
 */

const crypto = require("node:crypto");
const {HttpsError} = require("firebase-functions/v2/https");
const defaultConfig = require("./config");
const {ALLOWED_EVENTS, PLATFORM_NAMES} = require("./events");
const {countAuthAccounts} = require("./auth_accounts");

const DAY_MS = 24 * 60 * 60 * 1000;
const MAX_USERS = 5000;
const MAX_DAYS_PER_USER = 1000;
const MAX_EVENTS = 20000;
const DAY_PATTERN = /^\d{4}-\d{2}-\d{2}$/;
const EVENT_SET = new Set(ALLOWED_EVENTS);
const PLATFORM_SET = new Set(PLATFORM_NAMES);

/**
 * @param {Date} date Date to convert.
 * @return {string} UTC day.
 */
function utcDay(date) {
  return date.toISOString().slice(0, 10);
}

/**
 * @param {string} day UTC calendar day.
 * @return {number} Day number.
 */
function dayNumber(day) {
  if (typeof day !== "string" || !DAY_PATTERN.test(day)) {
    throw new Error("Invalid monitoring day.");
  }
  const value = Date.parse(`${day}T00:00:00.000Z`);
  if (!Number.isFinite(value) || utcDay(new Date(value)) !== day) {
    throw new Error("Invalid monitoring day.");
  }
  return Math.floor(value / DAY_MS);
}

/**
 * @param {string} first First day.
 * @param {string} second Second day.
 * @return {number} Difference in days.
 */
function dayDifference(first, second) {
  return dayNumber(second) - dayNumber(first);
}

/**
 * @param {Object} request Callable request.
 * @param {Object} config Monitoring configuration.
 * @return {void}
 */
function requireAdmin(request, config) {
  if (!request || !request.auth) {
    throw new HttpsError("unauthenticated", "Authentication required.");
  }
  if (!config.isAdmin(request.auth.uid)) {
    throw new HttpsError("permission-denied", "Monitoring access denied.");
  }
}

/**
 * @param {Object} reference Collection reference.
 * @param {number} maximum Maximum document count.
 * @return {Promise<Array>} Documents.
 */
async function readLimited(reference, maximum) {
  const snapshot = await reference.limit(maximum + 1).get();
  if (snapshot.size > maximum) {
    throw new HttpsError(
        "resource-exhausted",
        "Monitoring query limit exceeded.",
    );
  }
  return snapshot.docs;
}

/**
 * @param {Array} users User activity records.
 * @param {string} today Current UTC day.
 * @param {number} offset Cohort day offset.
 * @return {Object} Retention metrics.
 */
function calculateRetention(users, today, offset) {
  let eligible = 0;
  let returned = 0;
  for (const user of users) {
    if (dayDifference(user.firstDay, today) < offset) continue;
    eligible++;
    if (user.activeDays.has(dayNumber(user.firstDay) + offset)) {
      returned++;
    }
  }
  return {
    day: offset,
    eligibleUsers: eligible,
    returnedUsers: returned,
    ratePercent: eligible === 0 ? null :
      Number((returned / eligible * 100).toFixed(2)),
  };
}

/**
 * @return {Object} Event counters.
 */
function emptyEventCounts() {
  return Object.fromEntries(ALLOWED_EVENTS.map((name) => [name, 0]));
}

/**
 * @return {Object} Platform accumulator.
 */
function createPlatformAccumulator() {
  return {
    userDays: new Map(),
    events: emptyEventCounts(),
    screenViews: {},
    totalEvents: 0,
  };
}

/**
 * @param {Object} accumulator Platform accumulator.
 * @param {string} userId Hashed user identifier.
 * @param {string} day UTC calendar day.
 * @return {void}
 */
function addUserDay(accumulator, userId, day) {
  let days = accumulator.userDays.get(userId);
  if (!days) {
    days = new Set();
    accumulator.userDays.set(userId, days);
  }
  days.add(dayNumber(day));
}

/**
 * @param {Object} accumulator Platform accumulator.
 * @param {number} todayNumber Current UTC day number.
 * @return {Object} User metrics.
 */
function calculatePlatformUsers(accumulator, todayNumber) {
  let dau = 0;
  let wau = 0;
  let mau = 0;
  let returning = 0;
  let newToday = 0;

  for (const days of accumulator.userDays.values()) {
    if (days.size === 0) continue;
    const firstDay = Math.min(...days);
    if (firstDay === todayNumber) newToday++;
    if (days.has(todayNumber)) dau++;
    if ([...days].some((d) => d >= todayNumber - 6 && d <= todayNumber)) {
      wau++;
    }
    if ([...days].some((d) => d >= todayNumber - 29 && d <= todayNumber)) {
      mau++;
    }
    if ([...days].some((d) => d > firstDay)) returning++;
  }

  return {
    totalTracked: accumulator.userDays.size,
    newToday,
    activeToday: dau,
    active7Days: wau,
    active30Days: mau,
    returning,
  };
}

/**
 * @param {Object} accumulator Platform accumulator.
 * @param {string} today Current UTC day.
 * @param {number} offset Cohort day offset.
 * @return {Object} Retention metrics.
 */
function platformRetention(accumulator, today, offset) {
  const users = [];
  for (const days of accumulator.userDays.values()) {
    if (days.size === 0) continue;
    users.push({
      firstDay: utcDay(new Date(Math.min(...days) * DAY_MS)),
      activeDays: days,
    });
  }
  return calculateRetention(users, today, offset);
}

/**
 * @param {Object} config Monitoring configuration.
 * @return {Set<string>} Hashed administrator actor identifiers.
 */
function excludedAdminUserIds(config) {
  const result = new Set();
  for (const uid of config.ADMIN_UIDS || []) {
    if (typeof uid !== "string" || uid.length === 0) continue;
    result.add(crypto.createHash("sha256")
        .update(`registered:${uid}`, "utf8").digest("hex"));
  }
  return result;
}

/**
 * Reads operational inventory and payment metrics separately.
 * Purchase records are not excluded without a verified UID mapping.
 *
 * @param {Object} db Firestore database.
 * @param {Object} config Monitoring configuration.
 * @return {Promise<Object>} Operational metrics.
 */
async function readOperationalMetrics(db, config) {
  const max = 5000;
  const guests = await readLimited(db.collection("guestAnalytics"), max);
  const purchases = await readLimited(db.collection("purchaseAnalytics"), max);
  const appData = await readLimited(db.collectionGroup("appData"), max);

  const result = {
    source: "existing_firestore_collections",
    guests: {
      total: 0,
      withFilaments: 0,
      withoutFilaments: 0,
      transferred: 0,
      unknownFilamentStatus: 0,
    },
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

  for (const doc of guests) {
    const data = doc.data();
    result.guests.total++;

    if (data.accountTransferCompleted === true) {
      result.guests.transferred++;
      continue;
    }

    if (data.hasFilaments === true) {
      result.guests.withFilaments++;
    } else if (data.hasFilaments === false) {
      result.guests.withoutFilaments++;
    } else {
      result.guests.unknownFilamentStatus++;
    }
  }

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
 * Creates the protected monitoring overview handler.
 *
 * @param {Object} db Firestore database.
 * @param {Object} options Injected dependencies.
 * @return {Function} Callable handler.
 */
function createOverviewHandler(db, options = {}) {
  if (!db || typeof db.collection !== "function") {
    throw new TypeError("Invalid Firestore instance.");
  }

  const config = options.config || defaultConfig;
  const nowProvider = options.nowProvider || (() => new Date());
  const auth = options.auth || null;

  if (typeof config.isAdmin !== "function" ||
      typeof config.isMonitoringEnabled !== "function" ||
      typeof nowProvider !== "function") {
    throw new TypeError("Invalid overview dependencies.");
  }

  return async function getOverview(request) {
    requireAdmin(request, config);

    if (!config.isMonitoringEnabled()) {
      return {
        enabled: false,
        version: 2,
        reason: "monitoring_disabled",
      };
    }

    const now = nowProvider();

    if (!(now instanceof Date) || !Number.isFinite(now.getTime())) {
      throw new Error("Invalid monitoring clock.");
    }

    const today = utcDay(now);
    const todayNumber = dayNumber(today);
    const excludedUserIds = excludedAdminUserIds(config);
    const accounts = auth ? await countAuthAccounts(auth, config, now) : null;

    const operational = typeof db.collectionGroup === "function" ?
      await readOperationalMetrics(db, config) : null;

    const generationReference = db
        .collection(config.COLLECTIONS.generations)
        .doc(config.MONITORING_GENERATION);

    const userDocuments = await readLimited(
        generationReference.collection("users"), MAX_USERS);

    const users = [];

    for (const document of userDocuments) {
      if (excludedUserIds.has(document.id)) continue;

      const data = document.data();
      const firstDay = data.firstActiveDay;

      if (typeof firstDay !== "string") {
        throw new Error("Missing first activity day.");
      }

      dayNumber(firstDay);

      const dayDocuments = await readLimited(
          document.ref.collection("days"), MAX_DAYS_PER_USER);

      const activeDays = new Set();

      for (const dayDocument of dayDocuments) {
        activeDays.add(dayNumber(dayDocument.id));
      }

      users.push({
        firstDay,
        activeDays,
        userType: data.userType === "guest" ? "guest" : "registered",
      });
    }

    const guestUsers = users.filter((user) =>
      user.userType === "guest");

    const registeredUsers = users.filter((user) =>
      user.userType === "registered");

    let dau = 0;
    let wau = 0;
    let mau = 0;
    let returningUsers = 0;
    let newUsersToday = 0;

    for (const user of registeredUsers) {
      if (user.firstDay === today) newUsersToday++;

      if (user.activeDays.has(todayNumber)) dau++;

      if ([...user.activeDays].some((day) =>
        day >= todayNumber - 6 && day <= todayNumber)) {
        wau++;
      }

      if ([...user.activeDays].some((day) =>
        day >= todayNumber - 29 && day <= todayNumber)) {
        mau++;
      }

      if ([...user.activeDays].some((day) =>
        day > dayNumber(user.firstDay))) {
        returningUsers++;
      }
    }

    const conversionDocuments = await readLimited(
        generationReference.collection("conversions"), MAX_USERS);

    const validConversions = conversionDocuments.filter((document) =>
      !excludedUserIds.has(document.data().registeredUserId));

    const eventDocuments = await readLimited(
        generationReference.collection("events"), MAX_EVENTS);

    const eventCounts = emptyEventCounts();
    const screenViews = {};

    const platformAccumulators = Object.fromEntries(
        PLATFORM_NAMES.map((platform) => [
          platform,
          createPlatformAccumulator(),
        ]));

    let unclassifiedEvents = 0;
    let totalEvents = 0;

    for (const document of eventDocuments) {
      const data = document.data();

      // Historical administrator events are ignored.
      if (excludedUserIds.has(data.userId)) continue;

      totalEvents++;

      if (typeof data.eventName !== "string" ||
          !EVENT_SET.has(data.eventName)) {
        continue;
      }

      eventCounts[data.eventName]++;

      if (data.eventName === "screen_viewed" &&
          typeof data.screenName === "string") {
        screenViews[data.screenName] =
            (screenViews[data.screenName] || 0) + 1;
      }

      if (!PLATFORM_SET.has(data.platform)) {
        unclassifiedEvents++;
        continue;
      }

      const accumulator = platformAccumulators[data.platform];
      accumulator.totalEvents++;
      accumulator.events[data.eventName]++;

      if (data.eventName === "screen_viewed" &&
          typeof data.screenName === "string") {
        accumulator.screenViews[data.screenName] =
            (accumulator.screenViews[data.screenName] || 0) + 1;
      }

      if (typeof data.userId === "string" &&
          data.userId.length > 0 &&
          typeof data.day === "string") {
        try {
          addUserDay(accumulator, data.userId, data.day);
        } catch (_) {
          // Malformed events must not break the overview.
        }
      }
    }

    const platforms = {};

    for (const platform of PLATFORM_NAMES) {
      const accumulator = platformAccumulators[platform];

      platforms[platform] = {
        users: calculatePlatformUsers(accumulator, todayNumber),
        retention: {
          day1: platformRetention(accumulator, today, 1),
          day7: platformRetention(accumulator, today, 7),
          day30: platformRetention(accumulator, today, 30),
        },
        usage: {
          totalEvents: accumulator.totalEvents,
          events: accumulator.events,
          screenViews: accumulator.screenViews,
        },
      };
    }

    return {
      enabled: true,
      version: 2,
      generation: config.MONITORING_GENERATION,
      timezone: "UTC",
      calculatedAt: now.toISOString(),
      scope: "registered_and_guest_events",
      accounts,
      guests: {
        totalTracked: guestUsers.length,
        newToday: guestUsers.filter((user) =>
          user.firstDay === today).length,
        activeToday: guestUsers.filter((user) =>
          user.activeDays.has(todayNumber)).length,
        active7Days: guestUsers.filter((user) =>
          [...user.activeDays].some((day) =>
            day >= todayNumber - 6 &&
            day <= todayNumber)).length,
        active30Days: guestUsers.filter((user) =>
          [...user.activeDays].some((day) =>
            day >= todayNumber - 29 &&
            day <= todayNumber)).length,
        returning: guestUsers.filter((user) =>
          [...user.activeDays].some((day) =>
            day > dayNumber(user.firstDay))).length,
        convertedToRegistered: validConversions.length,
      },
      users: {
        totalTracked: registeredUsers.length,
        newToday: newUsersToday,
        activeToday: dau,
        active7Days: wau,
        active30Days: mau,
        returning: returningUsers,
      },
      retention: {
        day1: calculateRetention(registeredUsers, today, 1),
        day7: calculateRetention(registeredUsers, today, 7),
        day30: calculateRetention(registeredUsers, today, 30),
      },
      usage: {
        totalEvents,
        events: eventCounts,
        screenViews,
      },
      platforms,
      platformMetricsSource: "events",
      unclassifiedEvents,
      operational,
    };
  };
}

module.exports = Object.freeze({createOverviewHandler});
