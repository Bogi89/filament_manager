const {initializeApp} = require("firebase-admin/app");
const {getAuth} = require("firebase-admin/auth");

const {
  FieldValue,
  getFirestore,
} = require("firebase-admin/firestore");

const {
  HttpsError,
  onCall,
  onRequest,
} = require("firebase-functions/v2/https");

const {
  setGlobalOptions,
} = require("firebase-functions/v2");

const {
  onMessagePublished,
} = require("firebase-functions/v2/pubsub");

const {
  defineSecret,
} = require("firebase-functions/params");

const logger = require("firebase-functions/logger");

const crypto = require("node:crypto");

const {Paddle, Environment} = require("@paddle/paddle-node-sdk");
const {google} = require("googleapis");

initializeApp();

const db = getFirestore();

const {createServerEventRecorder} =
    require("./monitoring_v2/server_events");
const recordServerEvent = createServerEventRecorder(db);

// Legacy-Monitoring bleibt dauerhaft deaktiviert, auch wenn V2 spaeter
// nach Datenschutzfreigabe aktiviert wird. Kein gemeinsamer Schalter.
const isLegacyMonitoringEnabled = () => false;
const {
  assertAccountNotDeletingInTransaction,
} = require("./account_deletion_lock");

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

const googlePlayAuth = new google.auth.GoogleAuth({
  scopes: [
    "https://www.googleapis.com/auth/androidpublisher",
  ],
});

const androidPublisher = google.androidpublisher({
  version: "v3",
  auth: googlePlayAuth,
});

const paypalWebhookId =
    defineSecret("PAYPAL_WEBHOOK_ID");

const paypalClientId =
    defineSecret("PAYPAL_CLIENT_ID");

const paypalClientSecret =
    defineSecret("PAYPAL_CLIENT_SECRET");

const paddleSandboxApiKey =
    defineSecret("PADDLE_API_KEY");

const paddleSandboxWebhookSecret =
    defineSecret("PADDLE_WEBHOOK_SECRET");

const paddleLiveApiKey =
    defineSecret("PADDLE_LIVE_API_KEY");

const paddleLiveWebhookSecret =
    defineSecret("PADDLE_LIVE_WEBHOOK_SECRET");

const PADDLE_SANDBOX_YEARLY_PRICE_ID =
    "pri_01m1d11wsxe99cv3522p6eszj3";

const PADDLE_SANDBOX_PRODUCT_ID =
    "pro_01m1d0mvxnzvjqa2qnmzmxb9zp";

const PADDLE_LIVE_YEARLY_PRICE_ID =
    "pri_01m25gb3x18a0n7h758facnr3f";

const PADDLE_LIVE_PRODUCT_ID =
    "pro_01m25fww5e3177g7p94jxv4qrt";

const PAYPAL_API_BASE_URL =
    "https://api-m.paypal.com";

const PAYPAL_MONTHLY_PLAN_ID =
    "P-4K319853GS1698522NKHBTJA";

const PAYPAL_YEARLY_PLAN_ID =
    "P-0B954851GR4992613NKHBUAQ";

const PAYPAL_PLAN_IDS = Object.freeze({
  monthly: PAYPAL_MONTHLY_PLAN_ID,
  yearly: PAYPAL_YEARLY_PLAN_ID,
});

const SUBSCRIPTION_EVENT_TYPES = new Set([
  "BILLING.SUBSCRIPTION.ACTIVATED",
  "BILLING.SUBSCRIPTION.CANCELLED",
  "BILLING.SUBSCRIPTION.EXPIRED",
  "BILLING.SUBSCRIPTION.PAYMENT.FAILED",
  "BILLING.SUBSCRIPTION.SUSPENDED",
]);

const PAYMENT_EVENT_TYPES = new Set([
  "PAYMENT.CAPTURE.COMPLETED",
  "PAYMENT.CAPTURE.REFUNDED",
  "PAYMENT.CAPTURE.REVERSED",
  "PAYMENT.SALE.COMPLETED",
  "PAYMENT.SALE.REFUNDED",
  "PAYMENT.SALE.REVERSED",
]);

const SUPPORTED_EVENT_TYPES = new Set([
  ...SUBSCRIPTION_EVENT_TYPES,
  ...PAYMENT_EVENT_TYPES,
]);

setGlobalOptions({
  maxInstances: 10,
});

/**
 * Erstellt die Firestore-Referenz für die Access-Daten eines Benutzers.
 *
 * @param {string} uid Firebase User-ID.
 * @return {FirebaseFirestore.DocumentReference} Firestore-Referenz.
 */
function getUserAccessReference(uid) {
  return db
      .collection("users")
      .doc(uid)
      .collection("appData")
      .doc("main");
}

/**
 * Erfasst einen anonymen Start des FilaLog-Gastmodus.
 *
 * Der Client übermittelt ausschließlich eine zufällige anonyme Gast-ID
 * und die Plattform.
 */
exports.trackGuestStart = onCall(
    {
      region: "europe-west1",
    },
    async (request) => {
      // Monitoring deaktiviert: keine Nutzerdaten schreiben.
      if (!isLegacyMonitoringEnabled()) {
        return {recorded: false, disabled: true};
      }

      const guestId = request.data && request.data.guestId;
      const platform = request.data && request.data.platform;

      const allowedPlatforms = new Set([
        "web",
        "android",
        "ios",
        "windows",
        "macos",
        "linux",
        "fuchsia",
      ]);

      if (
        typeof guestId !== "string" ||
      !/^[a-f0-9]{32}$/.test(guestId)
      ) {
        throw new HttpsError(
            "invalid-argument",
            "Invalid guest ID.",
        );
      }

      if (
        typeof platform !== "string" ||
      !allowedPlatforms.has(platform)
      ) {
        throw new HttpsError(
            "invalid-argument",
            "Invalid platform.",
        );
      }

      const guestReference = db
          .collection("guestAnalytics")
          .doc(guestId);

      await db.runTransaction(async (transaction) => {
        const snapshot = await transaction.get(guestReference);

        if (!snapshot.exists) {
          transaction.set(guestReference, {
            firstStartedAt: FieldValue.serverTimestamp(),
            lastStartedAt: FieldValue.serverTimestamp(),
            startCount: 1,
            platform,
          });

          return;
        }

        transaction.update(guestReference, {
          lastStartedAt: FieldValue.serverTimestamp(),
          startCount: FieldValue.increment(1),
          platform,
        });
      });

      return {
        recorded: true,
      };
    },
);


