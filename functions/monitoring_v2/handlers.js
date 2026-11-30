"use strict";

/** FilaLog Monitoring 2.0 callable functions. */
const {onCall} = require("firebase-functions/v2/https");
const {getFirestore} = require("firebase-admin/firestore");
const {getAuth} = require("firebase-admin/auth");
const config = require("./config");
const {createTrackingHandler} = require("./tracking");
const {createOverviewHandler} = require("./overview");

/**
 * @param {Object} options Optional injected dependencies.
 * @return {Object} Callable functions.
 */
function createMonitoringFunctions(options = {}) {
  const db = options.db || getFirestore();
  const auth = options.auth || getAuth();
  const callable = options.onCall || onCall;
  const tracking = createTrackingHandler(db);
  const overview = createOverviewHandler(db, {auth});
  const callableOptions = {
    region: config.MONITORING_REGION,
    maxInstances: 10,
    enforceAppCheck: true,
  };
  return Object.freeze({
    monitoringV2TrackEvent: callable(callableOptions, tracking),
    monitoringV2GetOverview: callable(callableOptions, overview),
  });
}

module.exports = Object.freeze({createMonitoringFunctions});
