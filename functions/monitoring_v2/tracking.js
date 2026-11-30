"use strict";

/**
 * Aggregate-only monitoring.
 * No persistent actor, guest or conversion records.
 */
const crypto = require("node:crypto");
const {FieldValue} = require("firebase-admin/firestore");
const {HttpsError} = require("firebase-functions/v2/https");
const defaultConfig = require("./config");
const {validateEvent} = require("./events");
const {assertAccountNotDeletingInTransaction} =
    require("../account_deletion_lock");

const GUEST_EVENTS = new Set([
  "guest_started", "app_started", "app_resumed", "screen_viewed",
  "registration_opened", "registration_attempted", "filament_added",
  "filament_updated", "filament_deleted", "spool_added", "spool_deleted",
  "calculation_completed", "print_job_save_attempted", "print_job_saved",
  "print_job_save_failed", "print_job_updated", "print_job_deleted",
  "premium_page_opened",
]);
const SERVER_ONLY_EVENTS = new Set([
  "registration_completed", "email_verified", "trial_started",
  "trial_expired", "premium_purchase_completed",
]);
const DEDUP_MS = 48 * 60 * 60 * 1000;
/**
 * Creates a monitoring handler with aggregate-only event storage.
 *
 * @param {FirebaseFirestore.Firestore} db Firestore instance.
 * @param {Object} options Optional dependencies and configuration.
 * @return {Function} Event tracking handler.
 */
function createTrackingHandler(db, options = {}) {
  if (!db || typeof db.collection !== "function" ||
      typeof db.runTransaction !== "function") {
    throw new TypeError("Invalid Firestore instance.");
  }
  const config = options.config || defaultConfig;
  const nowProvider = options.nowProvider || (() => new Date());
  const fieldValue = options.fieldValue || FieldValue;
  if (typeof config.isMonitoringEnabled !== "function" ||
      typeof config.isAdmin !== "function" ||
      typeof fieldValue.increment !== "function" ||
      typeof fieldValue.serverTimestamp !== "function") {
    throw new TypeError("Invalid monitoring dependencies.");
  }
  return async function trackEvent(request) {
    if (!config.isMonitoringEnabled()) {
      return {recorded: false, reason: "monitoring_disabled"};
    }
    let event;
    try {
      event = validateEvent(request && request.data);
    } catch (_) {
      throw new HttpsError("invalid-argument", "Invalid monitoring event.");
    }
    const uid = request && request.auth && request.auth.uid;
    const authenticated = typeof uid === "string" && uid.length > 0;
    if (authenticated && config.isAdmin(uid)) {
      return {recorded: false, reason: "administrator_excluded"};
    }
    if (SERVER_ONLY_EVENTS.has(event.eventName)) {
      return {recorded: false, reason: "server_verified_only"};
    }
    if (!authenticated && !GUEST_EVENTS.has(event.eventName)) {
      throw new HttpsError("unauthenticated", "Authentication required.");
    }
    const now = nowProvider();
    if (!(now instanceof Date) || !Number.isFinite(now.getTime())) {
      throw new Error("Invalid monitoring clock.");
    }
    if (now < config.MONITORING_START_AT) {
      return {recorded: false, reason: "before_monitoring_start"};
    }
    const day = now.toISOString().slice(0, 10);
    const generation = db.collection(config.COLLECTIONS.generations)
        .doc(config.MONITORING_GENERATION);
    const daily = generation.collection("daily").doc(day);
    // Random per-event ID, never mixed with a UID or a guest identifier.
    const dedupId = crypto.createHash("sha256")
        .update(event.eventId, "utf8").digest("hex");
    const dedup = generation.collection("dedup").doc(dedupId);
    const expiresAt = new Date(now.getTime() + DEDUP_MS);
    return db.runTransaction(async (tx) => {
      if (authenticated) {
        try {
          await assertAccountNotDeletingInTransaction(tx, uid, db);
        } catch (error) {
          if (error && error.code === "account-deletion-locked") {
            return {recorded: false, reason: "account_deleting"};
          }
          throw error;
        }
      }
      const previous = await tx.get(dedup);
      if (previous.exists) {
        const previousData = previous.data();
        const previousExpiry = previousData && previousData.expiresAt;
        const expiryMillis = previousExpiry instanceof Date ?
          previousExpiry.getTime() :
          previousExpiry && typeof previousExpiry.toMillis === "function" ?
            previousExpiry.toMillis() : NaN;
        // Firestore TTL is asynchronous. Expired dedup documents must not
        // suppress a legitimate event forever while deletion is pending.
        // Invalid/missing expiry stays blocked to prevent replay abuse.
        if (!Number.isFinite(expiryMillis) || expiryMillis > now.getTime()) {
          return {recorded: false, duplicate: true};
        }
      }
      // Enable Firestore TTL for dedup.expiresAt before rollout.
      const dedupData = {expiresAt, createdAt: fieldValue.serverTimestamp()};
      if (previous.exists) {
        tx.set(dedup, dedupData);
      } else {
        tx.create(dedup, dedupData);
      }
      const update = {
        day,
        eventCount: fieldValue.increment(1),
        updatedAt: fieldValue.serverTimestamp(),
        events: {[event.eventName]: fieldValue.increment(1)},
        platforms: {
          [event.platform]: {
            totalEvents: fieldValue.increment(1),
            events: {[event.eventName]: fieldValue.increment(1)},
          },
        },
      };
      if (event.screenName) {
        update.screenViews = {[event.screenName]: fieldValue.increment(1)};
        update.platforms[event.platform].screenViews = {
          [event.screenName]: fieldValue.increment(1),
        };
      }
      tx.set(daily, update, {merge: true});
      return {recorded: true, duplicate: false};
    });
  };
}

module.exports = Object.freeze({createTrackingHandler});