/**
 * Registriert eine fehlende Gastinstallation nachträglich.
 *
 * Bereits vorhandene Gäste bleiben unverändert.
 * Die bisherigen Start- und Aktivitätszähler werden nicht erhöht.
 */
exports.ensureGuestRegistered = onCall(
    {
      region: "europe-west1",
    },
    async (request) => {
      // Monitoring deaktiviert: keine Nutzerdaten schreiben.
      if (!isLegacyMonitoringEnabled()) {
        return {recorded: false, disabled: true};
      }

      const guestId = request.data && request.data.guestId;
      const platform = request.data && request.data.platform;

      const allowedPlatforms = new Set([
        "web",
        "android",
        "ios",
        "windows",
        "macos",
        "linux",
        "fuchsia",
      ]);

      if (
        typeof guestId !== "string" ||
      !/^[a-f0-9]{32}$/.test(guestId)
      ) {
        throw new HttpsError(
            "invalid-argument",
            "Invalid guest ID.",
        );
      }

      if (
        typeof platform !== "string" ||
      !allowedPlatforms.has(platform)
      ) {
        throw new HttpsError(
            "invalid-argument",
            "Invalid platform.",
        );
      }

      const guestReference = db
          .collection("guestAnalytics")
          .doc(guestId);

      let created = false;

      await db.runTransaction(async (transaction) => {
        const snapshot = await transaction.get(guestReference);

        if (snapshot.exists) {
          return;
        }

        transaction.set(guestReference, {
          firstStartedAt: FieldValue.serverTimestamp(),
          lastStartedAt: FieldValue.serverTimestamp(),
          startCount: 1,
          platform,
        });

        created = true;
      });

      return {
        recorded: true,
        created,
      };
    },
);


/**
 * Erfasst einen anonymen App-Start eines bereits aktiven Gastnutzers.
 *
 * Der Client übermittelt ausschließlich die bereits vorhandene
 * zufällige anonyme Gast-ID und die Plattform.
 */
exports.trackGuestActivity = onCall(
    {
      region: "europe-west1",
    },
    async (request) => {
      // Monitoring deaktiviert: keine Nutzerdaten schreiben.
      if (!isLegacyMonitoringEnabled()) {
        return {recorded: false, disabled: true};
      }

      const guestId = request.data && request.data.guestId;
      const platform = request.data && request.data.platform;

      const allowedPlatforms = new Set([
        "web",
        "android",
        "ios",
        "windows",
        "macos",
        "linux",
        "fuchsia",
      ]);

      if (
        typeof guestId !== "string" ||
      !/^[a-f0-9]{32}$/.test(guestId)
      ) {
        throw new HttpsError(
            "invalid-argument",
            "Invalid guest ID.",
        );
      }

      if (
        typeof platform !== "string" ||
      !allowedPlatforms.has(platform)
      ) {
        throw new HttpsError(
            "invalid-argument",
            "Invalid platform.",
        );
      }

      const guestReference = db
          .collection("guestAnalytics")
          .doc(guestId);

      await db.runTransaction(async (transaction) => {
        const snapshot = await transaction.get(guestReference);

        // Activity darf keinen neuen Gast erzeugen.
        // Ein Gast muss zuvor über trackGuestStart registriert worden sein.
        if (!snapshot.exists) {
          return;
        }

        transaction.update(guestReference, {
          lastActiveAt: FieldValue.serverTimestamp(),
          appStartCount: FieldValue.increment(1),
          platform,
        });
      });

      return {
        recorded: true,
      };
    },
);


/**
 * Erfasst, ob ein bereits bekannter Gast Filamente gespeichert hat.
 *
 * Es werden keine Filamentdaten übertragen, sondern ausschließlich
 * eine anonyme Gast-ID und der Bestandsstatus.
 *
 * Bestehende Gaststatistiken bleiben unverändert.
 */

exports.trackGuestFilamentStatus = onCall(
    {
      region: "europe-west1",
    },
    async (request) => {
      // Monitoring deaktiviert: keine Nutzerdaten schreiben.
      if (!isLegacyMonitoringEnabled()) {
        return {recorded: false, disabled: true};
      }

      const guestId = request.data && request.data.guestId;
      const hasFilaments = request.data && request.data.hasFilaments;

      if (
        typeof guestId !== "string" ||
      !/^[a-f0-9]{32}$/.test(guestId)
      ) {
        throw new HttpsError(
            "invalid-argument",
            "Invalid guest ID.",
        );
      }

      if (typeof hasFilaments !== "boolean") {
        throw new HttpsError(
            "invalid-argument",
            "Invalid filament status.",
        );
      }

      const guestReference = db
          .collection("guestAnalytics")
          .doc(guestId);

      const recorded = await db.runTransaction(async (transaction) => {
        const snapshot = await transaction.get(guestReference);

        // Keine neuen Gastinstallationen erzeugen.
        if (!snapshot.exists) {
          return false;
        }

        // Aktuellen Filamentbestand des Gastes speichern.
        transaction.update(guestReference, {
          hasFilaments,
          filamentStatusUpdatedAt:
                    FieldValue.serverTimestamp(),
        });

        return true;
      });

      return {
        recorded,
      };
    },
);


