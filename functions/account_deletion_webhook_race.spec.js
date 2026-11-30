"use strict";

const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");
const vm = require("node:vm");
const test = require("node:test");
/** Builds a transactional Firestore fixture.
 * @return {Object} Fixture dependencies.
 */
function fixture() {
  const records = new Map();
  const versions = new Map();
  const serverTimestamp = () => new Date();
  const deleted = Symbol("deleted");
  const FieldValue = {serverTimestamp, delete: () => deleted};
  /** Creates a document reference.
   * @param {string} key Document key.
   * @return {Object} Reference.
   */
  function ref(key) {
    return {key};
  }
  /** Reads a document snapshot.
   * @param {string} key Document key.
   * @return {Object} Snapshot.
   */
  function snapshot(key) {
    const value = records.get(key);
    return {exists: value !== undefined, data: () => value};
  }
  /** Writes document data.
   * @param {string} key Document key.
   * @param {Object} value Document data.
   * @param {string} mode Write mode.
   * @return {void}
   */
  function write(key, value, mode) {
    if (mode === "create" && records.has(key)) {
      throw new Error("already-exists");
    }
    if (mode === "update" && !records.has(key)) throw new Error("not-found");
    const next = {...(records.get(key) || {})};
    for (const [field, item] of Object.entries(value)) {
      if (item === deleted) delete next[field];
      else next[field] = item;
    }
    records.set(key, next);
    versions.set(key, (versions.get(key) || 0) + 1);
  }
  const db = {
    collection(name) {
      return {doc(id) {
        return ref(`${name}/${id}`);
      }};
    },
    async runTransaction(callback) {
      const readVersions = new Map();
      const writes = [];
      const tx = {
        async get(document) {
          readVersions.set(document.key, versions.get(document.key) || 0);
          return snapshot(document.key);
        },
        set(document, data) {
          writes.push(() => write(document.key, data, "set"));
        },
        update(document, data) {
          writes.push(() => write(document.key, data, "update"));
        },
        create(document, data) {
          writes.push(() => write(document.key, data, "create"));
        },
      };
      const result = await callback(tx);
      for (const [key, version] of readVersions) {
        if ((versions.get(key) || 0) !== version) {
          const error = new Error("Firestore transaction conflict");
          error.code = "aborted";
          throw error;
        }
      }
      for (const apply of writes) apply();
      return result;
    },
  };
  const source = fs.readFileSync(
      path.join(__dirname, "account_deletion_lock.js"), "utf8");
  const module = {exports: {}};
  vm.runInNewContext(`(function(require,module,exports){${source}\n})`,
      {Date, Error, Set, TypeError}, {filename: "account_deletion_lock.js"})(
      (name) => name === "node:crypto" ? require(name) :
        name === "firebase-admin/firestore" ? {
          getFirestore: () => db,
          FieldValue,
        } :
          (() => {
            throw new Error(`Unexpected dependency: ${name}`);
          })(),
      module, module.exports);
  return {db, api: module.exports, records};
}
/** Simulates a premium webhook transaction.
 * @param {Object} db Firestore fixture.
 * @param {Object} api Lock API.
 * @param {string} uid User ID.
 * @param {Function} beforeWrite Optional interleaving callback.
 * @return {Promise<void>} Transaction result.
 */
async function simulatedWebhook(db, api, uid, beforeWrite = async () => {}) {
  return db.runTransaction(async (tx) => {
    await api.assertAccountNotDeletingInTransaction(tx, uid, db);
    await beforeWrite();
    tx.set(db.collection("users").doc(uid), {premiumActive: true});
  });
}

test("payment rejected when deletion lock already exists", async () => {
  const {db, api, records} = fixture();
  await api.acquireAccountDeletionLock("user-1", db);
  await assert.rejects(simulatedWebhook(db, api, "user-1"),
      (error) => error.code === "account-deletion-locked");
  assert.equal(records.has("users/user-1"), false);
});

test("payment conflicts when deletion starts after lock read", async () => {
  const {db, api, records} = fixture();
  await assert.rejects(simulatedWebhook(db, api, "user-1", async () => {
    await api.acquireAccountDeletionLock("user-1", db);
  }), (error) => error.code === "aborted");
  assert.equal(records.has("users/user-1"), false);
});

test("completed lock rejects delayed payment update", async () => {
  const {db, api, records} = fixture();
  const lease = await api.acquireAccountDeletionLock("user-1", db);
  await api.updateAccountDeletionStatus(
      "user-1", "completed", db, lease.owner);
  await assert.rejects(simulatedWebhook(db, api, "user-1"),
      (error) => error.code === "account-deletion-locked");
  assert.equal(records.has("users/user-1"), false);
});
