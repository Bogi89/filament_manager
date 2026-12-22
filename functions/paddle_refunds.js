"use strict";

const {parseMinorAmount} = require("./monitoring_v2/paddle_amounts");

/** Validates approved refunds and updates only the existing purchase record. */
function createPaddleRefundProcessor(db) {
  return async function processRefund(event, environment, owner) {
    const data = event.data || {};
    if (data.action !== "refund" || data.status !== "approved") {
      return {ignored: "not_approved_refund"};
    }
    const validId = (id) => typeof id === "string" &&
      /^[a-zA-Z0-9_-]{1,128}$/.test(id);
    const amount = parseMinorAmount(data.totals && data.totals.total);
    if (!validId(data.id) || !validId(data.transactionId) ||
        !validId(data.subscriptionId) || data.currencyCode !== "EUR" ||
        data.totals.currencyCode !== "EUR" || amount === null || amount <= 0) {
      throw new Error("Invalid Paddle refund");
    }
    const purchaseRef = db.collection("purchaseAnalytics")
        .doc(`paddle_${data.transactionId}`);
    const eventRef = db.collection("paddleWebhookEvents")
        .doc(`${environment}_${event.eventId}`);
    return db.runTransaction(async (tx) => {
      const lease = await tx.get(eventRef);
      if (!lease.exists || lease.data().leaseOwner !== owner ||
          lease.data().processingStatus !== "PROCESSING") {
        throw new Error("Paddle lease lost");
      }
      const snap = await tx.get(purchaseRef);
      if (!snap.exists) throw new Error("Paddle refund purchase not found; retry required");
      const purchase = snap.data();
      if (purchase.provider !== "paddle" ||
          purchase.environment !== environment ||
          purchase.currency !== "EUR" ||
          purchase.transactionId !== data.transactionId ||
          purchase.subscriptionId !== data.subscriptionId ||
          !Number.isSafeInteger(purchase.amount) || purchase.amount <= 0) {
        throw new Error("Paddle refund purchase mismatch");
      }
      const entries = purchase.refundAdjustments === undefined ?
        [] : purchase.refundAdjustments;
      if (!Array.isArray(entries)) throw new Error("Invalid refund history");
      let total = 0;
      const seen = new Set();
      for (const entry of entries) {
        if (!entry || !validId(entry.id) || seen.has(entry.id) ||
            !Number.isSafeInteger(entry.amount) || entry.amount <= 0 ||
            entry.amount > purchase.amount - total) {
          throw new Error("Invalid refund history");
        }
        seen.add(entry.id);
        total += entry.amount;
      }
      if ((purchase.refundedAmount !== undefined &&
          purchase.refundedAmount !== total) ||
          (purchase.netAmount !== undefined &&
          purchase.netAmount !== purchase.amount - total)) {
        throw new Error("Invalid refund totals");
      }
      const existing = entries.find((entry) => entry.id === data.id);
      if (existing) {
        if (existing.amount !== amount) throw new Error("Paddle refund conflict");
        return {ignored: "duplicate_refund"};
      }
      if (amount > purchase.amount - total) {
        throw new Error("Paddle refund exceeds purchase amount");
      }
      total += amount;
      tx.update(purchaseRef, {
        refundAdjustments: [...entries, {id: data.id, amount}],
        refundedAmount: total,
        netAmount: purchase.amount - total,
        refundStatus: total === purchase.amount ? "full" : "partial",
      });
      return {processed: true};
    });
  };
}

module.exports = {createPaddleRefundProcessor};
