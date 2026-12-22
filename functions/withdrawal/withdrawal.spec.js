"use strict";

const assert = require("node:assert/strict");
const {test} = require("node:test");
const {
  normalizeWithdrawalRequest,
  requestFingerprint,
} = require("./request");
const {acceptWithdrawal} = require("./intake");
const {buildWithdrawalMessages} = require("./messages");

const requestId = "72e83b60-5a4d-4c26-9d6f-0b341515f1a8";
const receivedAt = "2026-12-18T09:00:00.123Z";
const request = (changes = {}) => ({
  requestId,
  name: "Testperson",
  contract: "Direktes FilaLog-Konto, eröffnet am 16.12.2026",
  email: "example@example.test",
  locale: "de",
  confirmed: true,
  ...changes,
});
const clock = () => new Date(receivedAt);

function fixture() {
  const records = new Map();
  let writes = 0;
  let reads = 0;
  return {
    records,
    get writes() { return writes; },
    get reads() { return reads; },
    repository: {
      async createOrRead(candidate) {
        reads += 1;
        if (!records.has(candidate.id)) {
          writes += 1;
          records.set(candidate.id, structuredClone(candidate));
        }
        return structuredClone(records.get(candidate.id));
      },
    },
  };
}

test("accepts a direct free-contract withdrawal without order ID or login", () => {
  assert.deepEqual(normalizeWithdrawalRequest(request()), request());
});

test("supports both DE and EN and Unicode names", () => {
  assert.equal(normalizeWithdrawalRequest(request({
    locale: "en", name: "  José Müller  ",
  })).name, "José Müller");
  assert.equal(normalizeWithdrawalRequest(request({locale: "en"})).locale, "en");
});

test("normalizes whitespace, line endings and IDN email domains", () => {
  const value = normalizeWithdrawalRequest(request({
    contract: " Testvertrag\r\nZweite Zeile ",
    email: " User+test@BÜCHER.example ",
  }));
  assert.equal(value.contract, "Testvertrag\nZweite Zeile");
  assert.equal(value.email, "User+test@xn--bcher-kva.example");
});

test("preserves case of the email local part", () => {
  assert.equal(normalizeWithdrawalRequest(request({
    email: "Example@EXAMPLE.test",
  })).email, "Example@example.test");
});

test("requires explicit final confirmation", () => {
  for (const confirmed of [false, null, "true", 1]) {
    assert.throws(() => normalizeWithdrawalRequest(request({confirmed})),
        {code: "invalid-request", field: "confirmed"});
  }
});

test("rejects malformed or unknown fields including payment and account data", () => {
  for (const input of [
    null, [], {}, request({uid: "uid"}), request({cardNumber: "123"}),
    request({reason: "irrelevant"}), request({receivedAt}),
  ]) {
    assert.throws(() => normalizeWithdrawalRequest(input),
        {code: "invalid-request"});
  }
});

test("rejects invalid IDs and unsupported locales", () => {
  assert.throws(() => normalizeWithdrawalRequest(request({requestId: "../x"})),
      {field: "requestId"});
  assert.throws(() => normalizeWithdrawalRequest(request({locale: "fr"})),
      {field: "locale"});
});

test("requires only meaningful name, contract and email", () => {
  for (const field of ["name", "contract", "email"]) {
    assert.throws(() => normalizeWithdrawalRequest(request({[field]: "  "})),
        {field});
  }
});

test("rejects overlong or control-character input", () => {
  for (const changes of [
    {name: "a".repeat(161)}, {contract: "a".repeat(601)},
    {name: "Name\r\nBcc: other@example.test"}, {contract: "x\u0000y"},
    {name: "x\u202ey"},
  ]) {
    assert.throws(() => normalizeWithdrawalRequest(request(changes)),
        {code: "invalid-request"});
  }
});

test("rejects malformed mailboxes and header injection", () => {
  for (const email of [
    "a", "a@localhost", "a..b@example.test", "a@example.test,b@example.test",
    "a@example.test\r\nBcc: b@example.test", "a@-example.test",
    "a@example.test/path", "a@example.test?x", "a@ex%61mple.test",
    "a".repeat(65) + "@example.test", "a@b@example.test",
  ]) {
    assert.throws(() => normalizeWithdrawalRequest(request({email})),
        {field: "email"});
  }
});

test("fingerprint distinguishes changed declaration but not normalized formatting", () => {
  const original = normalizeWithdrawalRequest(request());
  const equivalent = normalizeWithdrawalRequest(request({
    name: " Testperson ", email: "example@EXAMPLE.test",
  }));
  assert.equal(requestFingerprint(original), requestFingerprint(equivalent));
  assert.notEqual(requestFingerprint(original), requestFingerprint(
      normalizeWithdrawalRequest(request({contract: "Different contract"}))));
});

