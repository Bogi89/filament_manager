"use strict";

const {TextDecoder} = require("node:util");
const {WithdrawalError, normalizeWithdrawalRequest, requestFingerprint} = require("./request");
const {STATUS, assertAcceptedRecord} = require("./delivery_state");
const {createWithdrawalAdmission} = require("./admission");

const WITHDRAWAL_PATH = "/api/withdrawal";
const MAX_BODY_BYTES = 16 * 1024;
const PRODUCTION_ORIGINS = Object.freeze([
  "https://filalog.de",
  "https://www.filalog.de",
  "https://filament-manager-7d123.web.app",
  "https://filament-manager-7d123.firebaseapp.com",
]);
const INVALID_FIELDS = new Set(["requestId", "name", "contract", "email", "locale", "confirmed"]);

function send(res, status, body, retryAfter) {
  res.set("Cache-Control", "private, no-store, max-age=0");
  res.set("X-Content-Type-Options", "nosniff");
  res.set("Referrer-Policy", "no-referrer");
  if (retryAfter !== undefined) res.set("Retry-After", String(retryAfter));
  return res.status(status).json(body);
}

function unconfirmed(res, status, code, options = {}) {
  // Lack of confirmation is not proof that an earlier submission with the
  // same UUID was never accepted. Do not instruct the caller to create a
  // fresh ID after a possibly successful transmission.
  const body = {status: "unconfirmed", code};
  if (options.field !== undefined && INVALID_FIELDS.has(options.field)) {
    body.field = options.field;
  }
  return send(res, status, body, options.retryAfter);
}

function validOriginConfiguration(origins) {
  if (!Array.isArray(origins) || origins.length === 0) return false;
  return origins.every((origin) => {
    if (typeof origin !== "string") return false;
    try {
      const parsed = new URL(origin);
      return ["https:", "http:"].includes(parsed.protocol) && parsed.origin === origin;
    } catch {
      return false;
    }
  });
}

function parseInput(req) {
  if (!Buffer.isBuffer(req.rawBody)) throw new WithdrawalError("invalid-json");
  if (req.rawBody.length > MAX_BODY_BYTES) throw new WithdrawalError("body-too-large");
  try {
    return JSON.parse(new TextDecoder("utf-8", {fatal: true}).decode(req.rawBody));
  } catch {
    throw new WithdrawalError("invalid-json");
  }
}

function confirmationStatus(record, result) {
  if (record.customerConfirmation === STATUS.accepted ||
      result?.customerConfirmation === STATUS.accepted) {
    return "smtp-accepted";
  }
  if ([STATUS.pending, STATUS.retryable, STATUS.sending].includes(result?.customerConfirmation)) {
    return "pending";
  }
  return "not-confirmed";
}

function intakeError(res, error) {
  if (error instanceof WithdrawalError) {
    switch (error.code) {
      case "invalid-json":
      case "invalid-request":
        return unconfirmed(res, 400, error.code, {field: error.field});
      case "body-too-large":
        return unconfirmed(res, 413, "body-too-large");
      case "request-conflict":
        return unconfirmed(res, 409, "request-conflict");
      case "rate-limited":
        return unconfirmed(res, 429, "rate-limited", {retryAfter:
          Number.isInteger(error.retryAfter) && error.retryAfter >= 1 &&
          error.retryAfter <= 86400 ? error.retryAfter : 60});
      default:
        break;
    }
  }
  // Firestore commit outcome may be unknown. Never echo internal errors,
  // addresses, secret configuration, declaration fields or stack traces.
  return unconfirmed(res, 503, "temporarily-unavailable", {retryAfter: 5});
}

/**
 * HTTP boundary only. It must be wired to the server acceptance and dispatch
 * services by the future deployment wrapper; importing it does not expose
 * any route, initialize Firebase or send mail.
 */
function createWithdrawalHttpHandler({
  accept, dispatch,
  origins = PRODUCTION_ORIGINS,
  admission = createWithdrawalAdmission(),
}) {
  if (typeof accept !== "function" || typeof dispatch !== "function" ||
      !validOriginConfiguration(origins) || typeof admission?.acquire !== "function") {
    throw new Error("invalid-withdrawal-http-configuration");
  }
  const allowedOrigins = new Set(origins);
  return async function handleWithdrawal(req, res) {
    if (req.path !== WITHDRAWAL_PATH ||
        req.originalUrl?.includes("?") || req.url?.includes("?")) {
      return unconfirmed(res, 404, "not-found");
    }
    if (req.method !== "POST") {
      res.set("Allow", "POST");
      return unconfirmed(res, 405, "method-not-allowed");
    }
    const origin = req.get("origin");
    const fetchSite = req.get("sec-fetch-site");
    // Restrict browser cross-origin use. Headers do not authenticate the
    // consumer; malicious non-browser clients can manufacture them.
    if ((origin !== undefined && !allowedOrigins.has(origin)) || fetchSite === "cross-site") {
      return unconfirmed(res, 403, "origin-not-allowed");
    }
    const type = req.get("content-type");
    if (typeof type !== "string" ||
        !/^application\/json(?:\s*;\s*charset\s*=\s*(?:"utf-8"|utf-8))?\s*$/i.test(type)) {
      return unconfirmed(res, 415, "unsupported-content-type");
    }
    const encoding = req.get("content-encoding");
    if (encoding !== undefined &&
        (typeof encoding !== "string" || encoding.toLowerCase() !== "identity")) {
      return unconfirmed(res, 415, "unsupported-content-encoding");
    }
    const length = req.get("content-length");
    if (length !== undefined) {
      if (typeof length !== "string" || !/^[0-9]+$/.test(length)) {
        return unconfirmed(res, 400, "invalid-content-length");
      }
      if (Number(length) > MAX_BODY_BYTES) return unconfirmed(res, 413, "body-too-large");
    }
    let input;
    try {
      // rawBody is the Firebase Functions/Express raw request buffer. Ignore
      // any conflicting pre-parsed body object.
      input = normalizeWithdrawalRequest(parseInput(req));
    } catch (error) {
      return intakeError(res, error);
    }

    let slot;
    try {
      slot = admission.acquire();
    } catch {
      return unconfirmed(res, 503, "temporarily-unavailable", {retryAfter: 5});
    }
    if (!slot.allowed) {
      return unconfirmed(res, 429, "temporarily-busy", {retryAfter: slot.retryAfter});
    }

    try {
      let record;
      try {
        record = await accept(input, req);
        assertAcceptedRecord(record);
        if (record.id !== input.requestId ||
            record.fingerprint !== requestFingerprint(input)) {
          throw new Error("invalid-accepted-receipt");
        }
      } catch (error) {
        return intakeError(res, error);
      }

      // Durable intake already succeeded. SMTP or delivery-status failure
      // must not change it into a failed/submission-unknown response.
      let result;
      if (record.customerConfirmation === STATUS.accepted &&
          record.supportNotification === STATUS.accepted) {
        result = {customerConfirmation: STATUS.accepted};
      } else {
        try {
          result = await dispatch(record.id);
        } catch {
          result = undefined;
        }
      }
      return send(res, 200, {
        status: "accepted",
        requestId: record.id,
        receivedAt: record.receivedAt,
        confirmation: confirmationStatus(record, result),
      });
    } finally {
      slot.release();
    }
  };
}

module.exports = {
  WITHDRAWAL_PATH, MAX_BODY_BYTES, PRODUCTION_ORIGINS,
  createWithdrawalHttpHandler,
};
