"use strict";

const assert = require("node:assert/strict");
const test = require("node:test");
const {parseMinorAmount, inspectPaddleTransactionTotals} =
    require("./paddle_amounts");

/**
 * Creates a representative Paddle transaction event for amount tests.
 * @param {object} overrides Transaction fields to override.
 * @return {object} Test transaction event.
 */
function makeEvent(overrides = {}) {
  return {
    eventType: "transaction.completed",
    data: {
      status: "completed",
      currencyCode: "EUR",
      details: {totals: {total: "1999", subtotal: "1680", tax: "319"}},
      ...overrides,
    },
  };
}

test("accepts a completed EUR transaction with integer minor units", () => {
  assert.deepEqual(inspectPaddleTransactionTotals(makeEvent()), {
    valid: true, currency: "EUR", totalMinor: 1999,
    subtotalMinor: 1680, taxMinor: 319,
    isPositiveAmount: true, isZeroAmount: false,
  });
});

test("zero total is valid but is not a paid transaction", () => {
  const result = inspectPaddleTransactionTotals(makeEvent({
    details: {totals: {total: "0", subtotal: "0", tax: "0"}},
  }));
  assert.equal(result.valid, true);
  assert.equal(result.isPositiveAmount, false);
  assert.equal(result.isZeroAmount, true);
});

test("discounted transaction uses the actual total, not list price", () => {
  const result = inspectPaddleTransactionTotals(makeEvent({
    details: {totals: {total: "999", subtotal: "840", tax: "159"}},
  }));
  assert.equal(result.totalMinor, 999);
});

test("missing totals are rejected", () => {
  assert.equal(inspectPaddleTransactionTotals(makeEvent({details: {}})).reason,
      "missing_totals");
});

test("missing tax is rejected", () => {
  assert.equal(inspectPaddleTransactionTotals(makeEvent({
    details: {totals: {total: "1999", subtotal: "1680"}},
  })).reason, "invalid_totals");
});

test("wrong currency is rejected", () => {
  assert.equal(inspectPaddleTransactionTotals(makeEvent({
    currencyCode: "USD",
  })).reason, "currency_mismatch");
});

test("non-completed transaction is rejected", () => {
  assert.equal(inspectPaddleTransactionTotals(makeEvent({
    status: "billed",
  })).reason, "not_completed");
});

test("unexpected event type is rejected", () => {
  assert.equal(inspectPaddleTransactionTotals({
    ...makeEvent(), eventType: "subscription.activated",
  }).reason, "not_completed");
});

test("invalid minor unit formats are rejected", () => {
  for (const value of [null, undefined, 19.99, "19.99", "-1", "01",
    "1e3", "", " 1999", "9007199254740992"]) {
    assert.equal(parseMinorAmount(value), null);
  }
});

test("safe integer minor amounts are accepted", () => {
  assert.equal(parseMinorAmount("0"), 0);
  assert.equal(parseMinorAmount("1999"), 1999);
});

test("invalid amount in any required total rejects the payload", () => {
  for (const field of ["total", "subtotal", "tax"]) {
    const totals = {total: "1999", subtotal: "1680", tax: "319"};
    totals[field] = "bad";
    assert.equal(inspectPaddleTransactionTotals(makeEvent({
      details: {totals},
    })).reason, "invalid_totals");
  }
});
