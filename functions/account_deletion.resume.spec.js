"use strict";
const assert = require("node:assert/strict");
const {test} = require("node:test");
const Module = require("node:module");
const path = require("node:path");
/**
 * Creates a controlled account-deletion test harness.
 * @param {Object} options Test setup options.
 * @return {Object} Test harness and its observable state.
 */
function createHarness({locks = [], failAuth = false} = {}) {
  const state = {
    locks: new Map(locks.map((x) => [x.id, {...x}])),
    deleted: [],
    auth: [],
    status: [],
    acquired: [],
    retryState: {cursors: {}, statusIndex: 0},
  };
  const db = {
    collection(name) {
      if (name === "accountDeletionRetryState") {
        return {doc() {
          return {
            async get() {
              return {exists: true, data: () => state.retryState};
            },
            async set(value) {
              state.retryState = {...state.retryState, ...value};
            },
          };
        }};
      }
      if (name === "accountDeletionLocks") {
        return {
          where(field, operator, value) {
            assert.equal(field, "status");
            assert.equal(operator, "==");
            let cursor = null;
            let max = 100;
            const query = {
              orderBy(fieldName) {
                assert.equal(fieldName, "__name__"); return query;
              },
              limit(value) {
                max = value; return query;
              },
              startAfter(doc) {
                cursor = typeof doc === "string" ? doc : doc.id; return query;
              },
              async get() {
                const docs = [...state.locks.values()]
                    .filter((x) => x.status === value)
                    .sort((a, b) => a.id.localeCompare(b.id))
                    .filter((x) => cursor === null || x.id > cursor)
                    .slice(0, max).map((x) => ({id: x.id, data: () => x}));
                return {docs, empty: docs.length === 0, size: docs.length};
              },
            };
            return query;
          },
        };
      }
      return {
        async get() {
          return {docs: []};
        },
        doc(id) {
          return {key: `${name}/${id}`, collection(child) {
            return db.collection(`${name}/${id}/${child}`);
          }};
        },
        where() {
          return {limit() {
            return {async get() {
              return {empty: true, docs: []};
            }};
          }};
        },
      };
    },
    async recursiveDelete(ref) {
      state.deleted.push(ref.key);
    },
    batch() {
      return {delete() {}, update() {}, async commit() {}};
    },
  };
  const original = Module._load;
  Module._load = function(name, parent, main) {
    if (name === "firebase-admin/auth") {
      return {getAuth: () => ({async deleteUser(uid) {
        state.auth.push(uid);
        if (failAuth) {
          const error = new Error("Auth deletion failed");
          error.code = "auth/internal-error";
          throw error;
        }
      }})};
    }
    if (name === "firebase-admin/firestore") {
      return {
        getFirestore: () => db,
        FieldValue: {delete: () => null, serverTimestamp: () => null},
      };
    }
    if (name === "firebase-functions/v2/https") {
      return {onCall: (_, fn) => fn, HttpsError: class extends Error {}};
    }
    if (name === "firebase-functions/v2/scheduler") {
      return {onSchedule: (_, fn) => fn};
    }
    if (name === "firebase-functions/logger") return {info() {}, error() {}};
    if (name === "./monitoring_v2/config") {
      return {COLLECTIONS: {generations: "monitoringGenerations"}};
    }
    if (name === "./account_deletion_lock") {
      return {
        async acquireAccountDeletionLock(uid) {
          const lock = state.locks.get(uid);
          if (!lock || lock.status === "completed" ||
              lock.status === "deleting") {
            return {acquired: false};
          }
          state.acquired.push(uid);
          lock.status = "deleting";
          return {acquired: true, owner: uid};
        },
        async updateAccountDeletionStatus(uid, status) {
          state.locks.get(uid).status = status;
          state.status.push({uid, status});
        },
      };
    }
    return original.call(this, name, parent, main);
  };
  const filename = path.join(__dirname, "account_deletion.js");
  let resume;
  try {
    delete require.cache[require.resolve(filename)];
    resume = require(filename).resumePendingDeletions;
  } finally {
    Module._load = original;
    delete require.cache[require.resolve(filename)];
  }
  return {resume, state};
}

test("resumes failed deletion even after Auth user is gone", async () => {
  const h = createHarness({locks: [{id: "user-a", status: "failed"}]});
  assert.deepEqual(await h.resume(), {scanned: 1, resumed: 1});
  assert.deepEqual(h.state.auth, ["user-a"]);
  assert.equal(h.state.locks.get("user-a").status, "completed");
});

test("skips completed and active locks", async () => {
  const h = createHarness({locks: [
    {id: "user-a", status: "completed"},
    {id: "user-b", status: "deleting"},
    {id: "user-c", status: "failed"},
  ]});
  assert.deepEqual(await h.resume(), {scanned: 2, resumed: 1});
  assert.deepEqual(h.state.auth, ["user-c"]);
});

test("continues with another deletion after one retry fails", async () => {
  const h = createHarness({locks: [
    {id: "user-a", status: "failed"},
    {id: "user-b", status: "failed"},
  ], failAuth: true});
  assert.deepEqual(await h.resume(), {scanned: 2, resumed: 2});
  assert.deepEqual(h.state.auth, ["user-a", "user-b"]);
  assert.equal(h.state.locks.get("user-a").status, "failed");
  assert.equal(h.state.locks.get("user-b").status, "failed");
});

test("reaches pending request after 1000+ completed locks", async () => {
  const locks = Array.from({length: 1001}, (_, i) => ({
    id: `user-${String(i).padStart(4, "0")}`,
    status: i === 1000 ? "failed" : "completed",
  }));
  const h = createHarness({locks});
  const result = await h.resume();
  assert.deepEqual(result, {scanned: 1, resumed: 1});
  assert.equal(h.state.locks.get("user-1000").status, "completed");
});

test("does not read completed deletion locks", async () => {
  const locks = Array.from({length: 2000}, (_, i) => ({
    id: `completed-${i}`, status: "completed",
  }));
  const h = createHarness({locks});
  assert.deepEqual(await h.resume(), {scanned: 0, resumed: 0});
  assert.deepEqual(h.state.auth, []);
});


test("25+ failing locks do not starve the remaining five", async () => {
  const locks = Array.from({length: 30}, (_, i) => ({
    id: `fail-${String(i).padStart(2, "0")}`, status: "failed",
  }));
  const h = createHarness({locks, failAuth: true});
  const first = await h.resume();
  const second = await h.resume();
  assert.equal(first.resumed, 25);
  assert.equal(second.resumed, 25);
  assert.equal(new Set(h.state.auth).size, 30);
});

test("future retry date does not block later eligible lock", async () => {
  const h = createHarness({locks: [
    {id: "a", status: "failed", nextRetryAt: new Date(Date.now() + 86400000)},
    {id: "b", status: "failed"},
  ]});
  const result = await h.resume();
  assert.equal(result.resumed, 1);
  assert.deepEqual(h.state.auth, ["b"]);
});
