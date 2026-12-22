"use strict";

const {
  WithdrawalError,
  normalizeWithdrawalRequest,
  requestFingerprint,
} = require("./request");

/**
 * Accept a direct FilaLog contract withdrawal.
 *
 * The repository must atomically create the record or return the existing
 * record for the same ID. It must not overwrite an existing declaration.
 * It must resolve only after durable persistence succeeds.
 *
 * This module performs no network, email or Firebase operations itself.
 * A production repository and delivery worker are separate integrations.
 */
async function acceptWithdrawal(input, {repository, clock = () => new Date()}) {
  const request = normalizeWithdrawalRequest(input);
  const now = clock();
  if (!(now instanceof Date) || !Number.isFinite(now.getTime())) {
    throw new Error("invalid-server-clock");
  }
  const fingerprint = requestFingerprint(request);
  const candidate = {
    schemaVersion: 1,
    id: request.requestId,
    fingerprint,
    receivedAt: now.toISOString(),
    locale: request.locale,
    name: request.name,
    contract: request.contract,
    email: request.email,
    declaration: "withdraw-direct-filalog-contract",
    customerConfirmation: "pending",
    supportNotification: "pending",
  };
  const existing = await repository.createOrRead(candidate);
  if (!existing || existing.id !== candidate.id) {
    throw new Error("invalid-repository-result");
  }
  if (existing.fingerprint !== fingerprint) {
    throw new WithdrawalError("request-conflict");
  }
  // The original timestamp and delivery status are retained on retries.
  // Pending is not a claim that confirmation has already been sent.
  return existing;
}

module.exports = {acceptWithdrawal};
