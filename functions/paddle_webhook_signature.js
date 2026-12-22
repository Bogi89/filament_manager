"use strict";

const {createHmac, timingSafeEqual} = require("node:crypto");

/**
 * Validates the signed body and timestamp before SDK deserialization.
 * @param {string} body Raw UTF-8 request body.
 * @param {string} secret Webhook signing secret.
 * @param {string} header Paddle-Signature header.
 * @param {number} now Current epoch milliseconds.
 * @return {boolean} Whether the signature is valid.
 */
function verifyPaddleSignature(body, secret, header, now = Date.now()) {
  if (typeof body !== "string" || typeof secret !== "string" ||
      !secret || typeof header !== "string" || header.length > 4096) {
    return false;
  }
  const timestamps = [];
  const hashes = [];
  for (const part of header.split(";")) {
    const match = /^(ts|h1)=([^=]+)$/.exec(part);
    if (!match) return false;
    if (match[1] === "ts") timestamps.push(match[2]);
    else hashes.push(match[2]);
  }
  if (timestamps.length !== 1 || hashes.length !== 1 ||
      !/^[1-9][0-9]{0,12}$/.test(timestamps[0]) ||
      !/^[a-f0-9]{64}$/.test(hashes[0])) return false;
  const timestamp = Number(timestamps[0]);
  if (!Number.isSafeInteger(timestamp) ||
      Math.abs(now - timestamp * 1000) > 5000) return false;
  const expected = createHmac("sha256", secret)
      .update(`${timestamp}:${body}`, "utf8").digest();
  return timingSafeEqual(expected, Buffer.from(hashes[0], "hex"));
}

module.exports = {verifyPaddleSignature};
