"use strict";
const test = require("node:test");
const assert = require("node:assert/strict");
const {createHmac} = require("node:crypto");
const {verifyPaddleSignature} = require("./paddle_webhook_signature");
const now = 1800000000000;
const ts = now / 1000;
const body = '{"event_type":"transaction.completed"}';
const secret = "test-only-secret";
const sign = (time, payload = body) => `ts=${time};h1=${createHmac(
    "sha256", secret).update(`${time}:${payload}`).digest("hex")}`;
test("valid signature", () => assert.equal(
    verifyPaddleSignature(body, secret, sign(ts), now), true));
test("changed body", () => assert.equal(
    verifyPaddleSignature(body + " ", secret, sign(ts), now), false));
test("wrong secret", () => assert.equal(
    verifyPaddleSignature(body, "wrong", sign(ts), now), false));
test("expired signature", () => assert.equal(
    verifyPaddleSignature(body, secret, sign(ts - 6), now), false));
test("future signature", () => assert.equal(
    verifyPaddleSignature(body, secret, sign(ts + 6), now), false));
test("malformed timestamp", () => assert.equal(
    verifyPaddleSignature(body, secret, sign(ts).replace(`ts=${ts}`,
        `ts=${ts}junk`), now), false));
test("duplicate timestamp", () => assert.equal(
    verifyPaddleSignature(body, secret, sign(ts) + `;ts=${ts}`, now), false));
