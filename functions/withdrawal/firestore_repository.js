"use strict";

const {
  LIMITS,
  createRateKeyFactory,
  advanceRateWindow,
} = require("./rate_limits");

const COLLECTIONS = Object.freeze({
  requests: "withdrawalRequests",
  rateLimits: "withdrawalRateLimits",
});

/**
 * Server-only Firestore repository for direct FilaLog withdrawals.
 *
 * The HTTP boundary must supply the trusted transport address and a random
 * 32-byte secret, not headers or values supplied directly by the consumer.
 * This module does not initialize Firebase or expose an endpoint.
 * Only acceptWithdrawal's normalized, server-stamped candidate is accepted.
 */
function createFirestoreWithdrawalRepository({firestore, rateKey, sourceAddress}) {
  if (!firestore || typeof firestore.runTransaction !== "function" ||
      typeof firestore.collection !== "function") {
    throw new Error("invalid-firestore");
  }
  const keysForEmail = createRateKeyFactory(rateKey, sourceAddress);
  const requests = firestore.collection(COLLECTIONS.requests);
  const rateLimits = firestore.collection(COLLECTIONS.rateLimits);

  return {
    async createOrRead(candidate) {
      if (!candidate || typeof candidate.id !== "string" ||
          candidate.id.length !== 36 ||
          !/^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/.test(candidate.id) ||
          candidate.declaration !== "withdraw-direct-filalog-contract" ||
          typeof candidate.receivedAt !== "string") {
        throw new Error("invalid-withdrawal-candidate");
      }
      const now = Date.parse(candidate.receivedAt);
      if (!Number.isSafeInteger(now) || now < 0 ||
          new Date(now).toISOString() !== candidate.receivedAt) {
        throw new Error("invalid-withdrawal-timestamp");
      }

      const requestRef = requests.doc(candidate.id);
      const keys = keysForEmail(candidate.email);
      const sourceRef = rateLimits.doc(`source_${keys.source}`);
      const recipientRef = rateLimits.doc(`recipient_${keys.recipient}`);

      return firestore.runTransaction(async (transaction) => {
        const previous = await transaction.get(requestRef);
        if (previous.exists) {
          // acceptWithdrawal compares fingerprints; never overwrite a prior
          // declaration, even if a different client reuses this UUID.
          return previous.data();
        }
        // All reads occur before any writes. A successful new submission
        // changes exactly three documents in one atomic transaction.
        const source = await transaction.get(sourceRef);
        const recipient = await transaction.get(recipientRef);
        const nextSource = advanceRateWindow(
            source.exists ? source.data() : null, now, LIMITS.source);
        const nextRecipient = advanceRateWindow(
            recipient.exists ? recipient.data() : null, now, LIMITS.recipient);

        transaction.create(requestRef, candidate);
        transaction.set(sourceRef, nextSource);
        transaction.set(recipientRef, nextRecipient);
        return candidate;
      });
    },
  };
}

module.exports = {COLLECTIONS, createFirestoreWithdrawalRepository};
