"use strict";

const {WINDOW_MS} = require("./rate_limits");
const {WithdrawalError} = require("./request");

// Proposed conservative limits for the small direct-contract workflow.
// These protect ACCEPTED new declarations, not all HTTP invocations or mail
// attempts; they are not a monetary cap. Review availability before launch.
const GLOBAL_RATE_ID = "global_v1";
const GLOBAL_SCHEMA_VERSION = 2;
const DAY_MS = 24 * WINDOW_MS;
const GLOBAL_LIMITS = Object.freeze({hour: 30, day: 100});
const MAX_DATE_MS = 8640000000000000;

function validGlobalEvents(record) {
  return !!record && record.schemaVersion === GLOBAL_SCHEMA_VERSION &&
    Array.isArray(record.events) && record.events.length >= 1 &&
    record.events.length <= GLOBAL_LIMITS.day && record.events.every((event) =>
      Number.isSafeInteger(event) && event >= 0 && event <= MAX_DATE_MS - DAY_MS);
}

function advanceGlobalWindow(existing, now) {
  if (!Number.isSafeInteger(now) || now < 0 || now > MAX_DATE_MS - DAY_MS) {
    throw new Error("invalid-global-rate-clock");
  }
  if (existing !== null && !validGlobalEvents(existing)) {
    throw new Error("invalid-global-rate-state");
  }
  // Retain future timestamps on clock skew: a backwards clock does not reset
  // either budget. Exactly expired events are excluded from their window.
  const history = existing === null ? [] : existing.events.filter((event) => event > now - DAY_MS);
  const hour = history.filter((event) => event > now - WINDOW_MS).sort((a, b) => a - b);
  if (history.length >= GLOBAL_LIMITS.day || hour.length >= GLOBAL_LIMITS.hour) {
    // Return only a bounded wait hint, not quota state or recorded events.
    const ordered = [...history].sort((a, b) => a - b);
    const dayReady = ordered.length >= GLOBAL_LIMITS.day ?
      ordered[ordered.length - GLOBAL_LIMITS.day] + DAY_MS : now;
    const hourReady = hour.length >= GLOBAL_LIMITS.hour ?
      hour[hour.length - GLOBAL_LIMITS.hour] + WINDOW_MS : now;
    const error = new WithdrawalError("rate-limited");
    error.retryAfter = Math.max(1, Math.min(86400,
      Math.ceil((Math.max(dayReady, hourReady) - now) / 1000)));
    throw error;
  }
  const events = [...history, now].sort((a, b) => a - b);
  return {
    schemaVersion: GLOBAL_SCHEMA_VERSION,
    events,
    expiresAt: new Date(events.at(-1) + DAY_MS),
  };
}

module.exports = {
  GLOBAL_RATE_ID, GLOBAL_SCHEMA_VERSION, GLOBAL_LIMITS, DAY_MS,
  validGlobalEvents, advanceGlobalWindow,
};
