"use strict";

const {STATUS, assertId} = require("./delivery_state");
const {createWithdrawalDeliveryRepository} = require("./delivery_repository");
const {createWithdrawalDispatcher} = require("./dispatcher");
const {
  MAX_RECOVERY_REQUESTS, MAX_CLEANUP_RECORDS, MAX_REVIEW_RECORDS,
  createWithdrawalMaintenanceRepository,
} = require("./maintenance_repository");

const KNOWN_STATES = new Set([...Object.values(STATUS), "storage-unavailable", "not-found"]);
const safeState = (state) => KNOWN_STATES.has(state) ? state : "storage-unavailable";

function validateLimit(limit, maximum) {
  if (!Number.isInteger(limit) || limit < 1 || limit > maximum) {
    throw new Error("invalid-maintenance-limit");
  }
}

/**
 * Server-only coordinator, called explicitly by a trusted operator/worker.
 * No triggers, external jobs, timers, credentials or public access are
 * created here. Recovery and cleanup can be invoked independently.
 */
function createWithdrawalMaintenance({firestore, transport, clock = Date.now}) {
  if (typeof clock !== "function") throw new Error("invalid-maintenance-clock");
  const repository = createWithdrawalMaintenanceRepository({firestore});
  const dispatch = transport === undefined ? null : createWithdrawalDispatcher({
    repository: createWithdrawalDeliveryRepository({firestore, clock}), transport,
  });
  return {
    async recover({limit = 2} = {}) {
      validateLimit(limit, MAX_RECOVERY_REQUESTS);
      if (!dispatch) throw new Error("withdrawal-recovery-transport-required");
      const ids = await repository.listDue({now: clock(), limit});
      const results = [];
      for (const id of ids) {
        assertId(id);
        let customerConfirmation = "storage-unavailable";
        let supportNotification = "storage-unavailable";
        try {
          const result = await dispatch(id);
          customerConfirmation = safeState(result.customerConfirmation);
          supportNotification = safeState(result.supportNotification);
        } catch {
          // Do not leak original exceptions, declarations or SMTP responses.
        }
        results.push({requestId: id, customerConfirmation, supportNotification});
      }
      return {processed: results.length, results};
    },
    async cleanup({limit = 25} = {}) {
      validateLimit(limit, MAX_CLEANUP_RECORDS);
      return repository.cleanupRateLimits({now: clock(), limit});
    },
    async review({kind, status, limit = 20, afterId = null} = {}) {
      validateLimit(limit, MAX_REVIEW_RECORDS);
      return repository.listReview({kind, status, limit, afterId});
    },
  };
}

module.exports = {createWithdrawalMaintenance};
