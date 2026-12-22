"use strict";

// Local integration harness only. Never import/export this in index.js.
// No SMTP credentials, production SDK initialization, external mail, real
// contract mutation, account deletion, or Hosting rewrite.
const {TextDecoder} = require("node:util");
const {createPreviewServer} = require("../../tools/filalog_emulator/withdrawal_form_preview");
const {createPublicWithdrawalEndpoint} = require("./public_endpoint");
const {MAX_BODY_BYTES, WITHDRAWAL_PATH} = require("./http_handler");
const {normalizeWithdrawalRequest} = require("./request");
const {STATUS} = require("./delivery_state");
const {buildWithdrawalMessages} = require("./messages");

const PROJECT_ID = "demo-filalog-deletion";
const HOST = "127.0.0.1";
const SCENARIOS = new Set(["accepted", "pending", "uncertain", "retry"]);
const TEST_RATE_KEY = Buffer.alloc(32, 0x4a);

function assertEmulatorEnvironment(env = process.env) {
  if (env.GCLOUD_PROJECT !== PROJECT_ID ||
      env.FIRESTORE_EMULATOR_HOST !== "127.0.0.1:8080" ||
      env.FIREBASE_AUTH_EMULATOR_HOST !== "127.0.0.1:9099") {
    throw new Error("withdrawal-emulator-safety-stop");
  }
}

function previewOrigin(origin) {
  const url = new URL(origin);
  if (url.origin !== origin || !(
    (url.protocol === "http:" && url.hostname === HOST && url.port) ||
    (url.protocol === "https:" && url.hostname.endsWith(".cloudworkstations.dev") && !url.port)
  )) throw new Error("invalid-emulator-preview-origin");
  return origin;
}

function reply(res, status, body) {
  res.statusCode = status;
  res.setHeader("Content-Type", "application/json; charset=utf-8");
  res.setHeader("Cache-Control", "private, no-store, max-age=0");
  res.setHeader("X-Content-Type-Options", "nosniff");
  res.setHeader("Referrer-Policy", "no-referrer");
  res.end(JSON.stringify(body));
}

function reject(res, status, code, field) {
  reply(res, status, {status:"unconfirmed", code, ...(field ? {field} : {})});
}

/**
 * Bridge the actual Node HTTP request to the same interface used by the
 * Firebase/Express controller. Limit body size before buffering. The only
 * extra intake rule is test-domain isolation. Original raw bytes and headers
 * otherwise go unchanged to the real controller.
 */
function createEmulatorHttpBridge(endpoint) {
  if (typeof endpoint !== "function") throw new Error("invalid-emulator-endpoint");
  return async function bridge(req, res) {
    try {
      const url = new URL(req.url, "http://127.0.0.1");
      const chunks = [];
      let bytes = 0;
      if (req.method === "POST" && url.pathname === WITHDRAWAL_PATH && !url.search) {
        const length = req.headers["content-length"];
        if (typeof length === "string" && Number(length) > MAX_BODY_BYTES) {
          req.resume();
          return reject(res, 413, "body-too-large");
        }
        // Avoid destroying the connection on a chunked over-limit request;
        // the HTTP response still needs to reach the client.
        for await (const chunk of req.iterator({destroyOnReturn:false})) {
          bytes += chunk.length;
          if (bytes > MAX_BODY_BYTES) {
            req.resume();
            return reject(res, 413, "body-too-large");
          }
          chunks.push(chunk);
        }
      } else {
        req.resume();
      }
      const rawBody = Buffer.concat(chunks);
      if (req.method === "POST" && url.pathname === WITHDRAWAL_PATH && !url.search) {
        let input;
        try {
          input = normalizeWithdrawalRequest(JSON.parse(new TextDecoder("utf-8", {fatal:true}).decode(rawBody)));
        } catch { /* Let the controller return its own validation response. */ }
        if (input && !input.email.toLowerCase().endsWith("@example.test")) {
          return reject(res, 400, "invalid-request", "email");
        }
      }
      const request = {
        method:req.method, path:url.pathname, originalUrl:req.url, url:req.url, rawBody,
        get(name) { return req.headers[name.toLowerCase()]; },
      };
      const response = {
        set(name, value) { res.setHeader(name, value); return this; },
        status(code) { res.statusCode = code; return this; },
        json(body) { reply(res, res.statusCode, body); return this; },
      };
      await endpoint(request, response);
      if (!res.writableEnded) reject(res, 503, "temporarily-unavailable");
    } catch {
      if (!res.headersSent) reject(res, 503, "temporarily-unavailable");
      else res.end();
    }
  };
}

