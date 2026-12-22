"use strict";

const {createHmac} = require("node:crypto");
const {isIP} = require("node:net");
const {WithdrawalError} = require("./request");

// These limits apply to new requests only, not idempotent retries.
// They are operational safeguards, never a decision about withdrawal rights.
const WINDOW_MS = 60 * 60 * 1000;
const LIMITS = Object.freeze({recipient: 5, source: 20});

function canonicalSource(address) {
  if (typeof address !== "string" || address.length > 64 ||
      address.includes("%") || !isIP(address)) {
    throw new Error("invalid-trusted-source-address");
  }
  if (isIP(address) === 4) return `ipv4:${address}`;

  // Normalize IPv6, including IPv4-mapped addresses. Group native IPv6
  // by /64 so switching interface identifiers does not reset the limit.
  const canonical = new URL(`http://[${address}]/`).hostname.slice(1, -1);
  const halves = canonical.split("::");
  const left = halves[0] ? halves[0].split(":") : [];
  const right = halves.length === 2 && halves[1] ? halves[1].split(":") : [];
  const expanded = halves.length === 2 ?
    [...left, ...Array(8 - left.length - right.length).fill("0"), ...right] :
    left;
  const words = expanded.map((part) => parseInt(part, 16));
  if (words.length !== 8 || words.some((word) => !Number.isInteger(word))) {
    throw new Error("invalid-trusted-source-address");
  }
  if (words.slice(0, 5).every((word) => word === 0) && words[5] === 0xffff) {
    return `ipv4:${words[6] >> 8}.${words[6] & 255}.${words[7] >> 8}.${words[7] & 255}`;
  }
  return `ipv6-64:${words.slice(0, 4).map((word) => word.toString(16)).join(":")}`;
}

function makeDigest(secret) {
  if (!Buffer.isBuffer(secret) || secret.length !== 32) {
    throw new Error("invalid-withdrawal-rate-key");
  }
  const key = Buffer.from(secret);
  return (kind, value) => createHmac("sha256", key)
      .update(`filalog:withdrawal:v1:${kind}:${value}`, "utf8")
      .digest("hex");
}

function createRecipientRateKeyFactory(secret) {
  const digest = makeDigest(secret);
  return (email) => {
    if (typeof email !== "string" || !email.includes("@")) {
      throw new Error("invalid-validated-email");
    }
    // Same recipient namespace in both modes. Case-fold only for throttling.
    return digest("recipient", email.toLowerCase());
  };
}

function createRateKeyFactory(secret, sourceAddress) {
  const digest = makeDigest(secret);
  const sourceKey = digest("source", canonicalSource(sourceAddress));
  const recipientKey = createRecipientRateKeyFactory(secret);
  return (email) => ({source: sourceKey, recipient: recipientKey(email)});
}

function advanceRateWindow(existing, now, limit) {
  if (!Number.isSafeInteger(now) || now < 0 ||
      !Number.isSafeInteger(limit) || limit < 1) {
    throw new Error("invalid-rate-window");
  }
  let history = [];
  if (existing !== null) {
    if (!existing || existing.schemaVersion !== 1 ||
        !Array.isArray(existing.events) || existing.events.length > 1000 ||
        existing.events.some((event) => !Number.isSafeInteger(event) || event < 0)) {
      throw new Error("invalid-stored-rate-window");
    }
    history = existing.events.filter((event) => event > now - WINDOW_MS);
  }
  if (history.length >= limit) {
    // No recipient, address, quota state or storage path in the error.
    throw new WithdrawalError("rate-limited");
  }
  const events = [...history, now].sort((a, b) => a - b);
  return {
    schemaVersion: 1,
    events,
    // Expiration metadata for a future approved cleanup policy.
    // Merely setting this field does not enable automatic Firestore TTL.
    expiresAt: new Date(events[events.length - 1] + WINDOW_MS),
  };
}

module.exports = {
  LIMITS,
  WINDOW_MS,
  createRateKeyFactory,
  createRecipientRateKeyFactory,
  advanceRateWindow,
};
