"use strict";

const {normalizeWithdrawalRequest, requestFingerprint} = require("./request");

const DELIVERY_FIELDS = Object.freeze({
  customer: "customerConfirmation",
  support: "supportNotification",
});
const LEASE_MS = 5 * 60 * 1000;
const RETRY_DELAY_MS = 30 * 1000;
const MAX_ATTEMPTS = 3;
const STATUS = Object.freeze({
  pending: "pending",
  sending: "sending",
  retryable: "retryable",
  accepted: "smtp-accepted",
  failed: "failed",
  uncertain: "uncertain",
});
const RESULT_CODES = Object.freeze({
  [STATUS.accepted]: ["smtp-accepted"],
  [STATUS.retryable]: ["smtp-temporary-rejection", "smtp-before-connection"],
  [STATUS.failed]: ["smtp-permanent-rejection"],
  [STATUS.uncertain]: ["smtp-ambiguous", "transport-failed"],
});
const uuid = /^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/;

function assertId(id) {
  if (typeof id !== "string" || id.length !== 36 || !uuid.test(id)) {
    throw new Error("invalid-delivery-id");
  }
}

function fieldFor(kind) {
  if (!Object.hasOwn(DELIVERY_FIELDS, kind)) throw new Error("invalid-delivery-kind");
  return DELIVERY_FIELDS[kind];
}

function assertAcceptedRecord(record) {
  if (!record || record.schemaVersion !== 1 ||
      record.declaration !== "withdraw-direct-filalog-contract") {
    throw new Error("invalid-accepted-record");
  }
  assertId(record.id);
  const at = Date.parse(record.receivedAt);
  if (!Number.isSafeInteger(at) || at < 0 ||
      new Date(at).toISOString() !== record.receivedAt) {
    throw new Error("invalid-accepted-record");
  }
  let normalized;
  try {
    normalized = normalizeWithdrawalRequest({
      requestId: record.id,
      name: record.name,
      contract: record.contract,
      email: record.email,
      locale: record.locale,
      confirmed: true,
    });
  } catch {
    throw new Error("invalid-accepted-record");
  }
  if (normalized.name !== record.name || normalized.contract !== record.contract ||
      normalized.email !== record.email || requestFingerprint(normalized) !== record.fingerprint) {
    throw new Error("invalid-accepted-record");
  }
}

function messageIdFor(id, kind) {
  assertId(id);
  fieldFor(kind);
  return `<filalog-withdrawal.${id}.${kind}@filalog.de>`;
}

function assertNow(now) {
  if (!Number.isSafeInteger(now) || now < 0 ||
      now > Number.MAX_SAFE_INTEGER - LEASE_MS) {
    throw new Error("invalid-delivery-clock");
  }
}

function readState(record, kind) {
  const status = record[fieldFor(kind)];
  if (record.delivery !== undefined &&
      (!record.delivery || typeof record.delivery !== "object" ||
       Array.isArray(record.delivery) ||
       Object.keys(record.delivery).some((key) => !Object.hasOwn(DELIVERY_FIELDS, key)))) {
    throw new Error("invalid-delivery-state");
  }
  const meta = record.delivery?.[kind];
  if (!Object.values(STATUS).includes(status)) throw new Error("invalid-delivery-state");
  if (status === STATUS.pending && meta === undefined) {
    return {status, meta: {attempts: 0}};
  }
  if (!meta || meta.schemaVersion !== 1 ||
      !Number.isSafeInteger(meta.attempts) || meta.attempts < 1 ||
      meta.attempts > MAX_ATTEMPTS ||
      meta.messageId !== messageIdFor(record.id, kind)) {
    throw new Error("invalid-delivery-state");
  }
  if (status === STATUS.pending) throw new Error("invalid-delivery-state");
  if (status === STATUS.sending &&
      (!Number.isSafeInteger(meta.leaseUntil) || meta.leaseUntil < 0 ||
      typeof meta.leaseToken !== "string" || !uuid.test(meta.leaseToken) ||
      meta.leaseToken.length !== 36)) {
    throw new Error("invalid-delivery-state");
  }
  if (status === STATUS.retryable &&
      (!Number.isSafeInteger(meta.nextAttemptAt) || meta.nextAttemptAt < 0 ||
      meta.attempts >= MAX_ATTEMPTS)) {
    throw new Error("invalid-delivery-state");
  }
  return {status, meta};
}

function patchFor(record, kind, status, meta) {
  return {
    [fieldFor(kind)]: status,
    delivery: {...(record.delivery || {}), [kind]: meta},
  };
}

function endLease(meta, now, resultCode) {
  const {leaseToken: unusedToken, leaseUntil: unusedUntil,
    nextAttemptAt: unusedRetry, ...rest} = meta;
  return {...rest, completedAt: now, resultCode};
}

// An expired claim may already have handed a message to SMTP. Never
// automatically reclaim it; a human reconciliation path is required.
function planClaim(record, kind, now, token) {
  assertAcceptedRecord(record);
  assertNow(now);
  assertId(token);
  const {status, meta} = readState(record, kind);
  if (status === STATUS.sending) {
    if (now < meta.leaseUntil) return {status, patch: null};
    return {
      status: STATUS.uncertain,
      patch: patchFor(record, kind, STATUS.uncertain, endLease(meta, now, "lease-expired")),
    };
  }
  if (![STATUS.pending, STATUS.retryable].includes(status) ||
      (status === STATUS.retryable && now < meta.nextAttemptAt)) {
    return {status, patch: null};
  }
  const next = {
    schemaVersion: 1,
    attempts: meta.attempts + 1,
    messageId: messageIdFor(record.id, kind),
    leaseToken: token,
    leaseUntil: now + LEASE_MS,
    lastAttemptAt: now,
  };
  return {
    status: STATUS.sending,
    leaseToken: token,
    patch: patchFor(record, kind, STATUS.sending, next),
  };
}

function safeOutcome(outcome) {
  if (outcome && typeof outcome.status === "string" &&
      Object.hasOwn(RESULT_CODES, outcome.status) &&
      RESULT_CODES[outcome.status].includes(outcome.code)) {
    return {status: outcome.status, code: outcome.code};
  }
  return {status: STATUS.uncertain, code: "transport-failed"};
}

function planFinish(record, kind, now, token, outcome) {
  assertAcceptedRecord(record);
  assertNow(now);
  assertId(token);
  const {status, meta} = readState(record, kind);
  if (status !== STATUS.sending || meta.leaseToken !== token) {
    return {status, committed: false, patch: null};
  }
  const result = safeOutcome(outcome);
  let nextStatus = result.status;
  const next = endLease(meta, now, result.code);
  if (nextStatus === STATUS.retryable) {
    if (meta.attempts >= MAX_ATTEMPTS) {
      nextStatus = STATUS.failed;
      next.resultCode = "attempt-limit";
    } else {
      next.nextAttemptAt = now + RETRY_DELAY_MS;
    }
  }
  return {
    status: nextStatus,
    committed: true,
    patch: patchFor(record, kind, nextStatus, next),
  };
}

module.exports = {
  STATUS, MAX_ATTEMPTS, LEASE_MS, RETRY_DELAY_MS,
  assertAcceptedRecord, assertId, fieldFor, messageIdFor,
  planClaim, planFinish, safeOutcome,
};
