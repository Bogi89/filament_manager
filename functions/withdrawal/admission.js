"use strict";

const {performance} = require("node:perf_hooks");

const DEFAULTS = Object.freeze({
  burst: 30,
  perMinute: 30,
  maxInFlight: 4,
  busyRetrySeconds: 5,
});

/**
 * Bounded, process-local admission control. This is supplementary to the
 * durable recipient/source limits, not a global quota or a billing cap.
 * Stores only two scalar counters and a timestamp; no IP or personal data.
 */
function createWithdrawalAdmission({
  clock = () => performance.now(),
  burst = DEFAULTS.burst,
  perMinute = DEFAULTS.perMinute,
  maxInFlight = DEFAULTS.maxInFlight,
} = {}) {
  if (![burst, perMinute, maxInFlight].every((n) => Number.isSafeInteger(n) && n > 0) ||
      typeof clock !== "function") {
    throw new Error("invalid-admission-configuration");
  }
  let tokens = burst;
  let active = 0;
  let last = clock();
  if (!Number.isFinite(last) || last < 0) throw new Error("invalid-admission-clock");
  const rate = perMinute / 60000;

  return {
    acquire() {
      const now = clock();
      if (!Number.isFinite(now) || now < 0) throw new Error("invalid-admission-clock");
      if (now >= last) {
        tokens = Math.min(burst, tokens + (now - last) * rate);
        last = now;
      }
      if (active >= maxInFlight) {
        return {allowed: false, retryAfter: DEFAULTS.busyRetrySeconds};
      }
      if (tokens < 1) {
        return {allowed: false, retryAfter: Math.max(1, Math.ceil((1 - tokens) / rate / 1000))};
      }
      tokens -= 1;
      active += 1;
      let released = false;
      return {
        allowed: true,
        release() {
          if (!released) {
            released = true;
            active -= 1;
          }
        },
      };
    },
  };
}

module.exports = {createWithdrawalAdmission, DEFAULTS};
