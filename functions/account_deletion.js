"use strict";

const crypto = require("node:crypto");
const {getAuth} = require("firebase-admin/auth");
const {getFirestore, FieldValue} = require("firebase-admin/firestore");
const {HttpsError, onCall} = require("firebase-functions/v2/https");
const {onSchedule} = require("firebase-functions/v2/scheduler");
const logger = require("firebase-functions/logger");
const {
  acquireAccountDeletionLock,
  updateAccountDeletionStatus,
} = require("./account_deletion_lock");
const monitoringConfig = require("./monitoring_v2/config");

const db = getFirestore();
const MAX_AUTH_AGE_SECONDS = 5 * 60;
const BATCH_SIZE = 200;
const RESUME_BATCH_LIMIT = 25;
/**
 * Validates that the caller recently authenticated.
 * @param {Object} request Callable request.
 * @return {string} Authenticated user ID.
 */
function requireRecentAuthentication(request) {
  const uid = request.auth && request.auth.uid;
  const authTime = request.auth && request.auth.token &&
      request.auth.token.auth_time;
  const nowSeconds = Math.floor(Date.now() / 1000);
  if (!uid) {
    throw new HttpsError("unauthenticated",
        "Sign in to delete your account.");
  }
  if (typeof authTime !== "number" || authTime > nowSeconds + 60 ||
      nowSeconds - authTime > MAX_AUTH_AGE_SECONDS) {
    throw new HttpsError("failed-precondition",
        "Recent authentication is required to delete your account.");
  }
  return uid;
}
/**
 * Deletes documents matching a field value in bounded batches.
 * @param {FirebaseFirestore.CollectionReference} collection Collection.
 * @param {string} field Field name.
 * @param {string} value Matching value.
 * @return {Promise<void>} Completion.
 */
async function deleteMatchingDocuments(collection, field, value) {
  for (;;) {
    const snapshot = await collection.where(field, "==", value)
        .limit(BATCH_SIZE).get();
    if (snapshot.empty) return;
    const batch = db.batch();
    for (const doc of snapshot.docs) batch.delete(doc.ref);
    await batch.commit();
  }
}
/**
 * Removes documents linked to an account.
 * @param {string} collectionName Collection name.
 * @param {string} uid User ID.
 * @return {Promise<void>} Completion.
 */
async function removeLinkedDocuments(collectionName, uid) {
  await deleteMatchingDocuments(db.collection(collectionName), "uid", uid);
}
/**
 * Removes account identifiers from purchase analytics.
 * @param {string} uid User ID.
 * @return {Promise<void>} Completion.
 */
async function anonymizePurchaseAnalytics(uid) {
  const collection = db.collection("purchaseAnalytics");
  for (;;) {
    const snapshot = await collection.where("uid", "==", uid)
        .limit(BATCH_SIZE).get();
    if (snapshot.empty) return;
    const batch = db.batch();
    for (const doc of snapshot.docs) {
      batch.update(doc.ref, {
        uid: FieldValue.delete(),
        accountDeletedAt: FieldValue.serverTimestamp(),
      });
    }
    await batch.commit();
  }
}
/**
 * Computes the registered-user monitoring hash.
 * @param {string} uid User ID.
 * @return {string} SHA-256 hash.
 */
function registeredMonitoringHash(uid) {
  return crypto.createHash("sha256")
      .update(`registered:${uid}`, "utf8").digest("hex");
}
/**
 * Remove matching event documents, first removing trial deduplication records
 * that refer to them. Trial records in older generations have no user field;
 * their eventId is the only reliable link to the registered account.
 *
 * Do not remove the event before its trial records: interrupted deletions
 * must be safely repeatable without losing the lookup key.
 * @param {FirebaseFirestore.DocumentReference} base Monitoring root document.
 * @param {string} userHash Registered account hash.
 * @return {Promise<void>} Resolves after removing matching events.
 */
async function deleteRegisteredMonitoringEvents(base, userHash) {
  const events = base.collection("events");
  const trialEvents = base.collection("trialEvents");
  for (;;) {
    const snapshot = await events.where("userId", "==", userHash)
        .limit(BATCH_SIZE).get();
    if (snapshot.empty) break;
    for (const eventDoc of snapshot.docs) {
      await deleteMatchingDocuments(trialEvents, "eventId", eventDoc.id);
      await eventDoc.ref.delete();
    }
  }
  // Newer records may carry a direct userId, allowing recovery even if their
  // corresponding event was already removed in an earlier interrupted run.
  await deleteMatchingDocuments(trialEvents, "userId", userHash);
}

/**
 * A conversion contains the hashed former guest actor ID, not the raw guest
 * installation ID. Delete only V2 records linked by that hash; legacy
 * guestAnalytics cannot be located reliably from this information.
 * @param {FirebaseFirestore.DocumentReference} base Monitoring root document.
 * @param {string} registeredHash Registered account hash.
 * @return {Promise<void>} Resolves after deleting linked guest records.
 */
