"use strict";

/**
 * FilaLog Firestore security rules integration tests.
 * Run exclusively against local emulators with the demo project ID.
 */

const {readFileSync} = require("node:fs");
const path = require("node:path");
const {describe, it, before, beforeEach, after} = require("node:test");
const assert = require("node:assert/strict");
const {
  initializeTestEnvironment,
  assertSucceeds,
  assertFails,
} = require("@firebase/rules-unit-testing");

const PROJECT_ID = "demo-filalog-deletion";
const HOST = "127.0.0.1";
const FIRESTORE_PORT = 8080;
const AUTH_PORT = 9099;
const RULES_PATH = path.resolve(__dirname, "../firestore.rules");

if (
  process.env.GCLOUD_PROJECT !== PROJECT_ID ||
  process.env.FIRESTORE_EMULATOR_HOST !== `${HOST}:${FIRESTORE_PORT}` ||
  process.env.FIREBASE_AUTH_EMULATOR_HOST !== `${HOST}:${AUTH_PORT}`
) {
  throw new Error(
      "Safety stop: run with --project demo-filalog-deletion, " +
      "--config firebase.emulator.json and --only auth,firestore.",
  );
}

let environment;

/**
 * Returns the inventory document path for a user.
 * @param {string} uid User ID.
 * @return {string} Inventory document path.
 */
function userDoc(uid) {
  return `users/${uid}/appData/main`;
}

/**
 * Creates an authenticated Firestore test client.
 * @param {string} uid User ID.
 * @return {Object} Firestore test client.
 */
function client(uid) {
  return environment.authenticatedContext(uid).firestore();
}

/**
 * Creates an unauthenticated Firestore test client.
 * @return {Object} Firestore test client.
 */
function guest() {
  return environment.unauthenticatedContext().firestore();
}

/**
 * Creates an inventory test fixture.
 * @param {*} revision Inventory revision to test.
 * @return {Object} Inventory fixture.
 */
function inventory(revision = 1) {
  return {
    filaments: [],
    jobs: [],
    inventoryRevision: revision,
  };
}

/**
 * Seeds a document with security rules disabled.
 * @param {string} documentPath Firestore document path.
 * @param {Object} data Document data.
 * @return {Promise<void>} Completion of the seed operation.
 */
async function seed(documentPath, data) {
  await environment.withSecurityRulesDisabled(async (context) => {
    await context.firestore().doc(documentPath).set(data);
  });
}

/**
 * Asserts that a Firestore operation is denied.
 * @param {Promise<*>} promise Firestore operation.
 * @return {Promise<void>} Completion of the assertion.
 */
async function expectDenied(promise) {
  await assertFails(promise);
}

