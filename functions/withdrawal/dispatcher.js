"use strict";

const {STATUS, assertId, safeOutcome} = require("./delivery_state");

/**
 * Dispatch one already accepted direct withdrawal. At most one SMTP call
 * per pending message in this invocation. The customer is attempted first;
 * a failure does not intentionally suppress the independent support message.
 *
 * Only a trusted backend entry point may call this, after acceptance or
 * authorized internal recovery. Never expose arbitrary IDs as an email API.
 */
function createWithdrawalDispatcher({repository, transport}) {
  if (!repository || typeof repository.claim !== "function" ||
      typeof repository.finish !== "function" ||
      !transport || typeof transport.send !== "function") {
    throw new Error("invalid-withdrawal-dispatcher");
  }

  async function one(id, kind) {
    let claim;
    try {
      claim = await repository.claim(id, kind);
    } catch {
      return "storage-unavailable";
    }
    if (!claim?.leaseToken) return claim?.status || "storage-unavailable";

    let outcome;
    try {
      outcome = safeOutcome(await transport.send(claim.record, kind));
    } catch {
      outcome = {status: STATUS.uncertain, code: "transport-failed"};
    }

    try {
      const completed = await repository.finish(id, kind, claim.leaseToken, outcome);
      // A mail server success is only reported once its state was committed.
      return completed.committed ? completed.status : "storage-unavailable";
    } catch {
      return "storage-unavailable";
    }
  }

  return async function dispatch(id) {
    assertId(id);
    const customer = await one(id, "customer");
    const support = await one(id, "support");
    // No original contents, error strings or lease tokens leave the dispatcher.
    return {customerConfirmation: customer, supportNotification: support};
  };
}

module.exports = {createWithdrawalDispatcher};
