"use strict";

const fs = require("node:fs");
const path = require("node:path");
const {spawnSync} = require("node:child_process");

const root = path.resolve(__dirname, "../..");
const base = path.join(root, ".dart_tool");
fs.mkdirSync(base, {recursive: true});
if (fs.lstatSync(base).isSymbolicLink()) {
  throw new Error("Unexpected symbolic link for .dart_tool.");
}
const stage = fs.mkdtempSync(path.join(base, "filalog-web-"));
const output = path.join(stage, "web");
try {
  const result = spawnSync("flutter", ["build", "web", "--release",
    "--no-pub", "--no-web-resources-cdn",
    "--dart-define=FILALOG_ENVIRONMENT=emulator", "--output=" + output],
  {cwd: root, stdio: "inherit"});
  if (result.error || result.status !== 0) {
    throw result.error || new Error("Flutter build failed: " + result.status);
  }
  // Use a minimal test-only shell, not the public marketing page.
  const html = `<!doctype html>
<html lang="de">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <base href="/">
  <title>FilaLog – Emulator TEST ONLY</title>
</head>
<body>
  <script src="flutter_bootstrap.js" async></script>
</body>
</html>
`;
  fs.writeFileSync(path.join(output, "index.html"), html);
  // Do not expose copied public landing pages in the test server.
  for (const name of ["delete-account", "premium", "privacy", "refund",
    "terms", "withdrawal"]) {
    fs.rmSync(path.join(output, name), {recursive: true, force: true});
  }
  console.log("Prepared isolated web build: " + output);
  console.log("No server started. No deployment performed.");
} catch (error) {
  fs.rmSync(stage, {recursive: true, force: true});
  throw error;
}