describe("FilaLog Firestore security rules", {concurrency: false}, () => {
  before(async () => {
    environment = await initializeTestEnvironment({
      projectId: PROJECT_ID,
      firestore: {
        host: HOST,
        port: FIRESTORE_PORT,
        rules: readFileSync(RULES_PATH, "utf8"),
      },
    });
  });

  beforeEach(async () => {
    await environment.clearFirestore();
  });

  after(async () => {
    if (environment) await environment.cleanup();
  });

  it("allows owner to create inventory with revision 1", async () => {
    await assertSucceeds(
        client("alice").doc(userDoc("alice")).set(inventory(1)),
    );
  });

  it("denies creation without inventory revision", async () => {
    await expectDenied(client("alice").doc(userDoc("alice")).set({
      filaments: [],
      jobs: [],
    }));
  });

  it("denies creation with revision other than 1", async () => {
    for (const revision of [0, 2, -1, 1.5, "1", null]) {
      await expectDenied(
          client("alice").doc(userDoc("alice")).set(inventory(revision)),
      );
    }
  });

  it("denies creation with invalid inventory field types", async () => {
    await expectDenied(client("alice").doc(userDoc("alice")).set({
      filaments: {}, jobs: [], inventoryRevision: 1,
    }));
    await expectDenied(client("alice").doc(userDoc("alice")).set({
      filaments: [], jobs: {}, inventoryRevision: 1,
    }));
  });

  it("allows owner to read their own inventory", async () => {
    await seed(userDoc("alice"), inventory());
    const snapshot = await assertSucceeds(
        client("alice").doc(userDoc("alice")).get(),
    );
    assert.equal(snapshot.exists, true);
    assert.equal(snapshot.data().inventoryRevision, 1);
  });

  it("allows owner to update inventory and increment revision", async () => {
    await seed(userDoc("alice"), inventory(1));
    await assertSucceeds(client("alice").doc(userDoc("alice")).update({
      filaments: [{id: "test"}],
      inventoryRevision: 2,
    }));
    const snapshot = await client("alice").doc(userDoc("alice")).get();
    assert.equal(snapshot.data().inventoryRevision, 2);
    assert.deepEqual(snapshot.data().filaments, [{id: "test"}]);
  });

  it("allows legacy inventory without revision to advance to 1", async () => {
    await seed(userDoc("alice"), {filaments: [], jobs: []});
    await assertSucceeds(client("alice").doc(userDoc("alice")).update({
      inventoryRevision: 1,
      filaments: [{id: "migrated"}],
    }));
  });

  it("denies updating inventory without advancing revision", async () => {
    await seed(userDoc("alice"), inventory(1));
    await expectDenied(client("alice").doc(userDoc("alice")).update({
      filaments: [{id: "test"}],
    }));
  });

  it("denies skipping or decreasing inventory revision", async () => {
    await seed(userDoc("alice"), inventory(2));
    for (const revision of [0, 1, 2, 4, -1, "3", 3.5]) {
      await expectDenied(client("alice").doc(userDoc("alice")).update({
        inventoryRevision: revision,
      }));
    }
  });

  it("denies malformed legacy revision", async () => {
    await seed(userDoc("alice"), {
      filaments: [], jobs: [], inventoryRevision: "invalid",
    });
    await expectDenied(client("alice").doc(userDoc("alice")).update({
      inventoryRevision: 1,
    }));
  });

  it("allows updating inventory while preserving" +
      " server-owned fields", async () => {
    await seed(userDoc("alice"), {
      ...inventory(1),
      premiumActive: true,
      trialUsed: true,
    });
    await assertSucceeds(client("alice").doc(userDoc("alice")).set({
      filaments: [{id: "test"}],
      jobs: [],
      inventoryRevision: 2,
    }, {merge: true}));
    const snapshot = await client("alice").doc(userDoc("alice")).get();
    assert.equal(snapshot.data().premiumActive, true);
    assert.equal(snapshot.data().trialUsed, true);
  });

  it("denies unauthenticated reads and writes", async () => {
    await seed(userDoc("alice"), inventory());
    await expectDenied(guest().doc(userDoc("alice")).get());
    await expectDenied(guest().doc(userDoc("guest")).set(inventory()));
    await expectDenied(guest().doc(userDoc("alice")).update({
      inventoryRevision: 2,
    }));
  });

  it("denies another user's read, create and update", async () => {
    await seed(userDoc("alice"), inventory());
    await expectDenied(client("bob").doc(userDoc("alice")).get());
    await expectDenied(client("bob").doc(userDoc("alice")).update({
      inventoryRevision: 2,
    }));
    await expectDenied(client("bob").doc(userDoc("alice")).set(inventory()));
    await expectDenied(client("bob").doc(userDoc("alice")).delete());
  });

  it("denies forged fields on creation", async () => {
    await expectDenied(client("alice").doc(userDoc("alice")).set({
      ...inventory(),
      premiumActive: true,
    }));
  });

  it("denies forged fields on update", async () => {
    await seed(userDoc("alice"), inventory());
    await expectDenied(client("alice").doc(userDoc("alice")).update({
      premiumActive: true,
      inventoryRevision: 2,
    }));
    await expectDenied(client("alice").doc(userDoc("alice")).update({
      trialUsed: true,
      inventoryRevision: 2,
    }));
  });

  it("denies deleting server-owned fields during" +
      " an inventory update", async () => {
    await seed(userDoc("alice"), {...inventory(), premiumActive: true});
    await expectDenied(client("alice").doc(userDoc("alice")).set(
        inventory(2),
    ));
  });

  it("denies client deletion even by the owner", async () => {
    await seed(userDoc("alice"), inventory());
    await expectDenied(client("alice").doc(userDoc("alice")).delete());
  });

  for (const status of ["active", "failed", "completed"]) {
    it(`blocks owner reads and writes when deletion` +
        ` lock is ${status}`, async () => {
      await seed(userDoc("alice"), inventory());
      await seed("accountDeletionLocks/alice", {status});
      await expectDenied(client("alice").doc(userDoc("alice")).get());
      await expectDenied(client("alice").doc(userDoc("alice")).update({
        inventoryRevision: 2,
      }));
      await expectDenied(client("alice").doc(userDoc("alice")).set(
          inventory(2), {merge: true},
      ));
    });
  }

  it("blocks creating new inventory while deletion lock exists", async () => {
    await seed("accountDeletionLocks/alice", {status: "active"});
    await expectDenied(client("alice").doc(userDoc("alice")).set(inventory()));
  });

  it("denies direct access to deletion locks", async () => {
    await seed("accountDeletionLocks/alice", {status: "active"});
    await expectDenied(client("alice").doc("accountDeletionLocks/alice").get());
    await expectDenied(client("alice").doc("accountDeletionLocks/alice").set({
      status: "completed",
    }));
  });

  it("denies direct access to guest analytics", async () => {
    await expectDenied(client("alice").doc("guestAnalytics/test").set({
      count: 999,
    }));
    await expectDenied(client("alice").doc("guestAnalytics/test").get());
  });

  it("denies access to unspecified monitoring and" +
      " payment collections", async () => {
    for (const documentPath of [
      "monitoringV2Daily/2026-11-17",
      "paddleSubscriptions/example",
      "users/alice/private/example",
    ]) {
      await expectDenied(client("alice").doc(documentPath).get());
      await expectDenied(client("alice").doc(documentPath).set({
        injected: true,
      }));
    }
  });
});
