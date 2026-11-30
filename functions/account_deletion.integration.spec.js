"use strict";

// Dependency-isolated integration tests for FilaLog account deletion.
// Run: node --test account_deletion.integration.spec.js
const assert = require("node:assert/strict");
const {test} = require("node:test");
const Module = require("node:module");
const path = require("node:path");

const modulePath = path.join(__dirname, "account_deletion.js");
/**
 * Creates an isolated account deletion test harness.
 * @param {Object} options Test options.
 * @return {Object} Harness controls and captured state.
 */
function harness(options = {}) {
  const state = {
    documents: new Map(),
    deletedTrees: [],
    authDeleted: [],
    status: [],
    locked: false,
  };
  const uid = "test-user-123";
  /**
   * Inserts a fake Firestore document.
   * @param {string} collection Collection name.
   * @param {string} id Document identifier.
   * @param {Object} data Document contents.
   * @return {void}
   */
  function put(collection, id, data) {
    state.documents.set(`${collection}/${id}`, {...data});
  }
  /**
   * Creates a fake document reference.
   * @param {string} key Document path.
   * @return {Object} Fake document reference.
   */
  function ref(key) {
    return {
      key,
      async delete() {
        state.documents.delete(key);
      },
    };
  }
  const db = {
    collection(name) {
      return {
        async get() {
          if (name === "monitoringGenerations") {
            return {docs: [{
              ref: db.collection("monitoringGenerations").doc("v2"),
            }]};
          }
          return {docs: []};
        },
        doc(id) {
          const key = `${name}/${id}`;
          return {
            key,
            async get() {
              const data = state.documents.get(key);
              return {exists: Boolean(data), data: () => data};
            },
            collection(child) {
              return db.collection(`${key}/${child}`);
            },
          };
        },
        where(field, op, value) {
          assert.equal(op, "==");
          return {
            limit(max) {
              return {
                async get() {
                  const docs = [...state.documents.entries()]
                      .filter(([key, data]) => key.startsWith(`${name}/`) &&
                          key.slice(name.length + 1).indexOf("/") === -1 &&
                          data[field] === value)
                      .slice(0, max)
                      .map(([key, data]) => ({
                        ref: ref(key),
                        data: () => data,
                      }));
                  return {empty: docs.length === 0, docs};
                },
              };
            },
          };
        },
      };
    },
    batch() {
      const actions = [];
      return {
        delete(reference) {
          actions.push(() => state.documents.delete(reference.key));
        },
        update(reference, patch) {
          actions.push(() => {
            const old = state.documents.get(reference.key);
            const next = {...old};
            for (const [key, value] of Object.entries(patch)) {
              if (value === DELETE_FIELD) delete next[key];
              else next[key] = value;
            }
            state.documents.set(reference.key, next);
          });
        },
        async commit() {
          actions.forEach((action) => action());
        },
      };
    },
    async recursiveDelete(reference) {
      state.deletedTrees.push(reference.key);
      for (const key of [...state.documents.keys()]) {
        if (key === reference.key || key.startsWith(`${reference.key}/`)) {
          state.documents.delete(key);
        }
      }
    },
  };
  const DELETE_FIELD = Symbol("delete-field");
  const originalLoad = Module._load;
  Module._load = function(request, parent, isMain) {
    if (request === "firebase-admin/auth") {
      return {getAuth: () => ({
        async deleteUser(id) {
          state.authDeleted.push(id);
          if (options.authError) throw options.authError;
        },
      })};
    }
    if (request === "firebase-admin/firestore") {
      return {getFirestore: () => db, FieldValue: {
        delete: () => DELETE_FIELD,
        serverTimestamp: () => "server-time",
      }};
    }
    if (request === "firebase-functions/v2/https") {
      /** Mock Firebase callable error for isolated tests. */
      class HttpsError extends Error {
        /**
         * Creates a mock Firebase callable error.
         * @param {string} code Error code.
         * @param {string} message Error message.
         */
        constructor(code, message) {
          super(message); this.code = code;
        }
      }
      return {HttpsError, onCall: (_options, fn) => fn};
    }
    if (request === "firebase-functions/v2/scheduler") {
      return {onSchedule: (_options, fn) => fn};
    }
    if (request === "firebase-functions/logger") {
      return {info() {}, error() {}};
    }
    if (request === "./account_deletion_lock") {
      return {
        async acquireAccountDeletionLock() {
          if (state.locked) return {acquired: false, completed: false};
          state.locked = true;
          return {acquired: true, owner: "lease-owner"};
        },
        async updateAccountDeletionStatus(id, status) {
          state.status.push({id, status});
          if (status === "failed") state.locked = false;
        },
      };
    }
    if (request === "./monitoring_v2/config") {
      return {COLLECTIONS: {generations: "monitoringGenerations"},
        MONITORING_GENERATION: "v2"};
    }
    return originalLoad.call(this, request, parent, isMain);
  };
  let handler;
  let statusHandler;
  try {
    delete require.cache[require.resolve(modulePath)];
    handler = require(modulePath).deleteAccount;
    statusHandler = require(modulePath).getAccountDeletionStatus;
  } finally {
    Module._load = originalLoad;
    delete require.cache[require.resolve(modulePath)];
  }
  const request = (confirm = true) => ({
    auth: {uid, token: {auth_time: Math.floor(Date.now() / 1000)}},
    data: {confirm},
  });
  return {state, uid, put, handler, request, statusHandler};
}