// Pure simulated transport. It builds the actual two messages from the
// accepted record, but never imports Nodemailer or opens any connection.
function createSimulatedTransport(scenario) {
  if (!SCENARIOS.has(scenario)) throw new Error("invalid-emulator-scenario");
  return {async send(record, kind) {
    if (!record.email.toLowerCase().endsWith("@example.test")) throw new Error("non-fixture-email");
    const messages = buildWithdrawalMessages(record);
    if (!Object.hasOwn(messages, kind) || !messages[kind].text.includes(record.id)) {
      throw new Error("invalid-emulator-message");
    }
    if (kind === "customer") {
      if (scenario === "uncertain") return {status:STATUS.uncertain, code:"smtp-ambiguous"};
      if (scenario === "pending" || (scenario === "retry" && (record.delivery?.customer?.attempts ?? 0) === 0)) {
        return {status:STATUS.retryable, code:"smtp-temporary-rejection"};
      }
    }
    return {status:STATUS.accepted, code:"smtp-accepted"};
  }};
}

function createEmulatorPreview({firestore, origin, scenario = "accepted", clock = Date.now}) {
  assertEmulatorEnvironment();
  const allowedOrigin = previewOrigin(origin);
  const transport = createSimulatedTransport(scenario);
  const endpoint = createPublicWithdrawalEndpoint({
    firestore, rateKey:TEST_RATE_KEY, transport, clock, origins:[allowedOrigin],
  });
  return createPreviewServer({scenario:"accepted", emulatorEndpoint:createEmulatorHttpBridge(endpoint)});
}

async function main() {
  // Before loading the Admin SDK, before network or initialization.
  assertEmulatorEnvironment();
  const args = process.argv.slice(2);
  if (args.some((arg) => !/^--(?:port|origin|scenario)=/.test(arg))) throw new Error("invalid-preview-argument");
  const option = (name, fallback) => {
    const values = args.filter((arg) => arg.startsWith("--" + name + "="));
    if (values.length > 1) throw new Error("duplicate-preview-argument");
    return values.length ? values[0].slice(name.length + 3) : fallback;
  };
  const port = Number(option("port", "5174"));
  if (!Number.isInteger(port) || port < 1024 || port > 65535) throw new Error("invalid-preview-port");
  const origin = previewOrigin(option("origin", `http://${HOST}:${port}`));
  const scenario = option("scenario", "accepted");
  if (!SCENARIOS.has(scenario)) throw new Error("invalid-emulator-scenario");

  const {initializeApp, deleteApp} = require("firebase-admin/app");
  const {getFirestore} = require("firebase-admin/firestore");
  const app = initializeApp({projectId:PROJECT_ID}, "withdrawal-form-e2e-preview");
  let server;
  try {
    const firestore = getFirestore(app);
    // Verify that the demo Firestore emulator responds before opening the UI.
    await firestore.collection("withdrawalRequests").limit(1).get();
    server = createEmulatorPreview({firestore, origin, scenario});
    await new Promise((resolve, reject) => {
      server.once("error", reject);
      server.listen(port, HOST, resolve);
    });
    console.log(`TEST ONLY: http://${HOST}:${port}/withdrawal/form/ (${scenario}, Firestore emulator)`);
    console.log("Only invented details and @example.test addresses. No actual emails or contract actions.");
    const stop = () => {
      server.close(() => {
        deleteApp(app).then(() => process.exit(0), () => process.exit(1));
      });
      server.closeIdleConnections();
    };
    process.once("SIGINT", stop);
    process.once("SIGTERM", stop);
  } catch (error) {
    if (server?.listening) server.close();
    await deleteApp(app);
    throw error;
  }
}

if (require.main === module) {
  main().catch(() => {
    console.error("Withdrawal emulator preview could not start. Check the demo emulator and the preview arguments.");
    process.exitCode = 1;
  });
}

module.exports = {assertEmulatorEnvironment, previewOrigin, createEmulatorHttpBridge,
  createSimulatedTransport, createEmulatorPreview};
