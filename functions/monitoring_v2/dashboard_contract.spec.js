"use strict";
const assert = require("node:assert/strict");
const {test} = require("node:test");
const {readFileSync} = require("node:fs");
const path = require("node:path");
const {createFixture} = require("./dashboard_contract_fixture");

test("dashboard fixture matches actual backend response", async () => {
  const expected = JSON.parse(readFileSync(path.join(__dirname,
      "../../test/admin/fixtures/monitoring_backend.json"), "utf8"));
  const actual = await createFixture();
  assert.deepEqual(actual, expected);
  for (const secret of ["fixture-user", "fixture-token", "fixture@example.test", "private brand", "private project"]) {
    assert.equal(JSON.stringify(actual).includes(secret), false);
  }
});