test("deletes user tree, payment mappings and Auth account", async () => {
  const h = harness();
  h.put("users", h.uid, {email: "test@example.invalid"});
  h.put(`users/${h.uid}/appData`, "main", {filaments: [1]});
  h.put("googlePlaySubscriptions", "gp1", {uid: h.uid});
  h.put("paddleSubscriptions", "p1", {uid: h.uid});
  h.put("paddleCheckoutReferences", "c1", {uid: h.uid});
  h.put("purchaseAnalytics", "a1", {uid: h.uid, amount: 1});
  h.put("purchaseAnalytics", "a2", {uid: "another-user", amount: 2});
  assert.deepEqual(await h.handler(h.request()), {deleted: true});
  assert.equal(h.state.documents.has(`users/${h.uid}`), false);
  assert.equal(h.state.documents.has(`users/${h.uid}/appData/main`), false);
  assert.equal(h.state.documents.has("googlePlaySubscriptions/gp1"), false);
  assert.equal(h.state.documents.has("paddleSubscriptions/p1"), false);
  assert.equal(h.state.documents.has("paddleCheckoutReferences/c1"), false);
  assert.equal("uid" in h.state.documents.get("purchaseAnalytics/a1"), false);
  assert.equal(
      h.state.documents.get("purchaseAnalytics/a2").uid,
      "another-user",
  );
  assert.deepEqual(h.state.authDeleted, [h.uid]);
  assert.equal(h.state.status.at(-1).status, "completed");
});

test("requires explicit confirmation", async () => {
  const h = harness();
  await assert.rejects(h.handler(h.request(false)), {code: "invalid-argument"});
  assert.equal(h.state.authDeleted.length, 0);
});

test("requires recent authentication", async () => {
  const h = harness();
  const request = h.request();
  request.auth.token.auth_time -= 3600;
  await assert.rejects(h.handler(request), {code: "failed-precondition"});
});

test("auth/user-not-found is treated as idempotent success", async () => {
  const h = harness({authError: {code: "auth/user-not-found"}});
  assert.deepEqual(await h.handler(h.request()), {deleted: true});
  assert.equal(h.state.status.at(-1).status, "completed");
});

test("unexpected Auth failure records failed status", async () => {
  const h = harness({authError: {code: "auth/internal-error"}});
  await assert.rejects(h.handler(h.request()), {code: "internal"});
  assert.equal(h.state.status.at(-1).status, "failed");
});

const statusKey = require("node:crypto").randomBytes(32).toString("base64url");
const statusKeyHash = require("node:crypto").createHash("sha256")
    .update(statusKey).digest("hex");

test("unauthenticated recovery exposes only completion", async () => {
  const h = harness();
  h.put("accountDeletionLocks", h.uid, {status: "completed", statusKeyHash});
  assert.deepEqual(await h.statusHandler({data: {uid: h.uid, statusKey}}),
      {status: "completed"});
});

test("pending and failed deletions never report completion", async () => {
  const h = harness();
  for (const status of ["deleting", "failed", "auth-deleted"]) {
    h.put("accountDeletionLocks", h.uid, {status, statusKeyHash});
    assert.deepEqual(await h.statusHandler({data: {uid: h.uid, statusKey}}),
        {status: "pending"});
  }
});

test("unknown, wrong and legacy keys are indistinguishable", async () => {
  const h = harness();
  const query = {data: {uid: h.uid, statusKey}};
  assert.deepEqual(await h.statusHandler(query), {status: "unknown"});
  h.put("accountDeletionLocks", h.uid, {status: "completed"});
  assert.deepEqual(await h.statusHandler(query), {status: "unknown"});
  h.put("accountDeletionLocks", h.uid, {status: "completed", statusKeyHash});
  const wrong = require("node:crypto").randomBytes(32).toString("base64url");
  assert.deepEqual(await h.statusHandler({
    data: {uid: h.uid, statusKey: wrong},
  }), {status: "unknown"});
});

test("malformed recovery credentials cannot start deletion", async () => {
  const h = harness();
  const request = h.request();
  request.data.statusKey = "invalid";
  await assert.rejects(h.handler(request),
      (error) => error.code === "invalid-argument");
  assert.equal(h.state.locked, false);
});
