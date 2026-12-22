"use strict";

const {createHash} = require("node:crypto");
const {domainToASCII} = require("node:url");

const fields = new Set([
  "requestId", "name", "contract", "email", "locale", "confirmed",
]);
const uuidV4 = /^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i;

class WithdrawalError extends Error {
  constructor(code, field = null) {
    super(code);
    this.name = "WithdrawalError";
    this.code = code;
    this.field = field;
  }
}

function invalid(field) {
  throw new WithdrawalError("invalid-request", field);
}

function text(value, field, limit, multiline = false) {
  if (typeof value !== "string" || value.length > limit * 2) {
    invalid(field);
  }
  const cleaned = value.replace(/\r\n?/g, "\n").normalize("NFC");
  const normalized = cleaned.trim();
  const controls = multiline ?
    /[\u0000-\u0008\u000b-\u001f\u007f-\u009f\u202a-\u202e\u2066-\u2069]/u :
    /[\u0000-\u001f\u007f-\u009f\u2028\u2029\u202a-\u202e\u2066-\u2069]/u;
  if (!normalized || [...normalized].length > limit ||
      controls.test(cleaned) || /[\ud800-\udfff]/u.test(normalized)) {
    invalid(field);
  }
  return normalized;
}

function normalizeEmail(value) {
  if (typeof value !== "string" || value.length > 512 ||
      /[\u0000-\u001f\u007f-\u009f\u2028\u2029]/u.test(value)) {
    invalid("email");
  }
  const email = value.trim();
  const separator = email.lastIndexOf("@");
  if (separator <= 0 || separator === email.length - 1) {
    invalid("email");
  }
  const local = email.slice(0, separator);
  const rawDomain = email.slice(separator + 1);
  // Reject URL delimiters before domainToASCII, which is a URL helper.
  if (!/^[\p{L}\p{M}\p{N}.\-\u3002\uff0e\uff61]+$/u.test(rawDomain)) {
    invalid("email");
  }
  const domain = domainToASCII(rawDomain).toLowerCase();
  // Dot-atom mailbox syntax including international letters/marks.
  // SMTPUTF8 delivery support is checked by the future transport.
  const atom = /^[\p{L}\p{M}\p{N}!#$%&'*+/=?^_`{|}~.-]+$/u;
  const labels = domain.split(".");
  if (!atom.test(local) || local.startsWith(".") || local.endsWith(".") ||
      local.includes("..") || Buffer.byteLength(local, "utf8") > 64 ||
      labels.length < 2 ||
      labels.some((label) => !/^[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?$/.test(label)) ||
      Buffer.byteLength(`${local}@${domain}`, "utf8") > 254) {
    invalid("email");
  }
  return `${local}@${domain}`;
}

function normalizeWithdrawalRequest(input) {
  if (!input || typeof input !== "object" || Array.isArray(input) ||
      ![Object.prototype, null].includes(Object.getPrototypeOf(input)) ||
      Object.keys(input).some((key) => !fields.has(key)) ||
      [...fields].some((key) => !Object.hasOwn(input, key))) {
    invalid(null);
  }
  if (typeof input.requestId !== "string" || input.requestId.length !== 36 ||
      !uuidV4.test(input.requestId)) {
    invalid("requestId");
  }
  if (!["de", "en"].includes(input.locale)) invalid("locale");
  if (input.confirmed !== true) invalid("confirmed");

  return Object.freeze({
    requestId: input.requestId.toLowerCase(),
    name: text(input.name, "name", 160),
    contract: text(input.contract, "contract", 600, true),
    email: normalizeEmail(input.email),
    locale: input.locale,
    confirmed: true,
  });
}

function requestFingerprint(request) {
  return createHash("sha256").update(JSON.stringify([
    request.name, request.contract, request.email, request.locale,
    request.confirmed,
  ]), "utf8").digest("hex");
}

module.exports = {
  WithdrawalError,
  normalizeWithdrawalRequest,
  requestFingerprint,
};
