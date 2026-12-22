"use strict";

// Local, disposable UI preview. No Firebase, STRATO, external network call,
// credential, real contract action or production route is configured here.
const http = require("node:http");
const fs = require("node:fs/promises");
const path = require("node:path");
const {normalizeWithdrawalRequest, requestFingerprint} = require("../../functions/withdrawal/request");
const ROOT = path.resolve(__dirname, "../../web/withdrawal/form");
const FORM_PATH = "/withdrawal/form/";
const FILES = new Map([
  ["index.html", "text/html; charset=utf-8"], ["form.css", "text/css; charset=utf-8"],
  ["config.mjs", "text/javascript; charset=utf-8"], ["copy.mjs", "text/javascript; charset=utf-8"],
  ["model.mjs", "text/javascript; charset=utf-8"], ["client.mjs", "text/javascript; charset=utf-8"],
  ["form.mjs", "text/javascript; charset=utf-8"],
]);
const MODES = new Set(["accepted", "pending", "uncertain", "retry", "disabled"]);
const MAX_RECORDS = 50;

function reply(res, code, body, type = "application/json; charset=utf-8", extraHeaders = {}) {
  res.writeHead(code, {"Content-Type": type, "Cache-Control": "no-store", "X-Content-Type-Options": "nosniff",
    "Referrer-Policy": "no-referrer", ...extraHeaders});
  res.end(body);
}
function json(res, status, value, headers) { reply(res, status, JSON.stringify(value), undefined, headers); }
function bad(res, status, code, field) {
  json(res, status, {status: "unconfirmed", code, ...(field ? {field} : {})});
}

function createPreviewServer({scenario = "accepted", emulatorEndpoint} = {}) {
  if (!MODES.has(scenario) || (emulatorEndpoint !== undefined &&
      (scenario === "disabled" || typeof emulatorEndpoint !== "function"))) throw new Error("invalid-preview-scenario");
  // Only short-lived receipt fixtures and fingerprints. No original text or
  // address is retained. The whole map disappears when the process stops.
  const receipts = new Map();
  return http.createServer(async (req, res) => {
    try {
      const url = new URL(req.url, "http://localhost");
      if (req.method === "GET" && (url.pathname === "/" || url.pathname === "/withdrawal/form")) {
        return reply(res, 302, "", "text/plain", {Location: FORM_PATH});
      }
      if (req.method === "GET" && url.pathname.startsWith(FORM_PATH)) {
        const name = url.pathname.slice(FORM_PATH.length) || "index.html";
        if (!FILES.has(name)) return reply(res, 404, "Not found", "text/plain");
        if (name === "config.mjs" && scenario !== "disabled") {
          return reply(res, 200, 'export const mode = "preview";\n', FILES.get(name));
        }
        return reply(res, 200, await fs.readFile(path.join(ROOT, name)), FILES.get(name));
      }
      // Legal-page links in the disposable test environment never go to live
      // providers. The existing public static pages can be tested separately.
      if (req.method === "GET" && ["/withdrawal/", "/privacy/"].includes(url.pathname)) {
        return reply(res, 200, '<!doctype html><meta charset="utf-8"><p>TESTUMGEBUNG / TEST ENVIRONMENT</p><p><a href="/withdrawal/form/">Zur Testvorschau / Back to preview</a></p>', "text/html; charset=utf-8");
      }
      // Only a separately guarded local runner may supply the actual backend
      // endpoint. The original CLI always uses the in-memory simulation.
      if (emulatorEndpoint && url.pathname === "/api/withdrawal") {
        return await emulatorEndpoint(req, res);
      }
      if (req.method !== "POST" || url.pathname !== "/api/withdrawal" || url.search || scenario === "disabled") {
        return bad(res, 404, "not-found");
      }
      if (!/^application\/json(?:\s*;|$)/i.test(req.headers["content-type"] || "")) return bad(res, 415, "unsupported-content-type");
      let bytes = 0;
      const chunks = [];
      for await (const chunk of req) {
        bytes += chunk.length;
        if (bytes > 16 * 1024) return bad(res, 413, "body-too-large");
        chunks.push(chunk);
      }
      let input;
      try { input = normalizeWithdrawalRequest(JSON.parse(Buffer.concat(chunks).toString("utf8"))); }
      catch (error) { return bad(res, 400, "invalid-request", error.field); }
      // Encourage fictional data and reject real email domains explicitly.
      if (!input.email.toLowerCase().endsWith("@example.test")) return bad(res, 400, "invalid-request", "email");
      const fingerprint = requestFingerprint(input);
      let record = receipts.get(input.requestId);
      if (record && record.fingerprint !== fingerprint) return bad(res, 409, "request-conflict");
      if (!record) {
        if (receipts.size >= MAX_RECORDS) return json(res, 429, {status: "unconfirmed", code: "rate-limited"}, {"Retry-After": "60"});
        record = {fingerprint, receivedAt: new Date().toISOString(), tries: 0};
        receipts.set(input.requestId, record);
      }
      record.tries++;
      if (scenario === "retry" && record.tries === 1) return bad(res, 503, "temporarily-unavailable");
      const confirmation = scenario === "pending" ? "pending" : scenario === "uncertain" ? "not-confirmed" : "smtp-accepted";
      return json(res, 200, {status: "accepted", requestId: input.requestId, receivedAt: record.receivedAt, confirmation});
    } catch { if (!res.headersSent) bad(res, 503, "temporarily-unavailable"); else res.end(); }
  });
}

if (require.main === module) {
  const portArg = process.argv.find((arg) => arg.startsWith("--port="));
  const scenarioArg = process.argv.find((arg) => arg.startsWith("--scenario="));
  const port = portArg ? Number(portArg.slice(7)) : 5174;
  const scenario = scenarioArg ? scenarioArg.slice(11) : "accepted";
  if (!Number.isInteger(port) || port < 1024 || port > 65535) throw new Error("invalid-preview-port");
  const server = createPreviewServer({scenario});
  server.listen(port, "127.0.0.1", () => {
    console.log(`TEST ONLY: http://127.0.0.1:${port}${FORM_PATH} (${scenario})`);
    console.log("Use fictional details and a test address such as test@example.test. Ctrl-C stops the preview.");
  });
}
module.exports = {createPreviewServer};
