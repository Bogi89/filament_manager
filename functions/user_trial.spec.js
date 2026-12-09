"use strict";

const assert = require("node:assert/strict");
const {test} = require("node:test");
const {initializeTrial} = require("./user_trial");

const creation = "2026-12-04T06:00:00.000Z";
const earlier = "2026-12-01T06:00:00.000Z";
const accessPath = "users/account-a/appData/main";
const lockPath = "accountDeletionLocks/account-a";

function fixture({existing = null, locked = false,
  creationTime = creation} = {}) {
  const reads = [];
  const writes = [];
  const authReads = [];
  const ref = (path) => ({
    path,
    collection: (name) => ref(`${path}/${name}`),
    doc: (id) => ref(`${path}/${id}`),
  });
  const auth = {getUser: async (uid) => {
    authReads.push(uid);
    return {metadata: {creationTime}};
  }};
  const db = {
    collection: ref,
    runTransaction: async (callback) => callback({
      get: async (reference) => {
        reads.push(reference.path);
        assert.ok([lockPath, accessPath].includes(reference.path));
        return reference.path === lockPath ? {exists: locked} :
          {exists: existing !== null, data: () => existing};
      },
      set: (reference, data, options) => {
        writes.push({path: reference.path, data, options});
      },
    }),
  };
  return {auth, db, reads, writes, authReads};
}

const request = (data = {}) => ({auth: {uid: "account-a"}, data});

function assertWrite(f, start) {
  assert.deepEqual(f.reads, [lockPath, accessPath]);
  assert.deepEqual(f.writes, [{path: accessPath,
    data: {trialStart: start, trialUsed: true}, options: {merge: true}}]);
}

test("trial requires authentication", async () => {
  const f = fixture();
  await assert.rejects(initializeTrial({}, f.auth, f.db),
      {code: "unauthenticated"});
  assert.deepEqual(f.authReads, []);
  assert.deepEqual(f.writes, []);
});

test("trial uses authenticated UID and account creation time", async () => {
  const f = fixture();
  assert.deepEqual(await initializeTrial(request({uid: "other"}),
      f.auth, f.db), {initialized: true});
  assert.deepEqual(f.authReads, ["account-a"]);
  assertWrite(f, creation);
});

test("trial preserves earlier guest start", async () => {
  const f = fixture();
  await initializeTrial(request({trialStart: earlier}), f.auth, f.db);
  assertWrite(f, earlier);
});

for (const value of ["invalid", "2026-12-05T00:00:00Z", 123]) {
  test(`trial ignores unsuitable start ${value}`, async () => {
    const f = fixture();
    await initializeTrial(request({trialStart: value}), f.auth, f.db);
    assertWrite(f, creation);
  });
}

for (const existing of [{trialStart: earlier}, {trialUsed: true}]) {
  test(`trial preserves existing ${Object.keys(existing)[0]}`, async () => {
    const f = fixture({existing});
    assert.deepEqual(await initializeTrial(request(), f.auth, f.db),
        {initialized: true});
    assert.deepEqual(f.reads, [lockPath, accessPath]);
    assert.deepEqual(f.writes, []);
  });
}

test("trial rejects missing creation time", async () => {
  const f = fixture({creationTime: null});
  await assert.rejects(initializeTrial(request(), f.auth, f.db),
      {code: "failed-precondition"});
  assert.deepEqual(f.reads, []);
  assert.deepEqual(f.writes, []);
});

test("trial cannot write while deletion lock exists", async () => {
  const f = fixture({locked: true});
  await assert.rejects(initializeTrial(request(), f.auth, f.db),
      {code: "account-deletion-locked"});
  assert.deepEqual(f.reads, [lockPath]);
  assert.deepEqual(f.writes, []);
});
