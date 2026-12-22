"use strict";

const assert = require("node:assert/strict");
const {randomUUID} = require("node:crypto");
const {test} = require("node:test");
const {acceptWithdrawal} = require("./intake");
const {WithdrawalError} = require("./request");
const {STATUS} = require("./delivery_state");
const {
  WITHDRAWAL_PATH, MAX_BODY_BYTES, PRODUCTION_ORIGINS, createWithdrawalHttpHandler,
} = require("./http_handler");
const {createWithdrawalAdmission} = require("./admission");
const {createDirectWithdrawalEndpoint} = require("./endpoint");

const start = "2026-12-18T10:00:00.000Z";
const declaration = (changes = {}) => ({
  requestId: randomUUID(), name: "Testperson",
  contract: "Direktes, kostenloses FilaLog-Konto",
  email: "example@example.test", locale: "de", confirmed: true, ...changes,
});

function request(input, changes = {}) {
  const headers = {
    "content-type": "application/json; charset=utf-8",
    origin: "https://filalog.de",
    ...changes.headers,
  };
  return {
    method: "POST",
    path: WITHDRAWAL_PATH,
    originalUrl: WITHDRAWAL_PATH,
    url: WITHDRAWAL_PATH,
    rawBody: Buffer.from(JSON.stringify(input)),
    ...changes,
    get(name) { return headers[name.toLowerCase()]; },
  };
}

function response() {
  const result = {headers: {}, statusCode: null, body: null};
  return {
    result,
    set(name, value) { result.headers[name.toLowerCase()] = value; return this; },
    status(code) { result.statusCode = code; return this; },
    json(body) {
      assert.equal(result.body, null, "exactly one response");
      result.body = body;
      return this;
    },
  };
}

async function invoke(handler, req) {
  const res = response();
  await handler(req, res);
  assert.notEqual(res.result.statusCode, null);
  assert.notEqual(res.result.body, null);
  return res.result;
}

function fixture(options = {}) {
  const records = new Map();
  let intakes = 0;
  let dispatches = 0;
  const handler = createWithdrawalHttpHandler({
    async accept(input) {
      intakes += 1;
      return acceptWithdrawal(input, {
        repository: {
          async createOrRead(record) {
            if (!records.has(record.id)) records.set(record.id, structuredClone(record));
            return structuredClone(records.get(record.id));
          },
        },
        clock: () => new Date(start),
      });
    },
    async dispatch() {
      dispatches += 1;
      return {customerConfirmation: STATUS.accepted, supportNotification: STATUS.accepted};
    },
    ...options,
  });
  return {handler, records, get intakes() { return intakes; },
    get dispatches() { return dispatches; }};
}

test("POST returns durable receipt and separate SMTP acceptance without personal fields", async () => {
  const f = fixture();
  const input = declaration();
  const result = await invoke(f.handler, request(input));
  assert.equal(result.statusCode, 200);
  assert.deepEqual(result.body, {
    status: "accepted", requestId: input.requestId, receivedAt: start,
    confirmation: "smtp-accepted",
  });
  assert.equal(f.intakes, 1);
  assert.equal(f.dispatches, 1);
  assert.equal(result.headers["cache-control"], "private, no-store, max-age=0");
  assert.equal(result.headers["x-content-type-options"], "nosniff");
  assert.equal(result.headers["referrer-policy"], "no-referrer");
  assert.equal(Object.hasOwn(result.headers, "access-control-allow-origin"), false);
  assert.ok(!JSON.stringify(result.body).includes(input.email));
});

test("customer mail failure after durable intake is still an accepted declaration", async () => {
  const f = fixture({
    dispatch: async () => { throw new Error("private smtp error"); },
  });
  const result = await invoke(f.handler, request(declaration()));
  assert.equal(result.statusCode, 200);
  assert.equal(result.body.status, "accepted");
  assert.equal(result.body.confirmation, "not-confirmed");
  assert.ok(!JSON.stringify(result).includes("private smtp error"));
  assert.equal(f.records.size, 1);
});