async function deleteConvertedGuestData(base, registeredHash) {
  const conversions = base.collection("conversions");
  const guestUsers = base.collection("users");
  const events = base.collection("events");
  for (;;) {
    const snapshot = await conversions
        .where("registeredUserId", "==", registeredHash)
        .limit(BATCH_SIZE).get();
    if (snapshot.empty) break;
    for (const conversion of snapshot.docs) {
      const data = conversion.data() || {};
      const guestHash = data.guestUserId;
      if (typeof guestHash === "string" && /^[a-f0-9]{64}$/.test(guestHash)) {
        await db.recursiveDelete(guestUsers.doc(guestHash));
        await deleteMatchingDocuments(events, "userId", guestHash);
      }
      await conversion.ref.delete();
    }
  }
}
/**
 * Deletes linked monitoring records across generations.
 * @param {string} uid User ID.
 * @return {Promise<void>} Completion.
 */
async function deleteMonitoringV2Data(uid) {
  const collectionName = monitoringConfig.COLLECTIONS.generations;
  const userHash = registeredMonitoringHash(uid);
  // Enumerate generations so deletion does not depend on the active generation.
  const generations = await db.collection(collectionName).get();
  for (const generationDoc of generations.docs) {
    const base = generationDoc.ref;
    // Preserve conversion links until the associated guest data is removed.
    await deleteConvertedGuestData(base, userHash);
    // Trial references must be removed before their source events.
    await deleteRegisteredMonitoringEvents(base, userHash);
    await db.recursiveDelete(base.collection("users").doc(userHash));
  }
  // Aggregate daily counters remain without individual identifiers.
  // Legacy guestAnalytics records have no recoverable link to a UID here;
  // they require a separate, documented legacy retention/cleanup procedure.
}
/**
 * Removes the authentication account if present.
 * @param {string} uid User ID.
 * @return {Promise<void>} Completion.
 */
async function deleteUserAuth(uid) {
  try {
    await getAuth().deleteUser(uid);
  } catch (error) {
    if (error && error.code === "auth/user-not-found") return;
    throw error;
  }
}
/**
 * Deletes account data and linked records.
 * @param {string} uid User ID.
 * @return {Promise<void>} Completion.
 */
async function deleteAccountData(uid) {
  await db.recursiveDelete(db.collection("users").doc(uid));
  await removeLinkedDocuments("googlePlaySubscriptions", uid);
  await removeLinkedDocuments("paddleSubscriptions", uid);
  await removeLinkedDocuments("paddleCheckoutReferences", uid);
  await deleteMonitoringV2Data(uid);
  await anonymizePurchaseAnalytics(uid);
}
/**
 * Executes an account deletion under an acquired lease.
 * @param {string} uid User ID.
 * @param {Object} lease Deletion lease.
 * @return {Promise<void>} Completion.
 */
async function processDeletion(uid, lease) {
  try {
    await deleteAccountData(uid);
    await deleteUserAuth(uid);
    await updateAccountDeletionStatus(uid, "completed", db, lease.owner);
    logger.info("FilaLog account deletion completed");
  } catch (error) {
    logger.error("FilaLog account deletion failed", {
      code: error && error.code ? error.code : null,
    });
    try {
      await updateAccountDeletionStatus(uid, "failed", db, lease.owner);
    } catch (statusError) {
      logger.error("Could not update account deletion status", {
        code: statusError && statusError.code ? statusError.code : null,
      });
    }
    throw error;
  }
}

/**
 * Rotate the starting position of each status across scheduled runs. This
 * prevents the same permanently failing accounts from monopolizing the daily
 * batch. Legacy locks without nextRetryAt are eligible immediately.
 * The cursor is stored separately from the permanent deletion tombstones.
 */