test("durably accepted record receives server time and pending delivery states", async () => {
  const f = fixture();
  const result = await acceptWithdrawal(request(), {repository: f.repository, clock});
  assert.equal(result.receivedAt, receivedAt);
  assert.equal(result.id, requestId);
  assert.equal(result.customerConfirmation, "pending");
  assert.equal(result.supportNotification, "pending");
  assert.equal(result.declaration, "withdraw-direct-filalog-contract");
  assert.equal(f.writes, 1);
  assert.equal(Object.hasOwn(result, "uid"), false);
  assert.deepEqual(f.records.get(result.id), result);
});

test("invalid inputs never reach repository", async () => {
  const f = fixture();
  await assert.rejects(acceptWithdrawal(request({confirmed: false}),
      {repository: f.repository, clock}), {field: "confirmed"});
  assert.equal(f.reads, 0);
});

test("retry preserves original receipt timestamp and existing delivery states", async () => {
  const f = fixture();
  const original = await acceptWithdrawal(request(), {repository: f.repository, clock});
  f.records.get(requestId).customerConfirmation = "sent";
  const repeat = await acceptWithdrawal(request(), {
    repository: f.repository, clock: () => new Date("2026-12-19T12:00:00Z"),
  });
  assert.equal(repeat.receivedAt, original.receivedAt);
  assert.equal(repeat.customerConfirmation, "sent");
  assert.equal(f.writes, 1);
});

test("same ID with conflicting contents cannot overwrite the original", async () => {
  const f = fixture();
  const original = await acceptWithdrawal(request(), {repository: f.repository, clock});
  await assert.rejects(acceptWithdrawal(request({contract: "Other"}),
      {repository: f.repository, clock}), {code: "request-conflict"});
  assert.equal(f.writes, 1);
  assert.deepEqual(f.records.get(requestId), original);
});

test("concurrent identical submissions share one receipt in the atomic fake", async () => {
  const f = fixture();
  const results = await Promise.all(Array.from({length: 10}, () =>
    acceptWithdrawal(request(), {repository: f.repository, clock})));
  assert.equal(f.writes, 1);
  assert.ok(results.every((result) => result.receivedAt === receivedAt));
});

test("persistence failure does not report a receipt", async () => {
  const repository = {createOrRead: async () => { throw new Error("storage-failed"); }};
  await assert.rejects(acceptWithdrawal(request(), {repository, clock}), /storage-failed/);
});

test("invalid clock or repository response does not report acceptance", async () => {
  const f = fixture();
  await assert.rejects(acceptWithdrawal(request(), {
    repository: f.repository, clock: () => new Date(NaN),
  }), /invalid-server-clock/);
  assert.equal(f.writes, 0);
  await assert.rejects(acceptWithdrawal(request(), {
    repository: {createOrRead: async () => null}, clock,
  }), /invalid-repository-result/);
});

test("DE customer email includes original declaration, ID, date and time", async () => {
  const f = fixture();
  const record = await acceptWithdrawal(request(), {repository: f.repository, clock});
  const {customer} = buildWithdrawalMessages(record);
  assert.equal(customer.from, "support@filalog.de");
  assert.equal(customer.replyTo, "support@filalog.de");
  assert.equal(customer.to, record.email);
  for (const value of [
    requestId, receivedAt, record.name, record.email, record.contract,
    "Hiermit widerrufe ich", "nicht die abschließende rechtliche Prüfung",
  ]) assert.ok(customer.text.includes(value), value);
  assert.equal(Object.hasOwn(customer, "html"), false);
});

test("EN customer email is localized and support stays on the existing mailbox", async () => {
  const f = fixture();
  const record = await acceptWithdrawal(request({locale: "en"}),
      {repository: f.repository, clock});
  const {customer, support} = buildWithdrawalMessages(record);
  assert.ok(customer.subject.includes("Confirmation of receipt"));
  assert.ok(customer.text.includes("I hereby withdraw"));
  assert.ok(customer.text.includes(receivedAt));
  assert.ok(customer.text.includes("not a final legal assessment or a refund"));
  assert.equal(support.to, "support@filalog.de");
  assert.equal(support.from, "support@filalog.de");
  assert.ok(support.text.includes("keine automatische Kündigung"));
});

test("user fields never become message headers or HTML", async () => {
  const f = fixture();
  const record = await acceptWithdrawal(request({
    name: "Subject: arbitrary",
    contract: "A contract\nBcc: third@example.test\n<script>test</script>",
  }), {repository: f.repository, clock});
  const messages = buildWithdrawalMessages(record);
  for (const message of Object.values(messages)) {
    assert.ok(!message.subject.includes("arbitrary"));
    assert.deepEqual(Object.keys(message).sort(),
        ["from", "replyTo", "subject", "text", "to"].sort());
    assert.match(message.text, /  Bcc: third@example.test/);
  }
  assert.throws(() => buildWithdrawalMessages({locale: "de"}), /invalid-accepted-record/);
});