test("definite temporary delivery failure reports pending rather than sent", async () => {
  const f = fixture({dispatch: async () => ({
    customerConfirmation: STATUS.retryable,
    supportNotification: STATUS.accepted,
  })});
  const result = await invoke(f.handler, request(declaration()));
  assert.equal(result.body.status, "accepted");
  assert.equal(result.body.confirmation, "pending");
});

test("uncertain delivery does not claim confirmation has been sent", async () => {
  const f = fixture({dispatch: async () => ({customerConfirmation: STATUS.uncertain})});
  const result = await invoke(f.handler, request(declaration()));
  assert.equal(result.body.confirmation, "not-confirmed");
});

test("repeated request returns original timestamp and skips already persisted mail states", async () => {
  const f = fixture();
  const input = declaration();
  const first = await invoke(f.handler, request(input));
  const stored = f.records.get(input.requestId);
  stored.customerConfirmation = STATUS.accepted;
  stored.supportNotification = STATUS.accepted;
  const repeat = await invoke(f.handler, request(input));
  assert.deepEqual(repeat.body, first.body);
  assert.equal(f.dispatches, 1);
});

test("conflicting duplicate UUID returns 409 and never dispatches that conflict", async () => {
  const f = fixture();
  const input = declaration();
  await invoke(f.handler, request(input));
  const result = await invoke(f.handler, request({...input, contract: "Andere Leistung"}));
  assert.equal(result.statusCode, 409);
  assert.deepEqual(result.body, {status: "unconfirmed", code: "request-conflict"});
  assert.equal(f.dispatches, 1);
  assert.equal(f.records.get(input.requestId).contract, input.contract);
});

test("uncertain Firestore failure reports no receipt and permits same-ID retry", async () => {
  const f = fixture({accept: async () => { throw new Error("private database data"); }});
  const result = await invoke(f.handler, request(declaration()));
  assert.equal(result.statusCode, 503);
  assert.deepEqual(result.body, {status: "unconfirmed", code: "temporarily-unavailable"});
  assert.equal(result.headers["retry-after"], "5");
  assert.equal(f.dispatches, 0);
});

test("rate limit returns 429 without asserting historical non-receipt", async () => {
  const f = fixture({accept: async () => { throw new WithdrawalError("rate-limited"); }});
  const result = await invoke(f.handler, request(declaration()));
  assert.equal(result.statusCode, 429);
  assert.deepEqual(result.body, {status: "unconfirmed", code: "rate-limited"});
  assert.ok(result.headers["retry-after"]);
  assert.equal(f.dispatches, 0);
});

test("malformed acceptance result cannot produce a receipt or a mail send", async () => {
  const f = fixture({accept: async () => ({id: randomUUID(), receivedAt: start})});
  const result = await invoke(f.handler, request(declaration()));
  assert.equal(result.statusCode, 503);
  assert.equal(f.dispatches, 0);
});

test("wrong declaration under same request ID is not treated as an accepted receipt", async () => {
  const f = fixture({accept: async (input) => acceptWithdrawal(
      {...input, email: "other@example.test"},
      {repository: {createOrRead: async (record) => record}, clock: () => new Date(start)},
  )});
  const result = await invoke(f.handler, request(declaration()));
  assert.equal(result.statusCode, 503);
  assert.equal(f.dispatches, 0);
});

test("GET, HEAD, PUT, DELETE and OPTIONS never reach the intake service", async () => {
  const f = fixture();
  for (const method of ["GET", "HEAD", "PUT", "DELETE", "OPTIONS"]) {
    const result = await invoke(f.handler, request(declaration(), {method}));
    assert.equal(result.statusCode, 405);
    assert.equal(result.headers.allow, "POST");
  }
  assert.equal(f.intakes, 0);
});

