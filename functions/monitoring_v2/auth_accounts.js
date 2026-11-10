"use strict";

/**
 * Complete Firebase Authentication account totals,
 * independent of V2 tracking.
 */

const {HttpsError} = require("firebase-functions/v2/https");
const PAGE_SIZE = 1000;

/**
 * @param {Object} user Firebase Auth user record.
 * @return {boolean} Whether this is a non-anonymous account.
 */
function isRegisteredAccount(user) {
  return typeof user.email === "string" && user.email.length > 0 ||
    typeof user.phoneNumber === "string" && user.phoneNumber.length > 0 ||
    Array.isArray(user.providerData) && user.providerData.length > 0;
}

/**
 * @param {Object} auth Firebase Admin Auth service.
 * @param {Object} config Monitoring configuration.
 * @param {Date} now Server clock.
 * @return {Promise<Object>} Complete account counts, excluding administrators.
 */
async function countAuthAccounts(auth, config, now) {
  if (!auth || typeof auth.listUsers !== "function") {
    throw new TypeError("Firebase Auth listUsers is required.");
  }
  const today = now.toISOString().slice(0, 10);
  const weekStart = new Date(now.getTime() - 7 * 86400000);
  const monthStart = new Date(now.getTime() - 30 * 86400000);
  const result = {
    source: "firebase_auth",
    timezone: "UTC",
    total: 0,
    newToday: 0,
    newLast7Days: 0,
    newLast30Days: 0,
    anonymousAuthAccounts: 0,
  };
  const seenTokens = new Set();
  const seenUids = new Set();
  let token;

  do {
    const page = await auth.listUsers(PAGE_SIZE, token);
    if (!page || !Array.isArray(page.users)) {
      throw new HttpsError("internal", "Invalid Firebase Auth response.");
    }
    for (const user of page.users) {
      if (!user || typeof user.uid !== "string" ||
          seenUids.has(user.uid)) continue;
      seenUids.add(user.uid);
      if (config.isAdmin(user.uid)) continue;
      if (!isRegisteredAccount(user)) {
        result.anonymousAuthAccounts++;
        continue;
      }
      result.total++;
      const rawTime = user.metadata && user.metadata.creationTime;
      const created = typeof rawTime === "string" ? new Date(rawTime) : null;
      if (!created || !Number.isFinite(created.getTime()) || created > now) {
        continue;
      }
      if (created.toISOString().slice(0, 10) === today) result.newToday++;
      if (created >= weekStart) result.newLast7Days++;
      if (created >= monthStart) result.newLast30Days++;
    }
    token = page.pageToken;
    if (token) {
      if (typeof token !== "string" || seenTokens.has(token)) {
        throw new HttpsError("internal", "Invalid Firebase Auth pagination.");
      }
      seenTokens.add(token);
    }
  } while (token);

  return result;
}

module.exports = Object.freeze({countAuthAccounts});
