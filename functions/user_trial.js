"use strict";

const {getAuth} = require("firebase-admin/auth");
const {getFirestore} = require("firebase-admin/firestore");
const {HttpsError, onCall} = require("firebase-functions/v2/https");
const {
  assertAccountNotDeletingInTransaction,
} = require("./account_deletion_lock");

/**
 * Initialisiert den Trial ohne vorhandene Access-Daten zu überschreiben.
 * @param {Object} request Callable-Anfrage.
 * @param {Object} auth Auth-Dienst.
 * @param {Object} db Firestore-Dienst.
 * @return {Promise<Object>} Initialisierungsstatus.
 */
async function initializeTrial(request, auth, db) {
  if (!request.auth) {
    throw new HttpsError(
        "unauthenticated",
        "Authentication required.",
    );
  }

  const uid = request.auth.uid;

  const userRecord =
    await auth.getUser(uid);

  const creationTime =
    userRecord.metadata.creationTime;

  if (!creationTime) {
    throw new HttpsError(
        "failed-precondition",
        "Account creation time is unavailable.",
    );
  }

  const accountCreationDate =
    new Date(creationTime);

  const requestedTrialStart =
    request.data &&
    typeof request.data.trialStart === "string" ?
      new Date(request.data.trialStart) :
      null;

  let trialStart =
    accountCreationDate;

  if (
    requestedTrialStart &&
  !Number.isNaN(
      requestedTrialStart.getTime(),
  ) &&
  requestedTrialStart.getTime() <=
    accountCreationDate.getTime()
  ) {
    trialStart =
      requestedTrialStart;
  }

  const reference = db.collection("users").doc(uid)
      .collection("appData").doc("main");

  await db.runTransaction(
      async (transaction) => {
        await assertAccountNotDeletingInTransaction(transaction, uid, db);
        const snapshot =
          await transaction.get(reference);

        const existingData =
          snapshot.exists ?
            snapshot.data() :
            null;

        if (
          existingData &&
        (
          existingData.trialStart != null ||
          existingData.trialUsed === true
        )
        ) {
          return;
        }

        transaction.set(
            reference,
            {
              trialStart:
                trialStart.toISOString(),
              trialUsed: true,
            },
            {
              merge: true,
            },
        );
      },
  );

  return {
    initialized: true,
  };
}

const initializeUserTrial = onCall(
    {region: "europe-west1"},
    (request) => initializeTrial(request, getAuth(), getFirestore()),
);

module.exports = {initializeUserTrial, initializeTrial};
