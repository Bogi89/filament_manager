"use strict";

const crypto = require("node:crypto");

const GOOGLE_PLAY_PACKAGE_NAME = "de.filalog.app";
const GOOGLE_PLAY_PRODUCT_ID = "filalog_premium";

const GOOGLE_PLAY_MONTHLY_BASE_PLAN_ID = "monthly";
const GOOGLE_PLAY_YEARLY_BASE_PLAN_ID = "yearly";

const GOOGLE_PLAY_MONTHLY_AMOUNT_CENTS = 249;
const GOOGLE_PLAY_YEARLY_AMOUNT_CENTS = 1999;
const GOOGLE_PLAY_CURRENCY_CODE = "EUR";

const GOOGLE_PLAY_ENTITLED_STATES = new Set([
  "SUBSCRIPTION_STATE_ACTIVE",
  "SUBSCRIPTION_STATE_IN_GRACE_PERIOD",
  "SUBSCRIPTION_STATE_CANCELED",
]);

// Never include provider response bodies, URLs, tokens or user identifiers.
function safeHttpStatus(error) {
  const status = error?.response?.status;
  return Number.isInteger(status) && status >= 100 && status <= 599 ?
    status : null;
}

// The shared access document serializes entitlement updates across all tokens.
// A transaction retry fetches the provider state again, rather than replaying a stale response.
function entitlementData(mappings, tokenHash, current, access, FieldValue) {
  const now = Date.now();
  const candidates = mappings.docs.filter((doc) => doc.id !== tokenHash)
      .map((doc) => ({hash: doc.id, ...doc.data()}));
  candidates.push({...current, hash: tokenHash});
  const eligible = candidates.filter((item) => item.productId === GOOGLE_PLAY_PRODUCT_ID &&
      [GOOGLE_PLAY_MONTHLY_BASE_PLAN_ID, GOOGLE_PLAY_YEARLY_BASE_PLAN_ID].includes(item.basePlanId) &&
      GOOGLE_PLAY_ENTITLED_STATES.has(item.subscriptionState) && Date.parse(item.expiryTime) > now);
  eligible.sort((a, b) => Date.parse(b.expiryTime) - Date.parse(a.expiryTime) || a.hash.localeCompare(b.hash));
  const selected = eligible[0] || {...current, hash: tokenHash};
  const paddle = access?.paddleEnvironment === "live" && access?.paddleSubscriptionStatus === "active" &&
      Date.parse(access.paddleCurrentPeriodEnd) > now;
  return {
    premiumActive: eligible.length > 0 || paddle,
    premiumProvider: eligible.length > 0 ? "google_play" : paddle ? "paddle" : access?.premiumProvider || "google_play",
    premiumPlan: eligible.length > 0 ? selected.basePlanId : paddle ? "yearly" : selected.basePlanId,
    googlePlayProductId: selected.productId,
    googlePlayBasePlanId: selected.basePlanId,
    googlePlaySubscriptionState: selected.subscriptionState,
    googlePlayExpiryTime: selected.expiryTime,
    googlePlayAcknowledgementState: selected.acknowledgementState || null,
    googlePlayPurchaseTokenHash: selected.hash,
    googlePlayUpdatedAt: FieldValue.serverTimestamp(),
  };
}

