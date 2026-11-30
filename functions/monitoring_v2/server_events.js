"use strict";

/**
 * FilaLog Monitoring V2: serverseitige, ausschließlich aggregierte Ereignisse.
 *
 * Diese Funktion wird nur aus bereits verifizierten Backend-Abläufen und
 * innerhalb ihrer bestehenden Firestore-Transaktion aufgerufen.
 * Die aufrufende Funktion verantwortet die einmalige Verarbeitung des
 * Geschäftsereignisses (z. B. anhand einer eindeutigen Kauf-ID).
 */
const {FieldValue} = require("firebase-admin/firestore");
const defaultConfig = require("./config");
const {EVENT_NAMES, isAllowedPlatform} = require("./events");

const SERVER_EVENTS = new Set([
  EVENT_NAMES.REGISTRATION_COMPLETED,
  EVENT_NAMES.EMAIL_VERIFIED,
  EVENT_NAMES.TRIAL_STARTED,
  EVENT_NAMES.TRIAL_EXPIRED,
  EVENT_NAMES.PREMIUM_PURCHASE_COMPLETED,
]);

/**
 * Erstellt einen Helfer für serverseitige Tagesaggregate.
 *
 * @param {FirebaseFirestore.Firestore} db Firestore-Instanz.
 * @param {object} options Austauschbare Abhängigkeiten für lokale Tests.
 * @return {Function} Ereignisfunktion.
 */
function createServerEventRecorder(db, options = {}) {
  if (!db || typeof db.collection !== "function") {
    throw new TypeError("Invalid Firestore instance.");
  }

  const config = options.config || defaultConfig;
  const fieldValue = options.fieldValue || FieldValue;
  const nowProvider = options.nowProvider || (() => new Date());

  if (!config || typeof config.isMonitoringEnabled !== "function" ||
      typeof config.isAdmin !== "function" ||
      !config.COLLECTIONS ||
      typeof config.COLLECTIONS.generations !== "string" ||
      typeof config.MONITORING_GENERATION !== "string" ||
      !(config.MONITORING_START_AT instanceof Date) ||
      !Number.isFinite(config.MONITORING_START_AT.getTime()) ||
      typeof fieldValue.increment !== "function" ||
      typeof fieldValue.serverTimestamp !== "function" ||
      typeof nowProvider !== "function") {
    throw new TypeError("Invalid monitoring dependencies.");
  }

  /**
   * Schreibt einen Tageszähler innerhalb einer vorhandenen Transaktion.
   * Keine eigene Transaktion, keine UID und keine Kauf-ID in Monitoring-Daten.
   *
   * WICHTIG: Nur aufrufen, wenn der Geschäftsfall in derselben Transaktion
   * erstmals verarbeitet wird. Die Funktion bietet keine eigene Deduplizierung.
   *
   * @param {FirebaseFirestore.Transaction} tx Bestehende Transaktion.
   * @param {object} input Vertrauenswürdige Backend-Parameter.
   * @return {object} Aufzeichnungsstatus.
   */
  return function recordServerEvent(tx, input) {
    if (!config.isMonitoringEnabled()) {
      return {recorded: false, reason: "monitoring_disabled"};
    }
    if (!tx || typeof tx.set !== "function") {
      throw new TypeError("Existing Firestore transaction required.");
    }
    if (!input || typeof input !== "object" || Array.isArray(input)) {
      throw new TypeError("Invalid server event input.");
    }
    const keys = Object.keys(input);
    if (keys.some((key) => !["eventName", "platform", "uid"].includes(key))) {
      throw new TypeError("Unexpected server event field.");
    }
    const {eventName, platform, uid} = input;
    if (!SERVER_EVENTS.has(eventName)) {
      throw new TypeError("Unsupported server-only event.");
    }
    if (!isAllowedPlatform(platform)) {
      throw new TypeError("Invalid event platform.");
    }
    if (uid !== undefined && (typeof uid !== "string" || uid.length === 0)) {
      throw new TypeError("Invalid user ID.");
    }
    if (uid !== undefined && config.isAdmin(uid)) {
      return {recorded: false, reason: "administrator_excluded"};
    }

    const now = nowProvider();
    if (!(now instanceof Date) || !Number.isFinite(now.getTime())) {
      throw new Error("Invalid monitoring clock.");
    }
    if (now < config.MONITORING_START_AT) {
      return {recorded: false, reason: "before_monitoring_start"};
    }

    const day = now.toISOString().slice(0, 10);
    const daily = db.collection(config.COLLECTIONS.generations)
        .doc(config.MONITORING_GENERATION)
        .collection("daily")
        .doc(day);

    tx.set(daily, {
      day,
      eventCount: fieldValue.increment(1),
      updatedAt: fieldValue.serverTimestamp(),
      events: {[eventName]: fieldValue.increment(1)},
      platforms: {
        [platform]: {
          totalEvents: fieldValue.increment(1),
          events: {[eventName]: fieldValue.increment(1)},
        },
      },
    }, {merge: true});
    return {recorded: true};
  };
}

module.exports = Object.freeze({createServerEventRecorder});