test("wrong paths and query strings do not reach the intake service", async () => {
  const f = fixture();
  for (const changes of [{path: "/"}, {path: "/api/withdrawal/extra"},
    {originalUrl: WITHDRAWAL_PATH + "?secret=example"},
    {url: WITHDRAWAL_PATH + "?x=y"}]) {
    const result = await invoke(f.handler, request(declaration(), changes));
    assert.equal(result.statusCode, 404);
    assert.ok(!JSON.stringify(result.body).includes("example"));
  }
  assert.equal(f.intakes, 0);
});

test("cross-origin browser requests are rejected but known origins work", async () => {
  const f = fixture();
  for (const origin of ["https://evil.example", "https://filalog.de.evil.example", "null"]) {
    const result = await invoke(f.handler, request(declaration(), {headers: {origin}}));
    assert.equal(result.statusCode, 403);
  }
  assert.equal(f.intakes, 0);
  for (const origin of PRODUCTION_ORIGINS) {
    const result = await invoke(f.handler, request(declaration(), {headers: {origin}}));
    assert.equal(result.statusCode, 200);
  }
});

test("cross-site Fetch Metadata is rejected and absent Origin does not require login", async () => {
  const f = fixture();
  const bad = await invoke(f.handler, request(declaration(), {
    headers: {"sec-fetch-site": "cross-site"},
  }));
  assert.equal(bad.statusCode, 403);
  const good = await invoke(f.handler, request(declaration(), {headers: {origin: undefined}}));
  assert.equal(good.statusCode, 200);
});

test("only uncompressed JSON with UTF-8 media type is accepted", async () => {
  const f = fixture();
  for (const headers of [
    {"content-type": "text/plain"},
    {"content-type": "application/x-www-form-urlencoded"},
    {"content-type": "application/json; charset=iso-8859-1"},
    {"content-type": undefined},
    {"content-encoding": "gzip"},
  ]) {
    assert.equal((await invoke(f.handler, request(declaration(), {headers}))).statusCode, 415);
  }
  assert.equal(f.intakes, 0);
});

test("oversized raw bodies and oversized declared content lengths stop before Firestore", async () => {
  const f = fixture();
  const rawBody = Buffer.alloc(MAX_BODY_BYTES + 1, 0x20);
  assert.equal((await invoke(f.handler, request(declaration(), {rawBody}))).statusCode, 413);
  assert.equal((await invoke(f.handler, request(declaration(), {
    headers: {"content-length": String(MAX_BODY_BYTES + 1)},
  }))).statusCode, 413);
  assert.equal((await invoke(f.handler, request(declaration(), {
    headers: {"content-length": "-1"},
  }))).statusCode, 400);
  assert.equal(f.intakes, 0);
});

test("malformed JSON, missing raw body and invalid UTF-8 stop before intake", async () => {
  const f = fixture();
  for (const rawBody of [Buffer.from("{"), undefined, Buffer.from([0xc3, 0x28])]) {
    const result = await invoke(f.handler, request(declaration(), {rawBody}));
    assert.equal(result.statusCode, 400);
    assert.equal(result.body.code, "invalid-json");
  }
  assert.equal(f.intakes, 0);
});

test("pre-parsed body cannot override the raw submission", async () => {
  const f = fixture();
  const input = declaration();
  const result = await invoke(f.handler, request(input, {body: {email: "other@example.test"}}));
  assert.equal(result.statusCode, 200);
  assert.equal(f.records.get(input.requestId).email, input.email);
});

test("validation returns only allowed field codes and does not access storage", async () => {
  const f = fixture();
  const result = await invoke(f.handler, request(declaration({confirmed: false})));
  assert.equal(result.statusCode, 400);
  assert.deepEqual(result.body, {status: "unconfirmed", code: "invalid-request", field: "confirmed"});
  const extra = await invoke(f.handler, request(declaration({sourceAddress: "192.0.2.1"})));
  assert.deepEqual(extra.body, {status: "unconfirmed", code: "invalid-request"});
  assert.equal(f.intakes, 0);
});