function createGooglePlayBilling({db, FieldValue, HttpsError, onCall,
  onMessagePublished, logger, androidPublisher, getUserAccessReference,
  assertAccountNotDeletingInTransaction, recordServerEvent}) {
  /**
   * Prüft einen Google-Play-Kauftoken serverseitig und aktiviert
   * FilaLog Premium ausschließlich nach erfolgreicher Play-Verifizierung.
   */
  const verifyGooglePlaySubscription = onCall(
      {
        region: "europe-west1",
        serviceAccount:
        "filalog-play-billing@filament-manager-7d123.iam.gserviceaccount.com",
      },
      async (request) => {
        if (!request.auth) {
          throw new HttpsError(
              "unauthenticated",
              "You must be signed in.",
          );
        }

        const purchaseToken =
        request.data &&
        typeof request.data.purchaseToken === "string" ?
          request.data.purchaseToken.trim() :
          "";

        if (
          purchaseToken.length === 0 ||
        purchaseToken.length > 4096
        ) {
          throw new HttpsError(
              "invalid-argument",
              "Invalid Google Play purchase token.",
          );
        }

        const uid = request.auth.uid;

        const expectedAccountId = crypto
            .createHash("sha256")
            .update(uid, "utf8")
            .digest("hex");

        try {
          return await db.runTransaction(async (transaction) => {
          await assertAccountNotDeletingInTransaction(transaction, uid, db);
          const userAccessReference = getUserAccessReference(uid);
          const accessSnapshot = await transaction.get(userAccessReference);
          const response =
      await androidPublisher.purchases.subscriptionsv2.get({
        packageName: GOOGLE_PLAY_PACKAGE_NAME,
        token: purchaseToken,
      });

          const subscription = response.data;

          const externalAccountIdentifiers =
    subscription.externalAccountIdentifiers;

          const obfuscatedExternalAccountId =
    externalAccountIdentifiers &&
    typeof externalAccountIdentifiers.obfuscatedExternalAccountId ===
      "string" ?
      externalAccountIdentifiers.obfuscatedExternalAccountId :
      null;

          if (
            obfuscatedExternalAccountId !== expectedAccountId
          ) {
            throw new HttpsError(
                "permission-denied",
                "Google Play purchase does not belong to this account.",
            );
          }

          const lineItems =
          Array.isArray(subscription.lineItems) ?
            subscription.lineItems :
            [];

          const premiumLineItem =
          lineItems.find(
              (lineItem) =>
                lineItem &&
                lineItem.productId === GOOGLE_PLAY_PRODUCT_ID,
          );

          if (!premiumLineItem) {
            throw new HttpsError(
                "failed-precondition",
                "Purchase does not belong to FilaLog Premium.",
            );
          }

          const subscriptionState =
          typeof subscription.subscriptionState === "string" ?
            subscription.subscriptionState :
            "";

          if (
            !GOOGLE_PLAY_ENTITLED_STATES.has(
                subscriptionState,
            )
          ) {
            throw new HttpsError(
                "failed-precondition",
                "Google Play subscription is not active.",
            );
          }

          const expiryTime =
          typeof premiumLineItem.expiryTime === "string" ?
            premiumLineItem.expiryTime :
            null;

          const expiryTimestamp =
          expiryTime ?
            Date.parse(expiryTime) :
            Number.NaN;

          if (
            !Number.isFinite(expiryTimestamp) ||
          expiryTimestamp <= Date.now()
          ) {
            throw new HttpsError(
                "failed-precondition",
                "Google Play subscription has expired.",
            );
          }

          const offerDetails =
          premiumLineItem.offerDetails &&
          typeof premiumLineItem.offerDetails === "object" ?
            premiumLineItem.offerDetails :
            null;

          const basePlanId =
          offerDetails &&
          typeof offerDetails.basePlanId === "string" ?
            offerDetails.basePlanId :
            null;

          if (
            basePlanId !== GOOGLE_PLAY_MONTHLY_BASE_PLAN_ID &&
          basePlanId !== GOOGLE_PLAY_YEARLY_BASE_PLAN_ID
          ) {
            throw new HttpsError(
                "failed-precondition",
                "Unsupported Google Play base plan.",
            );
          }

          const planType =
          basePlanId === GOOGLE_PLAY_MONTHLY_BASE_PLAN_ID ?
            "monthly" :
            "yearly";

          const purchaseTokenHash = crypto
              .createHash("sha256")
              .update(purchaseToken, "utf8")
              .digest("hex");

          const googlePlaySubscriptionReference = db
              .collection("googlePlaySubscriptions")
              .doc(purchaseTokenHash);

          const googlePlayPurchaseReference = db
              .collection("purchaseAnalytics")
              .doc(`google_play_${purchaseTokenHash}`);


            const existingSubscription =
                    await transaction.get(
                        googlePlaySubscriptionReference,
                    );

            const existingPurchase =
                    await transaction.get(
                        googlePlayPurchaseReference,
                    );

            if (existingPurchase.exists) {
              const existingPurchaseData =
                      existingPurchase.data();

              if (
                existingPurchaseData &&
                    typeof existingPurchaseData.uid === "string" &&
                    existingPurchaseData.uid !== uid
              ) {
                throw new HttpsError(
                    "permission-denied",
                    "Google Play purchase is already linked to another account.",
                );
              }
            }

            if (existingSubscription.exists) {
              const existingData =
              existingSubscription.data();

              if (
                existingData &&
              typeof existingData.uid === "string" &&
              existingData.uid !== uid
              ) {
                throw new HttpsError(
                    "permission-denied",
                    "Google Play purchase is already linked to another account.",
                );
              }
            }

            const mappings = await transaction.get(db.collection("googlePlaySubscriptions").where("uid", "==", uid));
            const current = {uid, productId: GOOGLE_PLAY_PRODUCT_ID, basePlanId,
              subscriptionState, expiryTime, acknowledgementState: subscription.acknowledgementState || null};
            transaction.set(
                googlePlaySubscriptionReference,
                {
                  uid,
                  productId: GOOGLE_PLAY_PRODUCT_ID,
                  basePlanId,
                  subscriptionState,
                  expiryTime,
                  acknowledgementState:
                  subscription.acknowledgementState || null,
                  updatedAt: FieldValue.serverTimestamp(),
                },
                {
                  merge: true,
                },
            );

            const testPurchase = subscription.testPurchase != null;
            if (!existingPurchase.exists) {
              transaction.set(
                  googlePlayPurchaseReference,
                  {
                    uid,
                    provider: "google_play",
                    testPurchase,
                    plan: planType,
                    amount:
                      planType === "monthly" ?
                        GOOGLE_PLAY_MONTHLY_AMOUNT_CENTS :
                        GOOGLE_PLAY_YEARLY_AMOUNT_CENTS,
                    currency: GOOGLE_PLAY_CURRENCY_CODE,
                    purchaseTokenHash,
                    productId: GOOGLE_PLAY_PRODUCT_ID,
                    basePlanId,
                    purchasedAt:
                      FieldValue.serverTimestamp(),
                  },
              );
              if (!testPurchase) {
                recordServerEvent(transaction, {
                  eventName: "premium_purchase_completed", platform: "android", uid,
                });
              }
            } else if (existingPurchase.data().testPurchase !== testPurchase) {
              transaction.set(googlePlayPurchaseReference, {testPurchase}, {merge: true});
            }

            transaction.set(userAccessReference, entitlementData(mappings, purchaseTokenHash,
                current, accessSnapshot.data(), FieldValue), {merge: true});
            return {verified: true, premiumActive: true, planType, subscriptionState, expiryTime};
          });
        } catch (error) {
          if (error instanceof HttpsError) {
            throw error;
          }

          logger.error("Google Play subscription verification failed", {status: safeHttpStatus(error)});

          throw new HttpsError(
              "internal",
              "Google Play subscription verification failed.",
          );
        }
      },
  );

  /**
   * Empfängt Google-Play-Entwicklerbenachrichtigungen in Echtzeit.
   *
   * RTDN enthält nur den Hinweis auf eine Statusänderung.
   * Der aktuelle Abozustand wird deshalb anschließend über
   * purchases.subscriptionsv2.get direkt bei Google Play geladen.
   */
  const googlePlayRtdn = onMessagePublished(
      {
        topic: "filalog-google-play-rtdn",
        region: "europe-west1",
        serviceAccount:
        "filalog-play-billing@filament-manager-7d123.iam.gserviceaccount.com",
      },
      async (event) => {
        const message = event.data &&
        event.data.message ?
          event.data.message :
          null;

        let notification;
        try {
          notification = message?.json;
        } catch (_) {
          logger.warn("Google Play RTDN ignored: invalid payload");
          return;
        }

        if (!notification || typeof notification !== "object" || Array.isArray(notification)) {
          logger.warn("Google Play RTDN ignored: invalid payload");

          return;
        }

        if (
          notification.packageName !==
        GOOGLE_PLAY_PACKAGE_NAME
        ) {
          logger.warn("Google Play RTDN ignored: unexpected package");

          return;
        }

        if (
          notification.testNotification &&
        typeof notification.testNotification === "object"
        ) {
          logger.info("Google Play RTDN test notification received");

          return;
        }

        const subscriptionNotification = notification.subscriptionNotification;
        const voided = notification.voidedPurchaseNotification;
        // Product type 1 identifies subscriptions. Refunds alone do not
        // establish revocation; the current Play subscription is authoritative.
        const isVoidedSubscription = voided?.productType === 1;
        const source = subscriptionNotification || (isVoidedSubscription ? voided : null);
        if (!source || typeof source !== "object") return;
        const purchaseToken = typeof source.purchaseToken === "string" ?
          source.purchaseToken.trim() : "";
        const notificationType = Number.isInteger(source.notificationType) ?
          source.notificationType : null;

        if (
          purchaseToken.length === 0 ||
        purchaseToken.length > 4096
        ) {
          logger.warn("Google Play RTDN ignored: invalid purchase token");

          return;
        }

        const purchaseTokenHash = crypto
            .createHash("sha256")
            .update(purchaseToken, "utf8")
            .digest("hex");

        const googlePlaySubscriptionReference = db
            .collection("googlePlaySubscriptions")
            .doc(purchaseTokenHash);

        const mappingSnapshot =
        await googlePlaySubscriptionReference.get();

        if (!mappingSnapshot.exists) {
          logger.warn("Google Play RTDN subscription mapping not found");

          return;
        }

        const mappingData =
        mappingSnapshot.data();

        const uid =
        mappingData &&
        typeof mappingData.uid === "string" ?
          mappingData.uid :
          null;

        if (!uid) {
          logger.error("Google Play RTDN mapping has no Firebase UID");

          return;
        }

        await db.runTransaction(async (transaction) => {
          await assertAccountNotDeletingInTransaction(transaction, uid, db);
          const mappingInTransaction = await transaction.get(googlePlaySubscriptionReference);
          if (!mappingInTransaction.exists || mappingInTransaction.data().uid !== uid) return;
          const userAccessReference = getUserAccessReference(uid);
          const accessSnapshot = await transaction.get(userAccessReference);
          const mappings = await transaction.get(db.collection("googlePlaySubscriptions").where("uid", "==", uid));
        let response;
        try {
          response = await androidPublisher.purchases.subscriptionsv2.get({
            packageName: GOOGLE_PLAY_PACKAGE_NAME,
            token: purchaseToken,
          });
        } catch (error) {
          logger.error("Google Play RTDN API request failed", {
            status: safeHttpStatus(error),
          });
          throw new Error("Google Play RTDN API request failed");
        }

        const subscription = response.data;

        const lineItems =
        Array.isArray(subscription.lineItems) ?
          subscription.lineItems :
          [];

        const premiumLineItem =
        lineItems.find(
            (lineItem) =>
              lineItem &&
              lineItem.productId === GOOGLE_PLAY_PRODUCT_ID,
        );

        if (!premiumLineItem) {
          throw new Error(
              "RTDN purchase does not belong to FilaLog Premium",
          );
        }

        const subscriptionState =
        typeof subscription.subscriptionState === "string" ?
          subscription.subscriptionState :
          "";

        const expiryTime =
        typeof premiumLineItem.expiryTime === "string" ?
          premiumLineItem.expiryTime :
          null;

        const offerDetails =
        premiumLineItem.offerDetails &&
        typeof premiumLineItem.offerDetails === "object" ?
          premiumLineItem.offerDetails :
          null;

        const basePlanId =
        offerDetails &&
        typeof offerDetails.basePlanId === "string" ?
          offerDetails.basePlanId :
          null;

        if (
          basePlanId !== GOOGLE_PLAY_MONTHLY_BASE_PLAN_ID &&
        basePlanId !== GOOGLE_PLAY_YEARLY_BASE_PLAN_ID
        ) {
          throw new Error(
              "RTDN contains unsupported Google Play base plan",
          );
        }

              transaction.set(
                  googlePlaySubscriptionReference,
                  {
                    uid,
                    productId:
                    GOOGLE_PLAY_PRODUCT_ID,
                    basePlanId,
                    subscriptionState,
                    expiryTime,
                    acknowledgementState:
                    subscription.acknowledgementState || null,
                    lastNotificationType:
                    notificationType,
                    lastRtdnMessageId:
                    message && message.messageId ?
                      message.messageId :
                      null,
                    updatedAt:
                    FieldValue.serverTimestamp(),
                  },
                  {
                    merge: true,
                  },
              );

              const current = {uid, productId: GOOGLE_PLAY_PRODUCT_ID, basePlanId,
                subscriptionState, expiryTime, acknowledgementState: subscription.acknowledgementState || null};
              transaction.set(userAccessReference, entitlementData(mappings, purchaseTokenHash,
                  current, accessSnapshot.data(), FieldValue), {merge: true});
        });

        logger.info("Google Play RTDN subscription processed");
      },
  );

  return {verifyGooglePlaySubscription, googlePlayRtdn};
}

module.exports = {createGooglePlayBilling};