async function resumePendingDeletions() {
  let scanned = 0;
  let resumed = 0;
  const locks = db.collection("accountDeletionLocks");
  const stateRef = db.collection("accountDeletionRetryState").doc("daily");
  const stateSnapshot = await stateRef.get();
  const cursors = stateSnapshot.exists ?
    {...(stateSnapshot.data().cursors || {})} : {};
  const now = Date.now();
  const statuses = ["failed", "deleting", "auth-deleted"];
  // The first status also rotates, so a backlog in one status cannot starve
  // another status indefinitely.
  const startIndex = Number.isInteger(
      stateSnapshot.exists && stateSnapshot.data().statusIndex) ?
    stateSnapshot.data().statusIndex % statuses.length : 0;
  const ordered = [
    ...statuses.slice(startIndex),
    ...statuses.slice(0, startIndex),
  ];
  try {
    for (const status of ordered) {
      if (resumed >= RESUME_BATCH_LIMIT) break;
      let cursor = typeof cursors[status] === "string" ? cursors[status] : null;
      let wrapped = false;
      const initialCursor = cursor;
      let processed = 0;
      // Bounded reads even when a large number of leases are not yet due.
      while (resumed < RESUME_BATCH_LIMIT && processed < 500) {
        let query = locks.where("status", "==", status)
            .orderBy("__name__").limit(Math.min(100, 500 - processed));
        if (cursor) query = query.startAfter(cursor);
        const snapshot = await query.get();
        if (snapshot.empty) {
          if (wrapped || !initialCursor) break;
          cursor = null;
          wrapped = true;
          continue;
        }
        for (const doc of snapshot.docs) {
          if (wrapped && initialCursor && doc.id > initialCursor) break;
          processed++;
          scanned++;
          cursor = doc.id;
          cursors[status] = cursor;
          const data = doc.data() || {};
          const retryAt = data.nextRetryAt;
          const dueAt = retryAt && typeof retryAt.toMillis === "function" ?
            retryAt.toMillis() :
            retryAt instanceof Date ? retryAt.getTime() : 0;
          if (dueAt > now) continue;
          const lease = await acquireAccountDeletionLock(doc.id, db);
          if (!lease.acquired) continue;
          resumed++;
          try {
            await processDeletion(doc.id, lease);
          } catch (error) {
            logger.error("Account deletion retry failed", {
              code: error && error.code || null,
            });
          }
          if (resumed >= RESUME_BATCH_LIMIT || processed >= 500) break;
        }
        if (snapshot.size < 100) {
          if (wrapped || !initialCursor) break;
          cursor = null;
          wrapped = true;
        }
      }
    }
  } finally {
    await stateRef.set({
      cursors,
      statusIndex: (startIndex + 1) % statuses.length,
      updatedAt: FieldValue.serverTimestamp(),
    }, {merge: true});
  }
  logger.info("Account deletion retry scan finished", {scanned, resumed});
  return {scanned, resumed};
}

const resumeAccountDeletions = onSchedule({
  schedule: "every day 03:00",
  timeZone: "Europe/Berlin",
  region: "europe-west1",
  timeoutSeconds: 540,
  maxInstances: 1,
}, resumePendingDeletions);

const deleteAccount = onCall(
    {region: "europe-west1", timeoutSeconds: 540},
    async (request) => {
      const uid = requireRecentAuthentication(request);
      if (!request.data || request.data.confirm !== true) {
        throw new HttpsError("invalid-argument",
            "Explicit confirmation is required.");
      }
      const key = request.data.statusKey;
      if (key !== undefined && !validStatusKey(key)) {
        throw new HttpsError("invalid-argument", "Invalid status key.");
      }
      const lease = key === undefined ?
        await acquireAccountDeletionLock(uid, db) :
        await acquireAccountDeletionLock(uid, db, hashStatusKey(key));
      if (!lease.acquired) {
        if (lease.completed) return {deleted: true};
        throw new HttpsError("aborted",
            "Account deletion is already in progress.");
      }
      try {
        await processDeletion(uid, lease);
        return {deleted: true};
      } catch (error) {
        throw new HttpsError("internal",
            "Account deletion could not be completed. Contact support.");
      }
    });

/**
 * Checks the canonical base64url encoding of a 256-bit credential.
 * @param {*} key Recovery credential.
 * @return {boolean} Whether the credential is valid.
 */
function validStatusKey(key) {
  return typeof key === "string" && /^[A-Za-z0-9_-]{43}$/.test(key) &&
      Buffer.from(key, "base64url").toString("base64url") === key;
}
/**
 * Hashes the recovery credential without persisting its raw value.
 * @param {string} key Recovery credential.
 * @return {string} SHA-256 hash.
 */
function hashStatusKey(key) {
  return crypto.createHash("sha256").update(key, "utf8").digest("hex");
}

const getAccountDeletionStatus = onCall({
  region: "europe-west1",
  timeoutSeconds: 15,
  maxInstances: 5,
}, async (request) => {
  const {uid, statusKey} = request.data || {};
  if (typeof uid !== "string" || uid.length === 0 || uid.length > 128 ||
      uid.includes("/") || uid === "." || uid === ".." ||
      /^__.*__$/.test(uid) ||
      !validStatusKey(statusKey)) {
    return {status: "unknown"};
  }
  const snapshot = await db.collection("accountDeletionLocks").doc(uid).get();
  const data = snapshot.exists ? snapshot.data() || {} : {};
  const stored = data.statusKeyHash;
  if (typeof stored !== "string" || !/^[a-f0-9]{64}$/.test(stored) ||
      !crypto.timingSafeEqual(Buffer.from(stored, "hex"),
          Buffer.from(hashStatusKey(statusKey), "hex"))) {
    return {status: "unknown"};
  }
  if (data.status === "completed") return {status: "completed"};
  if (["deleting", "failed", "auth-deleted"].includes(data.status)) {
    return {status: "pending"};
  }
  return {status: "unknown"};
});

module.exports = {
  deleteAccount,
  resumeAccountDeletions,
  resumePendingDeletions,
  getAccountDeletionStatus,
};