test("local admission protects persistence and sends Retry-After on exhaustion", async () => {
  const admission = {acquire: () => ({allowed: false, retryAfter: 5})};
  const f = fixture({admission});
  const result = await invoke(f.handler, request(declaration()));
  assert.equal(result.statusCode, 429);
  assert.deepEqual(result.body, {status: "unconfirmed", code: "temporarily-busy"});
  assert.equal(result.headers["retry-after"], "5");
  assert.equal(f.intakes, 0);
});

test("concurrency admission slots are released after a failed or successful request", async () => {
  const admission = createWithdrawalAdmission({burst: 10, perMinute: 10, maxInFlight: 1});
  let unblock;
  const hold = new Promise((resolve) => { unblock = resolve; });
  let calls = 0;
  const f = fixture({
    admission,
    accept: async (input) => {
      if (++calls === 1) {
        await hold;
        throw new Error("storage-failure");
      }
      return acceptWithdrawal(input, {
        repository: {createOrRead: async (record) => record}, clock: () => new Date(start),
      });
    },
  });
  const first = invoke(f.handler, request(declaration()));
  const busy = await invoke(f.handler, request(declaration()));
  assert.equal(busy.statusCode, 429);
  unblock();
  assert.equal((await first).statusCode, 503);
  assert.equal((await invoke(f.handler, request(declaration()))).statusCode, 200);
  assert.equal((await invoke(f.handler, request(declaration()))).statusCode, 200);
});

test("token budget refills on monotonic time and cannot be bypassed by double release", () => {
  let now = 100;
  const admission = createWithdrawalAdmission({
    clock: () => now, burst: 2, perMinute: 2, maxInFlight: 1,
  });
  const first = admission.acquire();
  assert.equal(first.allowed, true);
  assert.equal(admission.acquire().allowed, false);
  first.release();
  first.release();
  const second = admission.acquire();
  second.release();
  assert.equal(admission.acquire().allowed, false);
  now = 0; // A backwards clock creates no new budget.
  assert.equal(admission.acquire().allowed, false);
  now = 30100;
  assert.equal(admission.acquire().allowed, true);
});

test("endpoint without a verified source refuses acceptance without any Firestore transaction", async () => {
  let transactions = 0;
  const firestore = {
    collection: () => ({doc: () => ({})}),
    runTransaction() { transactions += 1; throw new Error("unexpected transaction"); },
  };
  const handler = createDirectWithdrawalEndpoint({
    firestore, rateKey: Buffer.alloc(32, 0x42),
    transport: {send: async () => { throw new Error("unexpected transport"); }},
    getTrustedSource: () => undefined,
  });
  const result = await invoke(handler, request(declaration(), {
    headers: {"x-forwarded-for": "192.0.2.1"},
    body: {sourceAddress: "192.0.2.1"},
  }));
  assert.equal(result.statusCode, 503);
  assert.equal(result.body.status, "unconfirmed");
  assert.equal(transactions, 0);
});

test("endpoint rejects missing configuration and invalid IPs before storage", async () => {
  let transactions = 0;
  const firestore = {
    collection: () => ({doc: () => ({})}),
    runTransaction() { transactions += 1; throw new Error("unexpected"); },
  };
  const transport = {send: async () => { throw new Error("unexpected"); }};
  assert.throws(() => createDirectWithdrawalEndpoint({firestore, transport,
    rateKey: "bad", getTrustedSource: () => "192.0.2.1"}), /invalid-withdrawal-endpoint/);
  const handler = createDirectWithdrawalEndpoint({
    firestore, transport, rateKey: Buffer.alloc(32, 1), getTrustedSource: () => "not an IP",
  });
  assert.equal((await invoke(handler, request(declaration()))).statusCode, 503);
  assert.equal(transactions, 0);
});
