"use strict";

const assert = require("node:assert/strict");
const test = require("node:test");
const {createServerEventRecorder} = require("./server_events");
/**
 * Creates an isolated event recorder and transaction stub.
 * @param {Object} options Test configuration.
 * @return {Object} Recorder, transaction and captured writes.
 */
function setup({enabled = true, now = "2026-11-16T12:00:00.000Z"} = {}) {
  const writes = [];
  const db = {
    collection(name) {
      return {
        doc(generation) {
          return {
            collection(subcollection) {
              return {
                doc(day) {
                  return {
                    path: `${name}/${generation}/${subcollection}/${day}`,
                  };
                },
              };
            },
          };
        },
      };
    },
  };
  const tx = {
    set(ref, value, options) {
      writes.push({ref, value, options});
    },
  };
  const config = {
    isMonitoringEnabled: () => enabled,
    isAdmin: (uid) => uid === "admin-test",
    COLLECTIONS: {generations: "monitoringV2Generations"},
    MONITORING_GENERATION: "v2-aggregate-001",
    MONITORING_START_AT: new Date("2026-11-09T13:11:18Z"),
  };
  const recorder = createServerEventRecorder(db, {
    config,
    nowProvider: () => new Date(now),
    fieldValue: {
      increment: (n) => ({increment: n}),
      serverTimestamp: () => ({serverTimestamp: true}),
    },
  });
  return {recorder, tx, writes};
}

const purchase = {
  eventName: "premium_purchase_completed",
  platform: "android",
  uid: "customer-test",
};

test("disabled monitoring does not write or validate transaction", () => {
  const {recorder, writes} = setup({enabled: false});
  assert.deepEqual(recorder(null, purchase), {
    recorded: false,
    reason: "monitoring_disabled",
  });
  assert.equal(writes.length, 0);
});

test("valid verified event increments daily aggregate", () => {
  const {recorder, tx, writes} = setup();
  assert.deepEqual(recorder(tx, purchase), {recorded: true});
  assert.equal(writes.length, 1);
  assert.equal(writes[0].ref.path,
      "monitoringV2Generations/v2-aggregate-001/daily/2026-11-16");
  assert.deepEqual(writes[0].value.events,
      {premium_purchase_completed: {increment: 1}});
  assert.deepEqual(writes[0].value.platforms.android.events,
      {premium_purchase_completed: {increment: 1}});
  assert.deepEqual(writes[0].options, {merge: true});
  assert.equal(JSON.stringify(writes[0]).includes("customer-test"), false);
});

test("administrator events are excluded", () => {
  const {recorder, tx, writes} = setup();
  assert.deepEqual(recorder(tx, {...purchase, uid: "admin-test"}), {
    recorded: false,
    reason: "administrator_excluded",
  });
  assert.equal(writes.length, 0);
});

test("client-only events cannot be written by helper", () => {
  const {recorder, tx, writes} = setup();
  assert.throws(() => recorder(tx, {...purchase, eventName: "app_started"}),
      /Unsupported server-only event/);
  assert.equal(writes.length, 0);
});

test("invalid platform is rejected", () => {
  const {recorder, tx, writes} = setup();
  assert.throws(() => recorder(tx, {...purchase, platform: "unknown"}),
      /Invalid event platform/);
  assert.equal(writes.length, 0);
});

test("extra event fields are rejected", () => {
  const {recorder, tx, writes} = setup();
  assert.throws(() => recorder(tx, {...purchase, transactionId: "secret"}),
      /Unexpected server event field/);
  assert.equal(writes.length, 0);
});

test("missing transaction is rejected", () => {
  const {recorder} = setup();
  assert.throws(() => recorder(null, purchase),
      /Existing Firestore transaction required/);
});

test("events before monitoring start are ignored", () => {
  const {recorder, tx, writes} = setup({now: "2026-11-08T12:00:00Z"});
  assert.deepEqual(recorder(tx, purchase), {
    recorded: false,
    reason: "before_monitoring_start",
  });
  assert.equal(writes.length, 0);
});

test("all five server-only event names are accepted", () => {
  const {recorder, tx, writes} = setup();
  for (const eventName of ["registration_completed", "email_verified",
    "trial_started", "trial_expired", "premium_purchase_completed"]) {
    assert.deepEqual(recorder(tx, {...purchase, eventName}), {recorded: true});
  }
  assert.equal(writes.length, 5);
});

test("invalid clock is rejected", () => {
  const {recorder, tx, writes} = setup({now: "invalid"});
  assert.throws(() => recorder(tx, purchase), /Invalid monitoring clock/);
  assert.equal(writes.length, 0);
});
