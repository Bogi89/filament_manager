"use strict";

// Run only through Firebase emulators:exec with Auth and Firestore enabled.
const assert = require("node:assert/strict");
const {test} = require("node:test");
const crypto = require("node:crypto");
const {initializeApp, getApps} = require("firebase-admin/app");
const {getAuth} = require("firebase-admin/auth");
const {getFirestore} = require("firebase-admin/firestore");

const PROJECT_ID = "demo-filalog-deletion";
/** Ensures all integration tests use dedicated local Firebase emulators. */
function requireEmulators() {
  if (process.env.GCLOUD_PROJECT !== PROJECT_ID &&
      process.env.GOOGLE_CLOUD_PROJECT !== PROJECT_ID) {
    throw new Error("Refusing to run outside the dedicated demo project.");
  }
  for (const name of [
    "FIRESTORE_EMULATOR_HOST",
    "FIREBASE_AUTH_EMULATOR_HOST",
  ]) {
    const value = process.env[name];
    if (!value || !/^(127\.0\.0\.1|localhost):\d+$/.test(value)) {
      throw new Error(`Refusing to run without a local ${name}.`);
    }
  }
}

requireEmulators();
if (getApps().length === 0) initializeApp({projectId: PROJECT_ID});
const db = getFirestore();
const auth = getAuth();
const {resumePendingDeletions} = require("./account_deletion");
/**
 * Hashes an identifier for monitoring lookup.
 * @param {string} value Identifier to hash.
 * @return {string} SHA-256 hex digest.
 */
function hash(value) {
  return crypto.createHash("sha256").update(value, "utf8").digest("hex");
}
/**
 * Asserts that a Firestore document is absent.
 * @param {FirebaseFirestore.DocumentReference} reference Document to inspect.
 * @return {Promise<void>} Resolves when the assertion succeeds.
 */
async function absent(reference) {
  assert.equal((await reference.get()).exists, false, reference.path);
}

test("emulator: resumed deletion removes linked data", async () => {
  const uid = `emulator-delete-${crypto.randomUUID()}`;
  const otherUid = `emulator-other-${crypto.randomUUID()}`;
  const generationId = `test-${crypto.randomUUID()}`;
  const userHash = hash(`registered:${uid}`);
  const otherHash = hash(`registered:${otherUid}`);
  const guestHash = hash(`guest:${crypto.randomUUID()}`);
  const generation = db.collection("monitoringV2Generations").doc(generationId);
  const userRef = db.collection("users").doc(uid);
  const otherRef = db.collection("users").doc(otherUid);
  const googleRef = db.collection("googlePlaySubscriptions").doc(uid);
  const paddleRef = db.collection("paddleSubscriptions").doc(uid);
  const checkoutRef = db.collection("paddleCheckoutReferences").doc(uid);
  const purchaseRef = db.collection("purchaseAnalytics").doc(uid);
  const otherPurchaseRef = db.collection("purchaseAnalytics").doc(otherUid);
  const eventRef = generation.collection("events").doc(uid);
  const conversionRef = generation.collection("conversions").doc(uid);
  const guestUserRef = generation.collection("users").doc(guestHash);
  const guestEventRef = generation.collection("events").doc(`guest-${uid}`);
  const trialRef = generation.collection("trialEvents").doc(`trial-${uid}`);
  const orphanTrialRef = generation.collection("trialEvents")
      .doc(`orphan-${uid}`);
  const otherEventRef = generation.collection("events").doc(`other-${uid}`);
  const otherTrialRef = generation.collection("trialEvents")
      .doc(`other-${uid}`);
  const monitoringUserRef = generation.collection("users").doc(userHash);
  const monitoringOtherRef = generation.collection("users").doc(otherHash);
  const lockRef = db.collection("accountDeletionLocks").doc(uid);

  await auth.createUser({uid, email: `${uid}@example.invalid`});
  await auth.createUser({uid: otherUid, email: `${otherUid}@example.invalid`});
  try {
    await Promise.all([
      userRef.set({email: `${uid}@example.invalid`}),
      userRef.collection("appData").doc("main").set({filaments: ["test"]}),
      otherRef.set({keep: true}),
      googleRef.set({uid}),
      paddleRef.set({uid}),
      checkoutRef.set({uid}),
      purchaseRef.set({uid, amount: 12}),
      otherPurchaseRef.set({uid: otherUid, amount: 22}),
      generation.set({test: true}),
      monitoringUserRef.set({userType: "registered"}),
      monitoringUserRef.collection("days")
          .doc("2026-11-13").set({count: 1}),
      monitoringOtherRef.set({userType: "registered"}),
      eventRef.set({userId: userHash}),
      conversionRef.set({registeredUserId: userHash, guestUserId: guestHash}),
      guestUserRef.set({userType: "guest"}),
      guestUserRef.collection("days")
          .doc("2026-11-13").set({count: 1}),
      guestEventRef.set({userId: guestHash}),
      trialRef.set({eventId: eventRef.id, eventName: "trial_started"}),
      orphanTrialRef.set({
        userId: userHash,
        eventId: "previously-deleted-event",
      }),
      otherEventRef.set({userId: otherHash}),
      otherTrialRef.set({eventId: otherEventRef.id}),
      lockRef.set({status: "failed", retryCount: 0}),
    ]);

    const result = await resumePendingDeletions();
    assert.ok(result.resumed >= 1, "Expected the failed deletion to resume");
    await absent(userRef);
    await absent(userRef.collection("appData").doc("main"));
    await absent(googleRef);
    await absent(paddleRef);
    await absent(checkoutRef);
    await absent(monitoringUserRef);
    await absent(monitoringUserRef.collection("days").doc("2026-11-13"));
    await absent(eventRef);
    await absent(conversionRef);
    await absent(guestUserRef);
    await absent(guestUserRef.collection("days").doc("2026-11-13"));
    await absent(guestEventRef);
    await absent(trialRef);
    await absent(orphanTrialRef);
    assert.equal((await otherEventRef.get()).exists, true);
    assert.equal((await otherTrialRef.get()).exists, true);
    assert.equal("uid" in (await purchaseRef.get()).data(), false);
    assert.equal((await otherPurchaseRef.get()).data().uid, otherUid);
    assert.equal((await otherRef.get()).exists, true);
    assert.equal((await monitoringOtherRef.get()).exists, true);
    assert.equal((await lockRef.get()).data().status, "completed");
    await assert.rejects(
        auth.getUser(uid),
        (error) => error.code === "auth/user-not-found",
    );
    assert.equal((await auth.getUser(otherUid)).uid, otherUid);
  } finally {
    // The emulator is ephemeral; clean up unaffected test records.
    await Promise.allSettled([
      db.recursiveDelete(generation),
      db.recursiveDelete(otherRef),
      googleRef.delete(), paddleRef.delete(), checkoutRef.delete(),
      purchaseRef.delete(), otherPurchaseRef.delete(), lockRef.delete(),
      auth.deleteUser(uid), auth.deleteUser(otherUid),
    ]);
  }
});
