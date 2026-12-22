"use strict";

const assert = require("node:assert/strict");
const {test} = require("node:test");
const {readFileSync} = require("node:fs");
const path = require("node:path");
const {createWithdrawalFirebaseFunction, FUNCTION_ID} = require("./firebase_runtime");
const root = path.resolve(__dirname,"../..");
const read = (file) => readFileSync(path.join(root,file),"utf8");

test("installed Firebase v2 SDK accepts the prepared binding without initialization or secret access", () => {
  // Register only Node SDK metadata; do not invoke the handler or export the
  // function from index.js. No Firebase, Secret Manager or SMTP call.
  const binding = createWithdrawalFirebaseFunction();
  assert.equal(typeof binding, "function");
});

test("checkpoint leaves function unexported, Hosting rewrite absent and published form disabled", () => {
  const entry = read("functions/index.js");
  assert.doesNotMatch(entry,/withdrawal\/firebase_runtime|createWithdrawalFirebaseFunction|submitDirectWithdrawal/);
  const config = JSON.parse(read("firebase.json"));
  const hosting = Array.isArray(config.hosting) ? config.hosting : [config.hosting];
  assert.ok(hosting.length>0 && hosting.every(Boolean));
  for (const site of hosting) {
    for (const rule of site.rewrites || []) {
      assert.notEqual(rule.source,"/api/withdrawal");
      assert.notEqual(rule.function,FUNCTION_ID);
      assert.notEqual(rule.function?.functionId,FUNCTION_ID);
    }
  }
  assert.match(read("web/withdrawal/form/config.mjs"),/export const mode = "disabled";/);
});
