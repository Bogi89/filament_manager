"use strict";

const {COLLECTIONS} = require("./firestore_repository");
const {LIMITS, createRecipientRateKeyFactory, advanceRateWindow} = require("./rate_limits");
const {GLOBAL_RATE_ID, advanceGlobalWindow} = require("./public_rate_limits");
const {assertAcceptedRecord, STATUS} = require("./delivery_state");

/**
 * Alternative repository for an ingress without a proven source-IP boundary.
 * No client IP, proxy header, account, cookie, or device fingerprint is used.
 * One shared rolling hour/day budget and the existing per-recipient budget
 * are checked atomically with the new declaration. Never expose the older
 * source-only repository as a second public route to bypass this shared cap.
 */
function createPublicWithdrawalRepository({firestore, rateKey}) {
  if (!firestore || typeof firestore.runTransaction !== "function" ||
      typeof firestore.collection !== "function") {
    throw new Error("invalid-firestore");
  }
  const recipientKey = createRecipientRateKeyFactory(rateKey);
  const requests = firestore.collection(COLLECTIONS.requests);
  const limits = firestore.collection(COLLECTIONS.rateLimits);
  const globalRef = limits.doc(GLOBAL_RATE_ID);
  return {
    async createOrRead(candidate) {
      assertAcceptedRecord(candidate);
      if (candidate.customerConfirmation !== STATUS.pending ||
          candidate.supportNotification !== STATUS.pending || candidate.delivery !== undefined) {
        throw new Error("invalid-withdrawal-candidate");
      }
      const now = Date.parse(candidate.receivedAt);
      const requestRef = requests.doc(candidate.id);
      const recipientRef = limits.doc(`recipient_${recipientKey(candidate.email)}`);
      return firestore.runTransaction(async (tx) => {
        const previous = await tx.get(requestRef);
        if (previous.exists) return previous.data();
        // Read shared budget before the recipient. Rejected declarations cost
        // no budget writes, do not trigger email, and receive no receipt.
        const global = await tx.get(globalRef);
        const nextGlobal = advanceGlobalWindow(global.exists ? global.data() : null, now);
        const recipient = await tx.get(recipientRef);
        const nextRecipient = advanceRateWindow(recipient.exists ? recipient.data() : null,
          now, LIMITS.recipient);
        tx.create(requestRef, candidate);
        tx.set(globalRef, nextGlobal);
        tx.set(recipientRef, nextRecipient);
        return candidate;
      });
    },
  };
}

module.exports = {createPublicWithdrawalRepository};
