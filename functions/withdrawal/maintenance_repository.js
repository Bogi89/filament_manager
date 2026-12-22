"use strict";

const {COLLECTIONS} = require("./firestore_repository");
const {STATUS, assertId, fieldFor} = require("./delivery_state");
const {WINDOW_MS} = require("./rate_limits");
const {GLOBAL_RATE_ID, DAY_MS, validGlobalEvents} = require("./public_rate_limits");

// A short margin protects against clock skew between accepting and cleaning.
// This is an application-side cleanup rule, not Firestore TTL configuration.
const CLEANUP_GRACE_MS = 5 * 60 * 1000;
const MAX_RECOVERY_REQUESTS = 4;
const MAX_CLEANUP_RECORDS = 100;
const MAX_REVIEW_RECORDS = 50;
const RATE_ID = /^(source|recipient)_[0-9a-f]{64}$/;

function assertTime(now) {
  if (!Number.isSafeInteger(now) || now < CLEANUP_GRACE_MS ||
      now > 8640000000000000 - DAY_MS) {
    throw new Error("invalid-maintenance-clock");
  }
}

function assertLimit(limit, maximum) {
  if (!Number.isInteger(limit) || limit < 1 || limit > maximum) {
    throw new Error("invalid-maintenance-limit");
  }
}

function expirationMillis(value) {
  if (value instanceof Date) return value.getTime();
  // Admin SDK snapshots contain Firestore Timestamp rather than Date.
  if (value && typeof value.toMillis === "function") return value.toMillis();
  return NaN;
}

function classifyRateRecord(id, record, cutoff) {
  const isGlobal = id === GLOBAL_RATE_ID;
  const duration = isGlobal ? DAY_MS : WINDOW_MS;
  if (isGlobal) {
    if (!validGlobalEvents(record)) return "invalid";
  } else if (!record || record.schemaVersion !== 1 || !Array.isArray(record.events) ||
      record.events.length < 1 || record.events.length > 1000 ||
      record.events.some((event) => !Number.isSafeInteger(event) || event < 0 ||
        event > 8640000000000000 - duration)) return "invalid";
  const expected = Math.max(...record.events) + duration;
  const actual = expirationMillis(record.expiresAt);
  if (actual !== expected) return "invalid";
  return actual <= cutoff ? "expired" : "retained";
}

function mergeCandidates(groups, maximum, now) {
  // Rotate the preferred group by minute and interleave results. This avoids
  // always preferring the same kind at small batch sizes. It is not a
  // guarantee of scheduling fairness under sustained overload.
  const offset = Math.floor(now / 60000) % groups.length;
  const ordered = [...groups.slice(offset), ...groups.slice(0, offset)];
  // A declaration with two due messages appears only once.
  const picked = new Set();
  for (let i = 0; i < maximum; i++) {
    for (const group of ordered) {
      if (i >= group.length) continue;
      try { assertId(group[i]); } catch { continue; }
      picked.add(group[i]);
      if (picked.size === maximum) return [...picked];
    }
  }
  return [...picked];
}

/** Internal, bounded maintenance. No public method binding or schedule. */
function createWithdrawalMaintenanceRepository({firestore}) {
  if (!firestore || typeof firestore.collection !== "function" ||
      typeof firestore.runTransaction !== "function") {
    throw new Error("invalid-firestore");
  }
  const requests = firestore.collection(COLLECTIONS.requests);
  const limits = firestore.collection(COLLECTIONS.rateLimits);

  async function ids(query, limit) {
    // Empty projection returns document identities rather than declarations.
    const result = await query.select().limit(limit).get();
    return result.docs.map((doc) => doc.id);
  }

  return {
    async listDue({now, limit}) {
      assertTime(now);
      assertLimit(limit, MAX_RECOVERY_REQUESTS);
      // Each query needs only a single-field index. Retry and lease times
      // only exist on their respective active states. The delivery repository
      // checks the actual state and timestamp again in an atomic transaction.
      const groups = await Promise.all([
        ids(requests.where(fieldFor("customer"), "==", STATUS.pending), limit),
        ids(requests.where("delivery.customer.nextAttemptAt", "<=", now), limit),
        ids(requests.where("delivery.customer.leaseUntil", "<=", now), limit),
        ids(requests.where(fieldFor("support"), "==", STATUS.pending), limit),
        ids(requests.where("delivery.support.nextAttemptAt", "<=", now), limit),
        ids(requests.where("delivery.support.leaseUntil", "<=", now), limit),
      ]);
      return mergeCandidates(groups, limit, now);
    },

    async listReview({kind, status, limit, afterId = null}) {
      const field = fieldFor(kind);
      if (![STATUS.failed, STATUS.uncertain].includes(status)) {
        throw new Error("invalid-review-status");
      }
      assertLimit(limit, MAX_REVIEW_RECORDS);
      let query = requests.where(field, "==", status).orderBy("__name__");
      if (afterId !== null) {
        assertId(afterId);
        query = query.startAfter(afterId);
      }
      const records = await ids(query, limit);
      // IDs only. The authorized operator reviews the original in Firestore.
      // No automatic resend, decision on the contract or status overwrite.
      const valid = records.filter((id) => {
        try { assertId(id); return true; } catch { return false; }
      });
      return {ids: valid, invalid: records.length - valid.length,
        nextAfterId: records.length === limit && valid.length > 0 ? valid.at(-1) : null};
    },

    async cleanupRateLimits({now, limit}) {
      assertTime(now);
      assertLimit(limit, MAX_CLEANUP_RECORDS);
      const cutoff = now - CLEANUP_GRACE_MS;
      const candidates = await ids(limits.where("expiresAt", "<=", new Date(cutoff)), limit);
      const result = {scanned: candidates.length, deleted: 0, retained: 0,
        missing: 0, invalid: 0, unavailable: 0};
      for (const id of candidates) {
        if (typeof id !== "string" || (id !== GLOBAL_RATE_ID && !RATE_ID.test(id))) {
          result.invalid += 1;
          continue;
        }
        try {
          const ref = limits.doc(id);
          const outcome = await firestore.runTransaction(async (tx) => {
            const snapshot = await tx.get(ref);
            if (!snapshot.exists) return "missing";
            const classification = classifyRateRecord(id, snapshot.data(), cutoff);
            if (classification !== "expired") return classification;
            // Re-read and delete atomically: a concurrent new declaration
            // refreshing this counter must not lose its fresh rate history.
            tx.delete(ref);
            return "deleted";
          });
          result[outcome] += 1;
        } catch {
          result.unavailable += 1;
        }
      }
      return result;
    },
  };
}

module.exports = {
  CLEANUP_GRACE_MS, MAX_RECOVERY_REQUESTS, MAX_CLEANUP_RECORDS,
  MAX_REVIEW_RECORDS, createWithdrawalMaintenanceRepository,
};
