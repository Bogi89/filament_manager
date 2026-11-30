"use strict";

const crypto = require("node:crypto");
const {getFirestore, FieldValue} = require("firebase-admin/firestore");

const COLLECTION = "accountDeletionLocks";
const LEASE_MS = 15 * 60 * 1000;
const RETRY_BASE_MS = 60 * 60 * 1000;
const RETRY_MAX_MS = 7 * 24 * 60 * 60 * 1000;
const ALLOWED_STATUSES = new Set([
  "deleting", "auth-deleted", "completed", "failed",
]);
/**
 * Validates a Firebase account identifier.
 * @param {string} uid Account identifier.
 * @return {string} Validated identifier.
 */
function validateUid(uid) {
  if (typeof uid !== "string" || uid.length === 0 ||
      uid.length > 128 || uid.includes("/")) {
    throw new TypeError("Invalid Firebase user ID.");
  }
  return uid;
}
/**
 * Returns the account deletion lock reference.
 * @param {string} uid Account identifier.
 * @param {FirebaseFirestore.Firestore} firestore Firestore instance.
 * @return {FirebaseFirestore.DocumentReference} Lock reference.
 */
function deletionLockReference(uid, firestore = getFirestore()) {
  return firestore.collection(COLLECTION).doc(validateUid(uid));
}
/**
 * Checks whether an account has a deletion lock.
 * @param {string} uid Account identifier.
 * @param {FirebaseFirestore.Firestore} firestore Firestore instance.
 * @return {Promise<boolean>} Whether the lock exists.
 */
async function isAccountDeletionLocked(uid, firestore = getFirestore()) {
  const snapshot = await deletionLockReference(uid, firestore).get();
  return snapshot.exists;
}
/**
 * Constructs the account deletion lock error.
 * @return {Error} Lock error.
 */
function lockedError() {
  const error = new Error("Account deletion has been requested.");
  error.code = "account-deletion-locked";
  return error;
}
/**
 * Rejects access when an account deletion is in progress.
 * @param {string} uid Account identifier.
 * @param {FirebaseFirestore.Firestore} firestore Firestore instance.
 * @return {Promise<void>} Resolves when the account is unlocked.
 */
async function assertAccountNotDeleting(uid, firestore = getFirestore()) {
  if (await isAccountDeletionLocked(uid, firestore)) throw lockedError();
}
/**
 * Checks the account deletion lock within a transaction.
 * @param {FirebaseFirestore.Transaction} transaction Active transaction.
 * @param {string} uid Account identifier.
 * @param {FirebaseFirestore.Firestore} firestore Firestore instance.
 * @return {Promise<void>} Resolves when the account is unlocked.
 */
async function assertAccountNotDeletingInTransaction(
    transaction, uid, firestore = getFirestore()) {
  const snapshot = await transaction.get(deletionLockReference(uid, firestore));
  if (snapshot.exists) throw lockedError();
}

/**
 * Acquires an exclusive deletion lease. Failed or expired leases can resume;
 * completed locks are permanent to prevent late webhook resurrection.
 * @param {string} uid Account identifier.
 * @param {FirebaseFirestore.Firestore} firestore Firestore instance.
 * @param {?string} statusKeyHash Optional recovery credential hash.
 * @return {Promise<*>} Acquired deletion lock result.
 */