/**
 * Erfasst den App-Start eines angemeldeten FilaLog-Benutzers.
 *
 * Die Benutzer-ID stammt ausschließlich aus Firebase Authentication.
 * Bestehende App- und Premium-Daten werden nicht verändert.
 */
exports.trackRegisteredUserActivity = onCall(
    {
      region: "europe-west1",
    },
    async (request) => {
      // Monitoring deaktiviert: keine Nutzerdaten schreiben.
      if (!isLegacyMonitoringEnabled()) {
        return {recorded: false, disabled: true};
      }

      if (!request.auth) {
        throw new HttpsError(
            "unauthenticated",
            "Authentication required.",
        );
      }

      const uid = request.auth.uid;

      const activityReference = db
          .collection("users")
          .doc(uid)
          .collection("monitoring")
          .doc("activity");

      await db.runTransaction(async (transaction) => {
        await assertAccountNotDeletingInTransaction(transaction, uid, db);
        transaction.set(activityReference, {
          lastActiveAt: FieldValue.serverTimestamp(),
          appStartCount: FieldValue.increment(1),
        }, {merge: true});
      });

      return {
        recorded: true,
      };
    },
);

/**
 * Prüft einen Google-Play-Kauftoken serverseitig und aktiviert
 * FilaLog Premium ausschließlich nach erfolgreicher Play-Verifizierung.
 */
