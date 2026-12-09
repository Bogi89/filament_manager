"use strict";

const projectId = "demo-filalog-deletion";
const env = process.env;
if (env.FUNCTIONS_EMULATOR !== "true" ||
    env.GCLOUD_PROJECT !== projectId ||
    env.FIREBASE_AUTH_EMULATOR_HOST !== "127.0.0.1:9099" ||
    env.FIRESTORE_EMULATOR_HOST !== "127.0.0.1:8080") {
  throw new Error("Unsafe FilaLog emulator environment.");
}
if (env.GOOGLE_CLOUD_PROJECT && env.GOOGLE_CLOUD_PROJECT !== projectId) {
  throw new Error("Unexpected Google Cloud project.");
}
if (env.FIREBASE_CONFIG &&
    JSON.parse(env.FIREBASE_CONFIG).projectId !== projectId) {
  throw new Error("Unexpected Firebase configuration.");
}

const {generateKeyPairSync} = require("node:crypto");
const {initializeApp, cert} = require("firebase-admin/app");
const {setGlobalOptions} = require("firebase-functions/v2");

// Ephemeral, unregistered key: no Google Cloud IAM identity or permissions.
const {privateKey} = generateKeyPairSync("rsa", {
  modulusLength: 2048,
  privateKeyEncoding: {type: "pkcs8", format: "pem"},
  publicKeyEncoding: {type: "spki", format: "pem"},
});
initializeApp({
  projectId,
  credential: cert({
    projectId,
    clientEmail: "emulator-only@example.invalid",
    privateKey,
  }),
});
setGlobalOptions({maxInstances: 10});

const trial = require("./user_trial");
const deletion = require("./account_deletion");
exports.initializeUserTrial = trial.initializeUserTrial;
exports.deleteAccount = deletion.deleteAccount;
exports.getAccountDeletionStatus = deletion.getAccountDeletionStatus;
exports.resumeAccountDeletions = deletion.resumeAccountDeletions;
