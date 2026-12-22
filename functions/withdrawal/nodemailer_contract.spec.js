"use strict";

const assert = require("node:assert/strict");
const {readFileSync} = require("node:fs");
const path = require("node:path");
const {randomUUID} = require("node:crypto");
const {test} = require("node:test");
const nodemailer = require("nodemailer");
const {acceptWithdrawal} = require("./intake");
const {createStratoWithdrawalTransport} = require("./strato_transport");
const {STATUS, messageIdFor} = require("./delivery_state");

const version = "10.6.7";
const functionsDir = path.resolve(__dirname, "..");

test("exact approved Nodemailer dependency is installed and locked", () => {
  const pkg = JSON.parse(readFileSync(path.join(functionsDir, "package.json"), "utf8"));
  const lock = JSON.parse(readFileSync(path.join(functionsDir, "package-lock.json"), "utf8"));
  const installed = JSON.parse(readFileSync(path.join(functionsDir,
      "node_modules/nodemailer/package.json"), "utf8"));
  assert.equal(pkg.dependencies.nodemailer, version);
  assert.equal(lock.packages["node_modules/nodemailer"].version, version);
  assert.equal(installed.version, version);
  assert.equal(typeof nodemailer.createTransport, "function");
});

test("real Nodemailer offline MIME serializer retains exactly the intended envelopes", async () => {
  // STREAM transport serializes a message to memory: no SMTP socket,
  // authentication or real email is used by this test.
  const stream = nodemailer.createTransport({
    streamTransport: true, buffer: true,
    disableFileAccess: true, disableUrlAccess: true,
  });
  const emitted = [];
  const adapter = createStratoWithdrawalTransport({
    password: "offline-test-only",
    createTransport(options) {
      assert.equal(options.host, "smtp.strato.de");
      assert.equal(options.secure, true);
      return {
        async sendMail(message) {
          const info = await stream.sendMail(message);
          emitted.push(info);
          // Simulate SMTP acceptance only after the actual serializer has
          // returned its real envelope; this is NOT a real SMTP response.
          return {accepted: info.envelope.to, rejected: []};
        },
      };
    },
  });
  const record = await acceptWithdrawal({
    requestId: randomUUID(),
    name: "Testperson",
    contract: "Direktes FilaLog-Konto\nBcc: other@example.test",
    email: "Example+test@example.test",
    locale: "en",
    confirmed: true,
  }, {
    repository: {createOrRead: async (candidate) => candidate},
    clock: () => new Date("2026-12-18T10:00:00.000Z"),
  });
  for (const kind of ["customer", "support"]) {
    assert.equal((await adapter.send(record, kind)).status, STATUS.accepted);
    const info = emitted[emitted.length - 1];
    const expected = kind === "customer" ? record.email : "support@filalog.de";
    assert.deepEqual(info.envelope, {from: "support@filalog.de", to: [expected]});
    assert.equal(info.messageId, messageIdFor(record.id, kind));
    assert.ok(Buffer.isBuffer(info.message));
    const mime = info.message.toString("utf8");
    const headers = mime.split(/\r?\n\r?\n/, 1)[0];
    assert.match(headers, /^From: support@filalog\.de\s*$/im);
    assert.match(headers, /^Reply-To: support@filalog\.de\s*$/im);
    assert.doesNotMatch(headers, /^(Cc|Bcc):/im);
    assert.match(headers, /^Content-Type: text\/plain/im);
    assert.ok(!mime.includes("offline-test-only"));
  }
});
