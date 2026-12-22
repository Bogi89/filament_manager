"use strict";

// Prepared production binding. NOT registered in functions/index.js.
// Importing this module never initializes Firebase, reads a secret or
// creates an SMTP transport. Release authorization is still required.
const {createPublicWithdrawalEndpoint} = require("./public_endpoint");
const {createStratoWithdrawalTransport} = require("./strato_transport");
const {WITHDRAWAL_PATH} = require("./http_handler");

const PROJECT_ID = "filament-manager-7d123";
const FUNCTION_ID = "submitDirectWithdrawal";
const REGION = "europe-west1";
const PARAMETERS = Object.freeze({
  enabled: "FILALOG_WITHDRAWAL_ENABLED",
  rateKey: "FILALOG_WITHDRAWAL_RATE_KEY",
  smtpPassword: "FILALOG_WITHDRAWAL_SMTP_PASSWORD",
});
const RUNTIME_OPTIONS = Object.freeze({
  region: REGION,
  invoker: "public",
  cors: false,
  memory: "256MiB",
  cpu: 1,
  minInstances: 0,
  maxInstances: 1,
  concurrency: 4,
  timeoutSeconds: 90,
});

function response(res, status, code, retryAfter) {
  res.set("Cache-Control", "private, no-store, max-age=0");
  res.set("X-Content-Type-Options", "nosniff");
  res.set("Referrer-Policy", "no-referrer");
  if (retryAfter !== undefined) res.set("Retry-After", String(retryAfter));
  return res.status(status).json({status: "unconfirmed", code});
}

function assertLiveEnvironment(project, env) {
  // Firebase's built-in projectID parameter is the primary project check.
  // Any explicitly conflicting project or emulator marker is a safety stop.
  if (project !== PROJECT_ID || !env ||
      ["GCLOUD_PROJECT", "GOOGLE_CLOUD_PROJECT"].some((key) => env[key] !== undefined && env[key] !== PROJECT_ID) ||
      ["FUNCTIONS_EMULATOR", "FIRESTORE_EMULATOR_HOST", "FIREBASE_AUTH_EMULATOR_HOST",
        "FIREBASE_EMULATOR_HUB"].some((key) => Boolean(env[key]))) {
    throw new Error("withdrawal-runtime-safety-stop");
  }
}

function parseRateKey(value) {
  if (typeof value !== "string" || !/^[a-fA-F0-9]{64}$/.test(value)) {
    throw new Error("invalid-withdrawal-rate-key");
  }
  const key = Buffer.from(value, "hex");
  // Reject trivial repeated-byte fixture keys. Only a securely generated
  // 32-byte value may be provisioned during an approved release.
  if (new Set(key).size === 1) throw new Error("invalid-withdrawal-rate-key");
  return key;
}

function createRuntimeHandler({enabled, project, rateKey, smtpPassword, getFirestore, createTransport,
  readEnvironment = () => process.env}) {
  if (![enabled, project, rateKey, smtpPassword, getFirestore, createTransport, readEnvironment]
    .every((fn) => typeof fn === "function")) throw new Error("invalid-withdrawal-runtime");
  let endpoint;
  return async function handle(req, res) {
    // Reject non-endpoint requests before parameter/SDK or transport access.
    if (req.path !== WITHDRAWAL_PATH || req.originalUrl?.includes("?") || req.url?.includes("?")) {
      return response(res, 404, "not-found");
    }
    if (req.method !== "POST") {
      res.set("Allow", "POST");
      return response(res, 405, "method-not-allowed");
    }
    try {
      // The gate is checked on every invocation, even after initialization.
      if (enabled() !== true) return response(res, 503, "temporarily-unavailable", 60);
      assertLiveEnvironment(project(), readEnvironment());
      if (!endpoint) {
        const key = parseRateKey(rateKey());
        const password = smtpPassword();
        if (typeof password !== "string" || !password.trim()) {
          throw new Error("invalid-strato-configuration");
        }
        // Synchronous assembly is cached once per instance. In particular,
        // never reset the controller's process admission budget per request.
        const transport = createStratoWithdrawalTransport({createTransport, password});
        endpoint = createPublicWithdrawalEndpoint({firestore: getFirestore(), rateKey: key, transport});
      }
    } catch {
      // No raw exceptions, project config, secret values or PII in responses.
      return response(res, 503, "temporarily-unavailable", 60);
    }
    return endpoint(req, res);
  };
}

/**
 * Construct the future Firebase v2 HTTPS export. SDK dependencies are lazy
 * so unit tests can verify registration and request handling offline.
 * This function has no callers in the live entry point at this checkpoint.
 */
function createWithdrawalFirebaseFunction(deps) {
  const sdk = deps || {
    onRequest: require("firebase-functions/v2/https").onRequest,
    defineBoolean: require("firebase-functions/params").defineBoolean,
    defineSecret: require("firebase-functions/params").defineSecret,
    projectID: require("firebase-functions/params").projectID,
    getFirestore: () => {
      const {getApp} = require("firebase-admin/app");
      const app = getApp();
      // Fail closed rather than use an explicitly different Admin app.
      if (app.options.projectId !== undefined && app.options.projectId !== PROJECT_ID) {
        throw new Error("withdrawal-runtime-safety-stop");
      }
      return require("firebase-admin/firestore").getFirestore(app);
    },
    createTransport: (options) => require("nodemailer").createTransport(options),
  };
  const enabled = sdk.defineBoolean(PARAMETERS.enabled, {default: false});
  const rateKey = sdk.defineSecret(PARAMETERS.rateKey);
  const smtpPassword = sdk.defineSecret(PARAMETERS.smtpPassword);
  const handler = createRuntimeHandler({
    enabled: () => enabled.value(),
    project: () => sdk.projectID.value(),
    rateKey: () => rateKey.value(),
    smtpPassword: () => smtpPassword.value(),
    getFirestore: sdk.getFirestore,
    createTransport: sdk.createTransport,
    readEnvironment: sdk.readEnvironment,
  });
  return sdk.onRequest({...RUNTIME_OPTIONS, secrets: [rateKey, smtpPassword]}, handler);
}

module.exports = {
  PROJECT_ID, FUNCTION_ID, REGION, PARAMETERS, RUNTIME_OPTIONS,
  assertLiveEnvironment, parseRateKey, createRuntimeHandler, createWithdrawalFirebaseFunction,
};