exports.verifyGooglePlaySubscription = onCall(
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

        const userAccessReference =
            getUserAccessReference(uid);

        await db.runTransaction(async (transaction) => {
          await assertAccountNotDeletingInTransaction(transaction, uid, db);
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

          if (!existingPurchase.exists) {
            transaction.set(
                googlePlayPurchaseReference,
                {
                  uid,
                  provider: "google_play",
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
          }

          transaction.set(
              userAccessReference,
              {
                premiumActive: true,
                premiumProvider: "google_play",
                premiumPlan: planType,

                googlePlayProductId:
                GOOGLE_PLAY_PRODUCT_ID,

                googlePlayBasePlanId:
                basePlanId,

                googlePlaySubscriptionState:
                subscriptionState,

                googlePlayExpiryTime:
                expiryTime,

                googlePlayAcknowledgementState:
                subscription.acknowledgementState || null,

                googlePlayPurchaseTokenHash:
                purchaseTokenHash,

                googlePlayUpdatedAt:
                FieldValue.serverTimestamp(),
              },
              {
                merge: true,
              },
          );
        });

        logger.info(
            "FilaLog Google Play subscription verified",
            {
              uid,
              productId: GOOGLE_PLAY_PRODUCT_ID,
              basePlanId,
              subscriptionState,
              expiryTime,
            },
        );

        return {
          verified: true,
          premiumActive: true,
          planType,
          subscriptionState,
          expiryTime,
        };
      } catch (error) {
        if (error instanceof HttpsError) {
          throw error;
        }

        logger.error(
            "Google Play subscription verification failed",
            {
              uid,
              message:
              error instanceof Error ?
                error.message :
                "Unknown error",
              code:
              error && typeof error === "object" ?
                error.code || null :
                null,
              status:
                error &&
                typeof error === "object" &&
                error.response ?
                  error.response.status || null :
                  null,
              responseData:
                error &&
                typeof error === "object" &&
                error.response ?
                  error.response.data || null :
                  null,
            },
        );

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
exports.googlePlayRtdn = onMessagePublished(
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

      const notification =
      message &&
      message.json &&
      typeof message.json === "object" ?
        message.json :
        null;

      if (!notification) {
        logger.warn(
            "Google Play RTDN ignored: invalid payload",
            {
              messageId:
              message && message.messageId ?
                message.messageId :
                null,
            },
        );

        return;
      }

      if (
        notification.packageName !==
      GOOGLE_PLAY_PACKAGE_NAME
      ) {
        logger.warn(
            "Google Play RTDN ignored: unexpected package",
            {
              packageName:
              notification.packageName || null,
            },
        );

        return;
      }

      if (
        notification.testNotification &&
      typeof notification.testNotification === "object"
      ) {
        logger.info(
            "Google Play RTDN test notification received",
            {
              messageId:
              message && message.messageId ?
                message.messageId :
                null,
            },
        );

        return;
      }

      const subscriptionNotification =
      notification.subscriptionNotification &&
      typeof notification.subscriptionNotification === "object" ?
        notification.subscriptionNotification :
        null;

      if (!subscriptionNotification) {
        logger.info(
            "Google Play RTDN ignored: not a subscription notification",
            {
              messageId:
              message && message.messageId ?
                message.messageId :
                null,
            },
        );

        return;
      }

      const purchaseToken =
      typeof subscriptionNotification.purchaseToken === "string" ?
        subscriptionNotification.purchaseToken.trim() :
        "";

      const notificationType =
      Number.isInteger(
          subscriptionNotification.notificationType,
      ) ?
        subscriptionNotification.notificationType :
        null;

      if (
        purchaseToken.length === 0 ||
      purchaseToken.length > 4096
      ) {
        logger.warn(
            "Google Play RTDN ignored: invalid purchase token",
            {
              notificationType,
            },
        );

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
        logger.warn(
            "Google Play RTDN subscription mapping not found",
            {
              purchaseTokenHash,
              notificationType,
            },
        );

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
        logger.error(
            "Google Play RTDN mapping has no Firebase UID",
            {
              purchaseTokenHash,
              notificationType,
            },
        );

        return;
      }

      const response =
      await androidPublisher.purchases.subscriptionsv2.get({
        packageName: GOOGLE_PLAY_PACKAGE_NAME,
        token: purchaseToken,
      });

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

      const planType =
      basePlanId === GOOGLE_PLAY_MONTHLY_BASE_PLAN_ID ?
        "monthly" :
        "yearly";

      const expiryTimestamp =
      expiryTime ?
        Date.parse(expiryTime) :
        Number.NaN;

      const premiumActive =
      GOOGLE_PLAY_ENTITLED_STATES.has(
          subscriptionState,
      ) &&
      Number.isFinite(expiryTimestamp) &&
      expiryTimestamp > Date.now();

      const userAccessReference =
      getUserAccessReference(uid);

      await db.runTransaction(
          async (transaction) => {
            await assertAccountNotDeletingInTransaction(transaction, uid, db);
            const mappingInTransaction = await transaction.get(
                googlePlaySubscriptionReference,
            );
            if (!mappingInTransaction.exists ||
                mappingInTransaction.data().uid !== uid) {
              throw new Error(
                  "Google Play RTDN subscription ownership conflict",
              );
            }
            const accessSnapshot =
            await transaction.get(
                userAccessReference,
            );

            const accessData =
            accessSnapshot.exists ?
              accessSnapshot.data() :
              null;

            const currentProvider =
            accessData &&
            typeof accessData.premiumProvider === "string" ?
              accessData.premiumProvider :
              null;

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

            const googlePlayData = {
              googlePlayProductId:
              GOOGLE_PLAY_PRODUCT_ID,

              googlePlayBasePlanId:
              basePlanId,

              googlePlaySubscriptionState:
              subscriptionState,

              googlePlayExpiryTime:
              expiryTime,

              googlePlayAcknowledgementState:
              subscription.acknowledgementState || null,

              googlePlayPurchaseTokenHash:
              purchaseTokenHash,

              googlePlayLastNotificationType:
              notificationType,

              googlePlayUpdatedAt:
              FieldValue.serverTimestamp(),
            };

            const paddlePeriodEnd = accessData &&
              typeof accessData.paddleCurrentPeriodEnd === "string" ?
                Date.parse(accessData.paddleCurrentPeriodEnd) : NaN;
            const paddleEntitled = accessData &&
              accessData.paddleEnvironment === "live" &&
              accessData.paddleSubscriptionStatus === "active" &&
              Number.isFinite(paddlePeriodEnd) &&
              paddlePeriodEnd > Date.now();

            // Google Play and Paddle are independent entitlements.
            // A Play cancellation must never revoke a valid Paddle period.
            googlePlayData.premiumActive = premiumActive || paddleEntitled;
            if (premiumActive) {
              googlePlayData.premiumProvider = "google_play";
              googlePlayData.premiumPlan = planType;
            } else if (paddleEntitled) {
              googlePlayData.premiumProvider = "paddle";
              googlePlayData.premiumPlan = "yearly";
            } else if (
              currentProvider === "google_play" || currentProvider === null
            ) {
              googlePlayData.premiumProvider = "google_play";
            }

            transaction.set(
                userAccessReference,
                googlePlayData,
                {
                  merge: true,
                },
            );
          },
      );

      logger.info(
          "Google Play RTDN subscription processed",
          {
            uid,
            notificationType,
            subscriptionState,
            basePlanId,
            expiryTime,
            premiumActive,
          },
      );
    },
);

/**
 * Initialisiert den 7-Tage-Test für einen angemeldeten Benutzer.
 *
 * Ein vorhandener Teststatus wird niemals überschrieben.
 * Ein übergebener Gast-Teststart darf nicht nach der Erstellung
 * des Firebase-Kontos liegen.
 */
exports.initializeUserTrial = onCall(
    {
      region: "europe-west1",
    },
    async (request) => {
      if (!request.auth) {
        throw new HttpsError(
            "unauthenticated",
            "Authentication required.",
        );
      }

      const uid = request.auth.uid;

      const userRecord =
        await getAuth().getUser(uid);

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

      const reference =
        getUserAccessReference(uid);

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
    },
);

/**
 * Erstellt eine interne Übersicht über die vorhandenen
 * FilaLog-Nutzungs- und Abo-Daten.
 *
 * Diese Funktion ist vorerst ausschließlich für die
 * serverseitige Entwicklung vorgesehen.
 */
// The legacy overview is intentionally disabled. The admin UI uses
// monitoringV2GetOverview, which returns aggregate data only.
exports.getMonitoringOverview = onCall(
    {region: "europe-west1"},
    async () => {
      throw new HttpsError(
          "failed-precondition",
          "Legacy monitoring overview is disabled.",
      );
    },
);

/**
 * Holt ein OAuth-Access-Token von der PayPal-Live-API.
 *
 * @return {Promise<string>} Gültiges PayPal Access Token.
 */
async function getPayPalAccessToken() {
  const clientId = paypalClientId.value();
  const clientSecret = paypalClientSecret.value();

  if (!clientId || !clientSecret) {
    throw new Error(
        "PayPal client credentials are missing",
    );
  }

  const credentials = Buffer.from(
      `${clientId}:${clientSecret}`,
  ).toString("base64");

  const apiResponse = await fetch(
      `${PAYPAL_API_BASE_URL}/v1/oauth2/token`,
      {
        method: "POST",
        headers: {
          "Authorization": `Basic ${credentials}`,
          "Content-Type":
              "application/x-www-form-urlencoded",
        },
        body: "grant_type=client_credentials",
      },
  );

  if (!apiResponse.ok) {
    const responseText =
        await apiResponse.text();

    logger.error(
        "Failed to obtain PayPal access token",
        {
          status: apiResponse.status,
          response: responseText,
        },
    );

    throw new Error(
        "PayPal access token request failed",
    );
  }

  const data = await apiResponse.json();

  if (
    !data ||
    typeof data.access_token !== "string" ||
    data.access_token.length === 0
  ) {
    throw new Error(
        "PayPal access token missing",
    );
  }

  return data.access_token;
}

/**
 * Führt einen authentifizierten Request an die PayPal-Live-API aus.
 *
 * @param {string} path API-Pfad.
 * @param {object} options Fetch-Optionen.
 * @return {Promise<object>} PayPal JSON-Antwort.
 */
async function payPalRequest(
    path,
    options = {},
) {
  const accessToken =
      await getPayPalAccessToken();

  const headers = {
    "Authorization": `Bearer ${accessToken}`,
    "Content-Type": "application/json",
    ...(options.headers || {}),
  };

  const apiResponse = await fetch(
      `${PAYPAL_API_BASE_URL}${path}`,
      {
        ...options,
        headers,
      },
  );

  const responseText =
      await apiResponse.text();

  let data = null;

  if (responseText) {
    try {
      data = JSON.parse(responseText);
    } catch (_) {
      data = {
        rawResponse: responseText,
      };
    }
  }

  if (!apiResponse.ok) {
    logger.error(
        "PayPal API request failed",
        {
          path,
          status: apiResponse.status,
          response: data,
        },
    );

    throw new Error(
        `PayPal API request failed: ${apiResponse.status}`,
    );
  }

  return data || {};
}

/**
 * Liest einen erforderlichen HTTP-Header aus dem Request.
 *
 * @param {object} request Eingehender HTTP-Request.
 * @param {string} headerName Name des benötigten Headers.
 * @return {string} Header-Wert.
 */
function getRequiredHeader(
    request,
    headerName,
) {
  const value =
      request.get(headerName);

  if (!value) {
    throw new Error(
        `Missing PayPal header: ${headerName}`,
    );
  }

  return value;
}

/**
 * Verifiziert einen eingehenden PayPal-Webhook.
 *
 * @param {object} request Eingehender HTTP-Request.
 * @param {object} webhookEvent PayPal-WebHook-Event.
 * @return {Promise<boolean>} True bei gültiger Signatur.
 */
async function verifyPayPalWebhook(
    request,
    webhookEvent,
) {
  const transmissionId =
      getRequiredHeader(
          request,
          "paypal-transmission-id",
      );

  const transmissionTime =
      getRequiredHeader(
          request,
          "paypal-transmission-time",
      );

  const transmissionSignature =
      getRequiredHeader(
          request,
          "paypal-transmission-sig",
      );

  const certificateUrl =
      getRequiredHeader(
          request,
          "paypal-cert-url",
      );

  const authenticationAlgorithm =
      getRequiredHeader(
          request,
          "paypal-auth-algo",
      );

  const accessToken =
      await getPayPalAccessToken();

  const verificationResponse =
      await fetch(
          `${PAYPAL_API_BASE_URL}` +
          "/v1/notifications/" +
          "verify-webhook-signature",
          {
            method: "POST",
            headers: {
              "Authorization":
                  `Bearer ${accessToken}`,
              "Content-Type":
                  "application/json",
            },
            body: JSON.stringify({
              auth_algo:
                  authenticationAlgorithm,
              cert_url:
                  certificateUrl,
              transmission_id:
                  transmissionId,
              transmission_sig:
                  transmissionSignature,
              transmission_time:
                  transmissionTime,
              webhook_id:
                  paypalWebhookId.value(),
              webhook_event:
                  webhookEvent,
            }),
          },
      );

  if (!verificationResponse.ok) {
    const responseText =
        await verificationResponse.text();

    logger.error(
        "PayPal webhook verification request failed",
        {
          status:
              verificationResponse.status,
          response:
              responseText,
        },
    );

    return false;
  }

  const verificationData =
      await verificationResponse.json();

  return verificationData.verification_status ===
      "SUCCESS";
}

/**
 * Prüft, ob eine übergebene Plan-ID zu FilaLog gehört.
 *
 * @param {string} planId PayPal Plan-ID.
 * @return {boolean} True bei erlaubtem FilaLog-Plan.
 */
function isSupportedPlanId(planId) {
  return planId ===
          PAYPAL_MONTHLY_PLAN_ID ||
      planId ===
          PAYPAL_YEARLY_PLAN_ID;
}

/**
 * Ermittelt den internen Plannamen anhand der PayPal Plan-ID.
 *
 * @param {string} planId PayPal Plan-ID.
 * @return {string|null} monthly, yearly oder null.
 */
function getPlanTypeFromId(planId) {
  if (planId === PAYPAL_MONTHLY_PLAN_ID) {
    return "monthly";
  }

  if (planId === PAYPAL_YEARLY_PLAN_ID) {
    return "yearly";
  }

  return null;
}

/**
 * Lädt ein PayPal-Abonnement.
 *
 * @param {string} subscriptionId PayPal Subscription-ID.
 * @return {Promise<object>} Subscription-Daten.
 */
async function getPayPalSubscription(
    subscriptionId,
) {
  return payPalRequest(
      `/v1/billing/subscriptions/${subscriptionId}`,
      {
        method: "GET",
      },
  );
}

/**
 * Sucht die Firebase-UID anhand einer gespeicherten Subscription-ID.
 *
 * @param {string} subscriptionId PayPal Subscription-ID.
 * @return {Promise<string|null>} UID oder null.
 */
async function findUidBySubscriptionId(
    subscriptionId,
) {
  const snapshot = await db
      .collectionGroup("appData")
      .where(
          "paypalSubscriptionId",
          "==",
          subscriptionId,
      )
      .limit(1)
      .get();

  if (snapshot.empty) {
    return null;
  }

  const document =
      snapshot.docs[0];

  const userDocument =
      document.ref.parent.parent;

  if (!userDocument) {
    return null;
  }

  return userDocument.id;
}

/**
 * Ermittelt die Firebase-UID für ein Subscription-Webhook.
 *
 * @param {object} resource PayPal Webhook-Resource.
 * @return {Promise<string|null>} Firebase UID oder null.
 */
async function resolveUidForSubscription(
    resource,
) {
  if (
    resource &&
    typeof resource.custom_id === "string" &&
    resource.custom_id.length > 0
  ) {
    return resource.custom_id;
  }

  const subscriptionId =
      resource &&
      typeof resource.id === "string" ?
        resource.id :
        null;

  if (!subscriptionId) {
    return null;
  }

  const mappedUid =
      await findUidBySubscriptionId(
          subscriptionId,
      );

  if (mappedUid) {
    return mappedUid;
  }

  try {
    const subscription =
        await getPayPalSubscription(
            subscriptionId,
        );

    if (
      typeof subscription.custom_id === "string" &&
      subscription.custom_id.length > 0
    ) {
      return subscription.custom_id;
    }
  } catch (error) {
    logger.warn(
        "Could not resolve PayPal subscription owner",
        {
          subscriptionId,
          message:
              error instanceof Error ?
                error.message :
                "Unknown error",
        },
    );
  }

  return null;
}

/**
 * Verarbeitet ein PayPal Subscription-Event.
 *
 * @param {object} webhookEvent PayPal Webhook-Event.
 * @return {Promise<void>}
 */
async function processSubscriptionEvent(
    webhookEvent,
) {
  const resource =
      webhookEvent.resource || {};

  const eventType =
      webhookEvent.event_type;

  const subscriptionId =
      typeof resource.id === "string" ?
        resource.id :
        null;

  if (!subscriptionId) {
    throw new Error(
        "PayPal subscription ID missing",
    );
  }

  const uid =
      await resolveUidForSubscription(
          resource,
      );

  if (!uid) {
    throw new Error(
        "Firebase user for PayPal subscription not found",
    );
  }

  let planId =
      typeof resource.plan_id === "string" ?
        resource.plan_id :
        null;

  if (!planId) {
    const subscription =
        await getPayPalSubscription(
            subscriptionId,
        );

    planId =
        typeof subscription.plan_id === "string" ?
          subscription.plan_id :
          null;
  }

  if (!planId || !isSupportedPlanId(planId)) {
    throw new Error(
        "Unsupported PayPal subscription plan",
    );
  }

  const reference =
      getUserAccessReference(uid);

  const updateData = {
    paypalSubscriptionId:
        subscriptionId,
    paypalPlanId:
        planId,
    paypalPlanType:
        getPlanTypeFromId(planId),
    paypalLastWebhookEvent:
        eventType,
    paypalLastWebhookEventId:
        webhookEvent.id,
    paypalUpdatedAt:
        FieldValue.serverTimestamp(),
  };

  if (
    eventType ===
    "BILLING.SUBSCRIPTION.ACTIVATED"
  ) {
    updateData.premiumActive = true;
    updateData.paypalSubscriptionStatus =
        "ACTIVE";
    updateData.paypalPaymentFailed = false;
  } else if (
    eventType ===
    "BILLING.SUBSCRIPTION.CANCELLED"
  ) {
    updateData.premiumActive = false;
    updateData.paypalSubscriptionStatus =
        "CANCELLED";
  } else if (
    eventType ===
    "BILLING.SUBSCRIPTION.EXPIRED"
  ) {
    updateData.premiumActive = false;
    updateData.paypalSubscriptionStatus =
        "EXPIRED";
  } else if (
    eventType ===
    "BILLING.SUBSCRIPTION.SUSPENDED"
  ) {
    updateData.premiumActive = false;
    updateData.paypalSubscriptionStatus =
        "SUSPENDED";
  } else if (
    eventType ===
    "BILLING.SUBSCRIPTION.PAYMENT.FAILED"
  ) {
    updateData.paypalPaymentFailed = true;
    updateData.paypalSubscriptionStatus =
        typeof resource.status === "string" ?
          resource.status :
          "PAYMENT_FAILED";
  }

  await db.runTransaction(async (transaction) => {
    await assertAccountNotDeletingInTransaction(transaction, uid, db);
    transaction.set(reference,
        updateData,
        {
          merge: true,
        },
    );
  });

  logger.info(
      "FilaLog premium status updated",
      {
        uid,
        eventType,
        subscriptionId,
        planId,
        premiumActive:
            updateData.premiumActive,
      },
  );
}

/**
 * Reserviert ein PayPal Webhook-Event zur einmaligen Verarbeitung.
 *
 * @param {string} eventId PayPal Event-ID.
 * @param {string} eventType PayPal Event-Typ.
 * @return {Promise<boolean>} True bei neuer Reservierung.
 */
async function reserveWebhookEvent(
    eventId,
    eventType,
) {
  const reference = db
      .collection("paypalWebhookEvents")
      .doc(eventId);

  try {
    await reference.create({
      eventType,
      processingStatus: "PROCESSING",
      createdAt:
          FieldValue.serverTimestamp(),
    });

    return true;
  } catch (error) {
    if (
      error &&
      (
        error.code === 6 ||
        error.code === "already-exists"
      )
    ) {
      return false;
    }

    throw error;
  }
}

/**
 * Markiert ein erfolgreich verarbeitetes Webhook-Event.
 *
 * @param {string} eventId PayPal Event-ID.
 * @return {Promise<void>}
 */
async function completeWebhookEvent(
    eventId,
) {
  await db
      .collection("paypalWebhookEvents")
      .doc(eventId)
      .set(
          {
            processingStatus: "COMPLETED",
            completedAt:
                FieldValue.serverTimestamp(),
          },
          {
            merge: true,
          },
      );
}

/**
 * Entfernt eine fehlgeschlagene Webhook-Reservierung.
 *
 * Dadurch darf PayPal das Event später erneut zustellen.
 *
 * @param {string} eventId PayPal Event-ID.
 * @return {Promise<void>}
 */
async function releaseWebhookEvent(
    eventId,
) {
  await db
      .collection("paypalWebhookEvents")
      .doc(eventId)
      .delete();
}

/**
 * Erstellt ein PayPal Live-Abonnement für einen
 * angemeldeten Firebase-Benutzer.
 */
exports.createPayPalSubscription = onCall(
    {
      region: "europe-west1",
      secrets: [
        paypalClientId,
        paypalClientSecret,
      ],
    },
    async (request) => {
      if (!request.auth) {
        throw new HttpsError(
            "unauthenticated",
            "You must be signed in.",
        );
      }

      const planType =
          request.data &&
          typeof request.data.planType === "string" ?
            request.data.planType :
            null;

      const planId =
          planType ?
            PAYPAL_PLAN_IDS[planType] :
            null;

      if (!planId) {
        throw new HttpsError(
            "invalid-argument",
            "Invalid FilaLog subscription plan.",
        );
      }

      const uid =
          request.auth.uid;

      try {
        const subscription =
            await payPalRequest(
                "/v1/billing/subscriptions",
                {
                  method: "POST",
                  headers: {
                    "PayPal-Request-Id":
                        `${uid}-${Date.now()}`,
                  },
                  body: JSON.stringify({
                    plan_id: planId,
                    custom_id: uid,
                    application_context: {
                      brand_name: "FilaLog",
                      user_action:
                          "SUBSCRIBE_NOW",
                      return_url:
                          "https://filament-manager-7d123.web.app",
                      cancel_url:
                          "https://filament-manager-7d123.web.app",
                    },
                  }),
                },
            );

        if (
          !subscription ||
          typeof subscription.id !== "string"
        ) {
          throw new Error(
              "PayPal subscription ID missing",
          );
        }

        const links =
            Array.isArray(subscription.links) ?
              subscription.links :
              [];

        const approvalLink =
            links.find(
                (link) =>
                  link &&
                  link.rel === "approve" &&
                  typeof link.href === "string",
            );

        if (!approvalLink) {
          throw new Error(
              "PayPal approval URL missing",
          );
        }

        await db.runTransaction(async (transaction) => {
          await assertAccountNotDeletingInTransaction(transaction, uid, db);
          transaction.set(getUserAccessReference(uid),
              {
                paypalSubscriptionId:
                  subscription.id,
                paypalPlanId:
                  planId,
                paypalPlanType:
                  planType,
                paypalSubscriptionStatus:
                  subscription.status ||
                  "APPROVAL_PENDING",
                paypalPaymentFailed:
                  false,
                paypalUpdatedAt:
                  FieldValue.serverTimestamp(),
              },
              {
                merge: true,
              },
          );
        });

        logger.info(
            "PayPal subscription created",
            {
              uid,
              planType,
              planId,
              subscriptionId:
                  subscription.id,
            },
        );

        return {
          subscriptionId:
              subscription.id,
          approvalUrl:
              approvalLink.href,
          planType,
        };
      } catch (error) {
        logger.error(
            "Creating PayPal subscription failed",
            {
              uid,
              planType,
              message:
                  error instanceof Error ?
                    error.message :
                    "Unknown error",
            },
        );

        throw new HttpsError(
            "internal",
            "Could not create PayPal subscription.",
        );
      }
    },
);

/**
 * Empfängt und verifiziert PayPal Live-Webhooks.
 */
exports.paypalWebhook = onRequest(
    {
      region: "europe-west1",
      secrets: [
        paypalWebhookId,
        paypalClientId,
        paypalClientSecret,
      ],
    },
    async (request, response) => {
      if (request.method !== "POST") {
        response.status(405).json({
          error: "Method Not Allowed",
        });
        return;
      }

      const requestBody =
          request.body;

      if (
        !requestBody ||
        typeof requestBody !== "object" ||
        typeof requestBody.id !== "string" ||
        typeof requestBody.event_type !== "string"
      ) {
        response.status(400).json({
          error:
              "Invalid PayPal webhook payload",
        });
        return;
      }

      const eventId =
          requestBody.id;

      const eventType =
          requestBody.event_type;

      let eventReserved = false;

      try {
        const verified =
            await verifyPayPalWebhook(
                request,
                requestBody,
            );

        if (!verified) {
          logger.warn(
              "Rejected unverified PayPal webhook",
              {
                eventId,
                eventType,
              },
          );

          response.status(401).json({
            error:
                "Invalid PayPal webhook signature",
          });
          return;
        }

        if (
          !SUPPORTED_EVENT_TYPES.has(
              eventType,
          )
        ) {
          logger.info(
              "Ignored unsupported PayPal webhook event",
              {
                eventId,
                eventType,
              },
          );

          response.status(200).json({
            received: true,
            ignored: true,
          });
          return;
        }

        eventReserved =
            await reserveWebhookEvent(
                eventId,
                eventType,
            );

        if (!eventReserved) {
          logger.info(
              "Duplicate PayPal webhook ignored",
              {
                eventId,
                eventType,
              },
          );

          response.status(200).json({
            received: true,
            duplicate: true,
          });
          return;
        }

        if (
          SUBSCRIPTION_EVENT_TYPES.has(
              eventType,
          )
        ) {
          await processSubscriptionEvent(
              requestBody,
          );
        } else {
          logger.info(
              "Verified PayPal payment event received",
              {
                eventId,
                eventType,
              },
          );
        }

        await completeWebhookEvent(
            eventId,
        );

        logger.info(
            "Verified PayPal webhook processed",
            {
              eventId,
              eventType,
            },
        );

        response.status(200).json({
          received: true,
          verified: true,
        });
      } catch (error) {
        if (eventReserved) {
          try {
            await releaseWebhookEvent(
                eventId,
            );
          } catch (releaseError) {
            logger.error(
                "Could not release failed webhook event",
                {
                  eventId,
                  message:
                      releaseError instanceof Error ?
                        releaseError.message :
                        "Unknown error",
                },
            );
          }
        }

        logger.error(
            "PayPal webhook processing failed",
            {
              eventId,
              eventType,
              message:
                  error instanceof Error ?
                    error.message :
                    "Unknown error",
            },
        );

        response.status(500).json({
          error:
              "Webhook processing failed",
        });
      }
    },
);

/**
 * Erstellt eine sichere, einmalig verwendbare Referenz für einen
 * Paddle-Checkout.
 *
 * Die Firebase-UID wird ausschließlich aus request.auth übernommen
 * und nicht vom Client übergeben.
 */
exports.createPaddleCheckoutReference = onCall(
    {
      region: "europe-west1",
    },
    async (request) => {
      if (!request.auth) {
        throw new HttpsError(
            "unauthenticated",
            "You must be signed in.",
        );
      }

      const uid = request.auth.uid;

      const reference = db
          .collection("paddleCheckoutReferences")
          .doc();

      await db.runTransaction(async (transaction) => {
        await assertAccountNotDeletingInTransaction(transaction, uid, db);
        transaction.set(reference, {
          uid,
          used: false,
          createdAt: FieldValue.serverTimestamp(),
        });
      });

      logger.info(
          "Paddle checkout reference created",
          {
            uid,
            checkoutReference: reference.id,
          },
      );

      return {
        checkoutReference: reference.id,
      };
    },
);

const {createPaddleWebhookProcessor} = require("./paddle_webhook_processor");
const paddleWebhookProcessor = createPaddleWebhookProcessor({
  db, recordServerEvent, logger,
  prices: {
    live: {
      priceId: PADDLE_LIVE_YEARLY_PRICE_ID,
      productId: PADDLE_LIVE_PRODUCT_ID,
    },
    sandbox: {
      priceId: PADDLE_SANDBOX_YEARLY_PRICE_ID,
      productId: PADDLE_SANDBOX_PRODUCT_ID,
    },
  },
});

/**
 * Empfängt und verifiziert Paddle Sandbox- und Live-Webhooks.
 */
exports.paddleWebhook = onRequest(
    {
      region: "europe-west1",
      secrets: [
        paddleSandboxApiKey,
        paddleSandboxWebhookSecret,
        paddleLiveApiKey,
        paddleLiveWebhookSecret,
      ],
    },
    async (request, response) => {
      if (request.method !== "POST") {
        response.status(405).json({
          error: "Method Not Allowed",
        });
        return;
      }

      const signature =
        request.get("Paddle-Signature");

      if (!signature) {
        logger.warn(
            "Paddle webhook rejected: missing signature",
        );

        response.status(400).json({
          error: "Missing Paddle-Signature header",
        });
        return;
      }

      if (!request.rawBody) {
        logger.error(
            "Paddle webhook rejected: raw body unavailable",
        );

        response.status(400).json({
          error: "Raw request body unavailable",
        });
        return;
      }

      const rawBody =
        request.rawBody.toString("utf8");

      const paddleLive = new Paddle(
          paddleLiveApiKey.value(),
          {
            environment: Environment.production,
          },
      );

      const paddleSandbox = new Paddle(
          paddleSandboxApiKey.value(),
          {
            environment: Environment.sandbox,
          },
      );

      let event;
      let paddleEnvironment;

      try {
        event = await paddleLive.webhooks.unmarshal(
            rawBody,
            paddleLiveWebhookSecret.value(),
            signature,
        );

        paddleEnvironment = "live";
      } catch (liveError) {
        try {
          event = await paddleSandbox.webhooks.unmarshal(
              rawBody,
              paddleSandboxWebhookSecret.value(),
              signature,
          );

          paddleEnvironment = "sandbox";
        } catch (sandboxError) {
          logger.warn(
              "Paddle webhook signature verification failed",
              {
                liveMessage:
                  liveError instanceof Error ?
                    liveError.message :
                    String(liveError),
                sandboxMessage:
                  sandboxError instanceof Error ?
                    sandboxError.message :
                    String(sandboxError),
              },
          );

          response.status(401).json({
            error: "Invalid webhook signature",
          });
          return;
        }
      }

      const eventId =
          typeof event.eventId === "string" ?
            event.eventId :
            null;

      const eventType =
          typeof event.eventType === "string" ?
            event.eventType :
            null;

      if (!eventId || !eventType) {
        logger.error(
            "Verified Paddle webhook missing event metadata",
        );

        response.status(400).json({
          error: "Invalid Paddle webhook event",
        });
        return;
      }

      try {
        const result = await paddleWebhookProcessor.handle(
            event, paddleEnvironment,
        );
        if (result.status === "busy") {
          // Do not acknowledge an in-flight event as completed.
          response.status(503).json({error: "Webhook currently processing"});
          return;
        }
        response.status(200).json({received: true, ...result});
      } catch (error) {
        logger.error("Paddle webhook processing failed", {
          eventId, eventType,
          message: error instanceof Error ? error.message : "Unknown error",
        });
        response.status(500).json({error: "Webhook processing failed"});
      }
    },
);

// FilaLog Monitoring 2.0 - separate, disabled-by-default handlers.
const {createMonitoringFunctions} = require("./monitoring_v2/handlers");
const monitoringV2Functions = createMonitoringFunctions();
exports.monitoringV2TrackEvent = monitoringV2Functions.monitoringV2TrackEvent;
exports.monitoringV2GetOverview = monitoringV2Functions.monitoringV2GetOverview;

// Kontoloeschung: Callable Function (vorerst nicht deployen, bis alle
// Admin-SDK-Schreibpfade und Firestore-Regeln abgesichert sind).
exports.deleteAccount = require("./account_deletion").deleteAccount;

exports.resumeAccountDeletions =
    require("./account_deletion").resumeAccountDeletions;

exports.getAccountDeletionStatus =
    require("./account_deletion").getAccountDeletionStatus;
