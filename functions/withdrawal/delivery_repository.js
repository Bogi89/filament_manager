"use strict";

const {randomUUID} = require("node:crypto");
const {COLLECTIONS} = require("./firestore_repository");
const {assertId, fieldFor, planClaim, planFinish} = require("./delivery_state");

/**
 * Server-only status repository. Each claim/finish is an atomic transaction.
 * SMTP must run outside all Firestore transactions, after a durable claim.
 * Only status fields change; the original withdrawal declaration is untouched.
 */
function createWithdrawalDeliveryRepository({
  firestore, clock = Date.now, newToken = randomUUID,
}) {
  if (!firestore || typeof firestore.runTransaction !== "function" ||
      typeof firestore.collection !== "function") {
    throw new Error("invalid-firestore");
  }
  const requests = firestore.collection(COLLECTIONS.requests);

  return {
    async claim(id, kind) {
      assertId(id);
      fieldFor(kind);
      const token = newToken();
      assertId(token);
      const ref = requests.doc(id);
      return firestore.runTransaction(async (tx) => {
        const snapshot = await tx.get(ref);
        if (!snapshot.exists) return {status: "not-found"};
        const record = snapshot.data();
        if (record.id !== id) throw new Error("invalid-accepted-record");
        const decision = planClaim(record, kind, clock(), token);
        if (decision.patch) tx.update(ref, decision.patch);
        return decision.leaseToken ?
          {status: decision.status, leaseToken: token, record} :
          {status: decision.status};
      });
    },

    async finish(id, kind, token, outcome) {
      assertId(id);
      fieldFor(kind);
      assertId(token);
      const ref = requests.doc(id);
      return firestore.runTransaction(async (tx) => {
        const snapshot = await tx.get(ref);
        if (!snapshot.exists) return {status: "not-found", committed: false};
        const record = snapshot.data();
        if (record.id !== id) throw new Error("invalid-accepted-record");
        const result = planFinish(record, kind, clock(), token, outcome);
        if (result.patch) tx.update(ref, result.patch);
        return {status: result.status, committed: result.committed};
      });
    },
  };
}

module.exports = {createWithdrawalDeliveryRepository};
