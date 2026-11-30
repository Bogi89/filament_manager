"use strict";

const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");
const vm = require("node:vm");
const test = require("node:test");
/** Builds an in-memory Firestore fixture for deletion lock tests.
 * @return {Object} Test fixture.
 */
function makeFixture() {
  const records = new Map();
  const increment = {
    serverTimestamp: () => new Date(),
    delete: () => Symbol.for("deleted"),
  };
  const firestore = {
    collection(name) {
      return {doc(id) {
        const key = `${name}/${id}`;
        return {
          key,
          async get() {
            return snapshot(key);
          },
          async update(data) {
            apply(key, data);
          },
        };
      }};
    },
    async runTransaction(callback) {
      const writes = [];
      const tx = {
        async get(ref) {
          return snapshot(ref.key);
        },
        create(ref, data) {
          writes.push(() => {
            assert(!records.has(ref.key)); apply(ref.key, data);
          });
        },
        update(ref, data) {
          writes.push(() => {
            assert(records.has(ref.key)); apply(ref.key, data);
          });
        },
      };
      const result = await callback(tx);
      writes.forEach((write) => write());
      return result;
    },
  };
  /** Returns a stored document snapshot.
   * @param {string} key Document key.
   * @return {Object} Snapshot.
   */
  function snapshot(key) {
    const data = records.get(key);
    return {exists: Boolean(data), data: () => data};
  }
  /** Applies an update to the fixture store.
   * @param {string} key Document key.
   * @param {Object} data Updated fields.
   * @return {void}
   */
  function apply(key, data) {
    const current = records.get(key) || {};
    const next = {...current};
    for (const [field, value] of Object.entries(data)) {
      if (value === Symbol.for("deleted")) delete next[field];
      else next[field] = value;
    }
    records.set(key, next);
  }
  const filename = path.join(__dirname, "account_deletion_lock.js");
  const source = fs.readFileSync(filename, "utf8");
  const module = {exports: {}};
  vm.runInNewContext(
      `(function(require,module,exports){${source}\n})`,
      {Date, Error, Set, TypeError},
      {filename},
  )(
      (name) => name === "node:crypto" ? require(name) :
        name === "firebase-admin/firestore" ? {
          getFirestore: () => firestore,
          FieldValue: increment,
        } :
          (() => {
            throw new Error(`Unexpected dependency: ${name}`);
          })(),
      module, module.exports);
  return {api: module.exports, firestore, records};
}

test("creates a deletion lock and blocks new writes", async () => {
  const {api, firestore} = makeFixture();
  const lock = await api.acquireAccountDeletionLock("user-1", firestore);
  assert.equal(lock.acquired, true);
  assert.equal(await api.isAccountDeletionLocked("user-1", firestore), true);
  await assert.rejects(api.assertAccountNotDeleting("user-1", firestore),
      (error) => error.code === "account-deletion-locked");
});

test("does not give a second worker an active lease", async () => {
  const {api, firestore} = makeFixture();
  await api.acquireAccountDeletionLock("user-1", firestore);
  const second = await api.acquireAccountDeletionLock("user-1", firestore);
  assert.equal(second.acquired, false);
  assert.equal(second.completed, false);
});

test("failed deletions can be resumed with a new owner", async () => {
  const {api, firestore} = makeFixture();
  const first = await api.acquireAccountDeletionLock("user-1", firestore);
  await api.updateAccountDeletionStatus(
      "user-1", "failed", firestore, first.owner);
  const second = await api.acquireAccountDeletionLock("user-1", firestore);
  assert.equal(second.acquired, true);
  assert.notEqual(first.owner, second.owner);
});

test("a stale worker cannot complete another worker's deletion", async () => {
  const {api, firestore} = makeFixture();
  const first = await api.acquireAccountDeletionLock("user-1", firestore);
  await api.updateAccountDeletionStatus(
      "user-1", "failed", firestore, first.owner);
  await api.acquireAccountDeletionLock("user-1", firestore);
  await assert.rejects(
      api.updateAccountDeletionStatus(
          "user-1", "completed", firestore, first.owner),
      (error) => error.code === "account-deletion-lease-lost");
});

test("completed locks remain permanent", async () => {
  const {api, firestore} = makeFixture();
  const first = await api.acquireAccountDeletionLock("user-1", firestore);
  await api.updateAccountDeletionStatus(
      "user-1", "completed", firestore, first.owner);
  const second = await api.acquireAccountDeletionLock("user-1", firestore);
  assert.equal(second.acquired, false);
  assert.equal(second.completed, true);
});

test("rejects malformed UIDs and invalid status values", async () => {
  const {api, firestore} = makeFixture();
  assert.throws(
      () => api.deletionLockReference("bad/id", firestore), TypeError);
  await assert.rejects(
      api.updateAccountDeletionStatus("user-1", "invalid", firestore),
      TypeError);
});

test("failed deletion records retry time and attempt count", async () => {
  const {api, firestore, records} = makeFixture();
  const first = await api.acquireAccountDeletionLock("user-1", firestore);
  const before = Date.now();
  await api.updateAccountDeletionStatus(
      "user-1", "failed", firestore, first.owner);
  const data = records.get("accountDeletionLocks/user-1");
  assert.equal(data.retryCount, 1);
  assert.ok(data.nextRetryAt instanceof Date);
  assert.ok(data.nextRetryAt.getTime() >= before + 59 * 60 * 1000);
  const second = await api.acquireAccountDeletionLock("user-1", firestore);
  assert.equal(second.acquired, true);
  await api.updateAccountDeletionStatus(
      "user-1", "failed", firestore, second.owner);
  const again = records.get("accountDeletionLocks/user-1");
  assert.equal(again.retryCount, 2);
  assert.ok(again.nextRetryAt.getTime() >= before + 119 * 60 * 1000);
});


test("recovery hash is stored atomically and survives retry", async () => {
  const {api, firestore, records} = makeFixture();
  const hash = "a".repeat(64);
  const first = await api.acquireAccountDeletionLock("user-1", firestore, hash);
  assert.equal(records.get("accountDeletionLocks/user-1").statusKeyHash, hash);
  await api.updateAccountDeletionStatus(
      "user-1", "failed", firestore, first.owner);
  const next = await api.acquireAccountDeletionLock("user-1", firestore);
  await api.updateAccountDeletionStatus(
      "user-1", "completed", firestore, next.owner);
  assert.equal(records.get("accountDeletionLocks/user-1").statusKeyHash, hash);
});

test("a different recovery hash cannot replace the original", async () => {
  const {api, firestore, records} = makeFixture();
  const hash = "a".repeat(64);
  await api.acquireAccountDeletionLock("user-1", firestore, hash);
  const next = await api.acquireAccountDeletionLock(
      "user-1", firestore, "b".repeat(64));
  assert.equal(next.acquired, false);
  assert.equal(records.get("accountDeletionLocks/user-1").statusKeyHash, hash);
});
