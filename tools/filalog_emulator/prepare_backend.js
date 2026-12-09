"use strict";

const fs = require("node:fs");
const path = require("node:path");
const root = path.resolve(__dirname, "../..");
const source = path.join(root, "functions");
const base = path.join(root, ".dart_tool");
const modules = ["user_trial.js", "account_deletion.js",
  "account_deletion_lock.js", "monitoring_v2/config.js"];
if (Number(process.versions.node.split(".")[0]) !== 20) {
  throw new Error("This test configuration requires Node.js 20.");
}
const dependencies = {};
for (const name of ["firebase-admin", "firebase-functions"]) {
  dependencies[name] = JSON.parse(fs.readFileSync(
      path.join(source, "node_modules", name, "package.json"), "utf8")).version;
}
fs.mkdirSync(base, {recursive: true});
if (fs.lstatSync(base).isSymbolicLink()) {
  throw new Error("Unexpected symbolic link for .dart_tool.");
}
const stage = fs.mkdtempSync(path.join(base, "filalog-deletion-"));
const target = path.join(stage, "functions");
try {
  fs.mkdirSync(path.join(target, "monitoring_v2"), {recursive: true});
  for (const name of modules) {
    fs.copyFileSync(path.join(source, name), path.join(target, name));
  }
  fs.copyFileSync(path.join(__dirname, "backend_entry.js"),
      path.join(target, "index.js"));
  fs.copyFileSync(path.join(root, "firestore.rules"),
      path.join(stage, "firestore.rules"));
  fs.symlinkSync(path.join(source, "node_modules"),
      path.join(target, "node_modules"), "dir");
  const writeJson = (file, value) => fs.writeFileSync(file,
      JSON.stringify(value, null, 2) + "\n", {flag: "wx"});
  writeJson(path.join(target, "package.json"), {
    name: "filalog-deletion-emulator", private: true, main: "index.js",
    engines: {node: "20"}, dependencies,
  });
  writeJson(path.join(stage, "firebase.json"), {
    functions: {source: "functions", runtime: "nodejs20"},
    firestore: {rules: "firestore.rules"},
    emulators: {
      auth: {host: "127.0.0.1", port: 9099},
      firestore: {host: "127.0.0.1", port: 8080},
      functions: {host: "127.0.0.1", port: 5001},
      hub: {host: "127.0.0.1", port: 4400},
      logging: {host: "127.0.0.1", port: 4500},
      ui: {enabled: false},
    },
  });
  console.log("Prepared isolated backend: " + stage);
  console.log("No emulator started. No packages installed.");
} catch (error) {
  fs.rmSync(stage, {recursive: true, force: true});
  throw error;
}
