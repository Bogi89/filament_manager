"use strict";

/**
 * Static safety contracts for the existing production
 * account-deletion module.
 */
const assert = require("node:assert/strict");
const {test} = require("node:test");
const fs = require("node:fs");
const path = require("node:path");

const functionsDir = path.resolve(__dirname, "..");
const deletion = fs.readFileSync(
    path.join(functionsDir, "account_deletion.js"), "utf8");
const index = fs.readFileSync(path.join(functionsDir, "index.js"), "utf8");
const config = require("./config");

test("account deletion exports both functions " +
    "used by Firebase entrypoint", () => {
  assert.match(deletion, new RegExp(
      String.raw`module\.exports\s*=\s*\{\s*deleteAccount\s*,` +
      String.raw`\s*resumeAccountDeletions\s*,`,
  ));
  assert.match(index, new RegExp(
      String.raw`exports\.deleteAccount\s*=\s*require\("\.` +
      String.raw`\/account_deletion"\)\.deleteAccount`,
  ));
  assert.match(index, new RegExp(
      String.raw`exports\.resumeAccountDeletions\s*=\s*require\("\.` +
      String.raw`\/account_deletion"\)\.resumeAccountDeletions`,
  ));
});

test("account deletion retains recent " +
    "authentication and explicit confirmation", () => {
  assert.match(deletion, /requireRecentAuthentication\(request\)/);
  assert.match(deletion, /request\.data\.confirm\s*!==\s*true/);
  assert.match(deletion, /acquireAccountDeletionLock\(uid, db\)/);
});

test("account deletion preserves anonymized " +
    "purchase totals without retaining UID", () => {
  assert.match(deletion, /async function anonymizePurchaseAnalytics\(uid\)/);
  assert.match(deletion, /uid:\s*FieldValue\.delete\(\)/);
  assert.match(deletion, /await anonymizePurchaseAnalytics\(uid\)/);
  assert.doesNotMatch(deletion, new RegExp(
      String.raw`await removeLinkedDocuments` +
      String.raw`\("purchaseAnalytics", uid\)`,
  ));
});

test("account deletion removes user-linked " +
    "monitoring records across generations", () => {
  assert.equal(config.COLLECTIONS.generations, "monitoringV2Generations");
  assert.match(deletion, /db\.collection\(collectionName\)\.get\(\)/);
  assert.match(deletion, /await deleteConvertedGuestData\(base, userHash\)/);
  assert.match(deletion, new RegExp(
      String.raw`await deleteRegisteredMonitoringEvents` +
      String.raw`\(base, userHash\)`,
  ));
  assert.match(deletion, new RegExp(
      String.raw`await db\.recursiveDelete\(base\.collection` +
      String.raw`\("users"\)\.doc\(userHash\)\)`,
  ));
});

test("deletion retry remains scheduled and bounded", () => {
  assert.match(deletion, /const RESUME_BATCH_LIMIT\s*=\s*25/);
  assert.match(deletion, /const resumeAccountDeletions\s*=\s*onSchedule\(/);
  assert.match(deletion, /maxInstances:\s*1/);
});
