"use strict";

/**
 * Pure Paddle transaction totals validation for FilaLog.
 * This module does not grant access, write Firestore or record monitoring.
 * Amounts are minor currency units (cents for EUR), not floating-point euros.
 */
const MAX_SAFE_AMOUNT = Number.MAX_SAFE_INTEGER;

/**
 * Parse a Paddle monetary value without floating-point conversion.
 * @param {unknown} value Raw amount in minor currency units.
 * @return {number|null} Safe integer or null.
 */
function parseMinorAmount(value) {
  if (typeof value !== "string" || !/^(0|[1-9][0-9]*)$/.test(value)) {
    return null;
  }
  const parsed = Number(value);
  return Number.isSafeInteger(parsed) && parsed >= 0 &&
      parsed <= MAX_SAFE_AMOUNT ? parsed : null;
}

/**
 * Validate the monetary totals on a verified Paddle transaction.completed
 * webhook. The caller must separately verify the Paddle signature, event,
 * environment, subscription, product and price.
 *
 * @param {object} event Verified Paddle webhook payload.
 * @param {object} [options] Expected currency.
 * @return {Readonly<object>} Sanitized totals or a rejection reason.
 */
function inspectPaddleTransactionTotals(event, options = {}) {
  const currency = options.currency || "EUR";
  if (currency !== "EUR") {
    return Object.freeze({valid: false, reason: "unsupported_currency"});
  }
  if (!event || typeof event !== "object" ||
      event.eventType !== "transaction.completed" ||
      !event.data || typeof event.data !== "object" ||
      event.data.status !== "completed") {
    return Object.freeze({valid: false, reason: "not_completed"});
  }
  if (event.data.currencyCode !== currency) {
    return Object.freeze({valid: false, reason: "currency_mismatch"});
  }
  const totals = event.data.details && event.data.details.totals;
  if (!totals || typeof totals !== "object" || Array.isArray(totals)) {
    return Object.freeze({valid: false, reason: "missing_totals"});
  }
  const total = parseMinorAmount(totals.total);
  const subtotal = parseMinorAmount(totals.subtotal);
  const tax = parseMinorAmount(totals.tax);
  if (total === null || subtotal === null || tax === null) {
    return Object.freeze({valid: false, reason: "invalid_totals"});
  }
  // Do not impose subtotal + tax == total: Paddle may account for discounts,
  // credits and adjustments in other total fields.
  return Object.freeze({
    valid: true,
    currency,
    totalMinor: total,
    subtotalMinor: subtotal,
    taxMinor: tax,
    isPositiveAmount: total > 0,
    isZeroAmount: total === 0,
  });
}

module.exports = Object.freeze({
  parseMinorAmount,
  inspectPaddleTransactionTotals,
});
