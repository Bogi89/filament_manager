"use strict";

const assert = require("node:assert/strict");
const {test} = require("node:test");
const crypto = require("node:crypto");
const {initializeApp, getApps} = require("firebase-admin/app");
const {getAuth} = require("firebase-admin/auth");
const {getFirestore} = require("firebase-admin/firestore");

const projectId = "demo-filalog-deletion";
const projects = [process.env.GCLOUD_PROJECT,
  process.env.GOOGLE_CLOUD_PROJECT].filter(Boolean);
if (!projects.length || projects.some((id) => id !== projectId)) {
  throw new Error("Dedicated demo project required.");
}
for (const name of ["FIRESTORE_EMULATOR_HOST", "FIREBASE_AUTH_EMULATOR_HOST"]) {
  if (!/^(127\.0\.0\.1|localhost):\d+$/.test(process.env[name] || "")) {
    throw new Error(`Local emulator required: ${name}`);
  }
}
if (!getApps().length) initializeApp({projectId});
if (getApps().some((app) => app.options.projectId !== projectId)) {
  throw new Error("Unexpected Firebase project.");
}
const db = getFirestore();
const auth = getAuth();
const {resumePendingDeletions, getAccountDeletionStatus} =
  require("./account_deletion");
const {acquireAccountDeletionLock, updateAccountDeletionStatus,
  assertAccountNotDeleting} = require("./account_deletion_lock");

/**
 * Creates isolated test records and registers cleanup.
 * @param {Object} t Test context.
 * @return {Object} Fixture.
 */
function fixture(t) {
  const uid = `recovery-${crypto.randomUUID()}`;
  const key = crypto.randomBytes(32).toString("base64url");
  const hash = crypto.createHash("sha256").update(key).digest("hex");
  const lock = db.collection("accountDeletionLocks").doc(uid);
  const user = db.collection("users").doc(uid);
  const data = user.collection("appData").doc("main");
  const paddle = db.collection("paddleSubscriptions").doc(uid);
  t.after(async () => {
    await db.recursiveDelete(user);
    await paddle.delete();
    await lock.delete();
    try {
      await auth.deleteUser(uid);
    } catch (error) {
      if (error.code !== "auth/user-not-found") throw error;
    }
  });
  return {uid, key, hash, lock, user, data, paddle};
}

/**
 * Reads the actual callable handler without an HTTP transport.
 * @param {Object} f Fixture.
 * @param {string} key Recovery key.
 * @return {Promise<Object>} Status.
 */
async function status(f, key = f.key) {
  return getAccountDeletionStatus.run({data: {uid: f.uid, statusKey: key}});
}

test("recovery: partial data deletion with expired lease", async (t) => {
  const f = fixture(t);
  await auth.createUser({uid: f.uid});
  await f.data.set({filaments: ["remaining"]});
  await f.paddle.set({uid: f.uid});
  await f.lock.set({status: "deleting", statusKeyHash: f.hash,
    leaseOwner: "interrupted", leaseExpiresAt: new Date(Date.now() - 60000)});
  assert.equal((await f.user.get()).exists, false);
  assert.deepEqual(await status(f), {status: "pending"});
  await resumePendingDeletions();
  assert.equal((await f.data.get()).exists, false);
  assert.equal((await f.paddle.get()).exists, false);
  await assert.rejects(auth.getUser(f.uid),
      (error) => error.code === "auth/user-not-found");
  assert.deepEqual(await status(f), {status: "completed"});
});

test("recovery: Auth already absent before retry", async (t) => {
  const f = fixture(t);
  await f.data.set({filaments: ["remaining"]});
  await f.lock.set({status: "failed", statusKeyHash: f.hash,
    nextRetryAt: new Date(Date.now() - 60000)});
  await assert.rejects(auth.getUser(f.uid),
      (error) => error.code === "auth/user-not-found");
  await resumePendingDeletions();
  assert.equal((await f.data.get()).exists, false);
  assert.deepEqual(await status(f), {status: "completed"});
});

test("recovery: active lease is not taken by scheduler", async (t) => {
  const f = fixture(t);
  await auth.createUser({uid: f.uid});
  await f.data.set({filaments: ["keep"]});
  const lease = await acquireAccountDeletionLock(f.uid, db, f.hash);
  assert.equal(lease.acquired, true);
  await resumePendingDeletions();
  assert.equal((await f.lock.get()).data().leaseOwner, lease.owner);
  assert.equal((await f.data.get()).exists, true);
  assert.equal((await auth.getUser(f.uid)).uid, f.uid);
  assert.deepEqual(await status(f), {status: "pending"});
});

test("recovery: expired owner cannot update replacement lease", async (t) => {
  const f = fixture(t);
  const first = await acquireAccountDeletionLock(f.uid, db, f.hash);
  assert.equal(first.acquired, true);
  await f.lock.update({leaseExpiresAt: new Date(Date.now() - 60000)});
  const next = await acquireAccountDeletionLock(f.uid, db, f.hash);
  assert.equal(next.acquired, true);
  assert.notEqual(first.owner, next.owner);
  await assert.rejects(updateAccountDeletionStatus(
      f.uid, "completed", db, first.owner),
  (error) => error.code === "account-deletion-lease-lost");
  assert.equal((await f.lock.get()).data().leaseOwner, next.owner);
  assert.deepEqual(await status(f), {status: "pending"});
});

test("recovery: lost response leaves permanent completion", async (t) => {
  const f = fixture(t);
  await auth.createUser({uid: f.uid});
  await f.data.set({filaments: ["delete"]});
  await f.lock.set({status: "failed", statusKeyHash: f.hash});
  await resumePendingDeletions();
  assert.deepEqual(await status(f), {status: "completed"});
  assert.deepEqual(
      await status(f, crypto.randomBytes(32).toString("base64url")),
      {status: "unknown"});
  const retry = await acquireAccountDeletionLock(f.uid, db, f.hash);
  assert.equal(retry.acquired, false);
  assert.equal(retry.completed, true);
  await assert.rejects(assertAccountNotDeleting(f.uid, db),
      (error) => error.code === "account-deletion-locked");
  await resumePendingDeletions();
  assert.deepEqual(await status(f), {status: "completed"});
  assert.equal((await f.data.get()).exists, false);
});

test("recovery: future retry preserves data and recovery hash", async (t) => {
  const f = fixture(t);
  await auth.createUser({uid: f.uid});
  await f.data.set({filaments: ["keep"]});
  await f.lock.set({status: "failed", statusKeyHash: f.hash,
    nextRetryAt: new Date(Date.now() + 3600000)});
  await resumePendingDeletions();
  const saved = (await f.lock.get()).data();
  assert.equal(saved.status, "failed");
  assert.equal(saved.statusKeyHash, f.hash);
  assert.equal((await f.data.get()).exists, true);
  assert.equal((await auth.getUser(f.uid)).uid, f.uid);
  assert.deepEqual(await status(f), {status: "pending"});
});