async function acquireAccountDeletionLock(
    uid, firestore = getFirestore(), statusKeyHash = null) {
  if (statusKeyHash !== null && (typeof statusKeyHash !== "string" ||
      !/^[a-f0-9]{64}$/.test(statusKeyHash))) {
    throw new TypeError("Invalid status key hash.");
  }
  const reference = deletionLockReference(uid, firestore);
  const owner = crypto.randomUUID();
  const now = Date.now();
  return firestore.runTransaction(async (transaction) => {
    const snapshot = await transaction.get(reference);
    if (snapshot.exists) {
      const data = snapshot.data() || {};
      if (statusKeyHash !== null && data.statusKeyHash &&
          data.statusKeyHash !== statusKeyHash) {
        return {alreadyLocked: true, completed: false, acquired: false};
      }
      // Bind legacy locks only after authenticated deletion confirmation.
      if (statusKeyHash !== null && !data.statusKeyHash) {
        transaction.update(reference, {statusKeyHash});
      }
      if (data.status === "completed") {
        return {alreadyLocked: true, completed: true, acquired: false};
      }
      const expiry = data.leaseExpiresAt &&
        typeof data.leaseExpiresAt.toMillis === "function" ?
        data.leaseExpiresAt.toMillis() :
        data.leaseExpiresAt instanceof Date ? data.leaseExpiresAt.getTime() : 0;
      if (data.status !== "failed" && expiry > now) {
        return {alreadyLocked: true, completed: false, acquired: false};
      }
      transaction.update(reference, {
        status: "deleting",
        leaseOwner: owner,
        leaseExpiresAt: new Date(now + LEASE_MS),
        updatedAt: FieldValue.serverTimestamp(),
        nextRetryAt: FieldValue.delete(),
      });
      return {alreadyLocked: true, completed: false, acquired: true, owner};
    }
    transaction.create(reference, {
      ...(statusKeyHash === null ? {} : {statusKeyHash}),
      status: "deleting",
      leaseOwner: owner,
      leaseExpiresAt: new Date(now + LEASE_MS),
      createdAt: FieldValue.serverTimestamp(),
      updatedAt: FieldValue.serverTimestamp(),
    });
    return {alreadyLocked: false, completed: false, acquired: true, owner};
  });
}
/**
 * Updates the deletion status while enforcing lease ownership.
 * @param {string} uid Account identifier.
 * @param {string} status New deletion status.
 * @param {FirebaseFirestore.Firestore} firestore Firestore instance.
 * @param {?string} owner Lease owner identifier.
 * @return {Promise<void>} Resolves after updating the status.
 */
async function updateAccountDeletionStatus(
    uid, status, firestore = getFirestore(), owner = null) {
  if (!ALLOWED_STATUSES.has(status)) {
    throw new TypeError("Invalid account deletion status.");
  }
  const reference = deletionLockReference(uid, firestore);
  if (owner === null) {
    // Compatibility for callers that do not use a lease. New deletion flow
    // always supplies the owner to prevent stale workers changing the status.
    await reference.update({status, updatedAt: FieldValue.serverTimestamp()});
    return;
  }
  await firestore.runTransaction(async (transaction) => {
    const snapshot = await transaction.get(reference);
    if (!snapshot.exists || snapshot.data().leaseOwner !== owner) {
      const error = new Error("Account deletion lease no longer owned.");
      error.code = "account-deletion-lease-lost";
      throw error;
    }
    const previousCount = Number.isInteger(snapshot.data().retryCount) &&
      snapshot.data().retryCount >= 0 ? snapshot.data().retryCount : 0;
    const retryCount = Math.min(100, previousCount + 1);
    const backoff = Math.min(RETRY_MAX_MS, RETRY_BASE_MS *
      Math.pow(2, Math.min(retryCount - 1, 10)));
    transaction.update(reference, {
      status,
      ...(status === "failed" ? {
        retryCount,
        nextRetryAt: new Date(Date.now() + backoff),
      } : {}),
      updatedAt: FieldValue.serverTimestamp(),
      leaseOwner: FieldValue.delete(),
      leaseExpiresAt: FieldValue.delete(),
      ...(status === "failed" ? {
        retryCount: Math.min(100,
            (Number.isInteger(snapshot.data().retryCount) &&
            snapshot.data().retryCount >= 0 ?
              snapshot.data().retryCount : 0) + 1),
      } : {nextRetryAt: FieldValue.delete()}),
    });
  });
}

module.exports = {
  deletionLockReference,
  isAccountDeletionLocked,
  assertAccountNotDeleting,
  assertAccountNotDeletingInTransaction,
  acquireAccountDeletionLock,
  updateAccountDeletionStatus,
};
