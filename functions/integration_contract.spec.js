"use strict";

/** Static cross-layer integration contracts; no Firebase credentials needed. */
const assert = require("node:assert/strict");
const {test} = require("node:test");
const fs = require("node:fs");
const path = require("node:path");
const root = path.resolve(__dirname, "..");
const read = (relative) => fs.readFileSync(path.join(root, relative), "utf8");
const {ALLOWED_EVENTS, SCREEN_NAMES} = require("./monitoring_v2/events");
const config = require("./monitoring_v2/config");
/**
 * Extracts a named Dart string set from source text.
 * @param {string} source Dart source.
 * @param {string} name Set identifier.
 * @return {string[]} Values in the set.
 */
function quotedDartSet(source, name) {
  const pattern = new RegExp(
      `(?:static const Set<String> ${name})\\s*=\\s*` +
      `<String>\\{([\\s\\S]*?)\\};`);
  const match = source.match(pattern);
  assert.ok(match, `Missing Dart set ${name}`);
  return [...match[1].matchAll(/'([^']+)'/g)].map((part) => part[1]);
}

test("client events are allowlisted by backend", () => {
  const dart = read("lib/services/monitoring_v2_service.dart");
  const clientEvents = quotedDartSet(dart, "allowedEvents");
  assert.ok(clientEvents.length > 0);
  for (const event of clientEvents) {
    assert.ok(ALLOWED_EVENTS.includes(event), `Unknown client event: ${event}`);
  }
  const screens = quotedDartSet(dart, "allowedScreens");
  assert.deepEqual(new Set(screens), new Set(SCREEN_NAMES));
});

test("admin screen provides translations for every backend event", () => {
  const widget = read("lib/admin/widgets/admin_monitoring_v2_section.dart");
  const translations = widget.match(
      new RegExp(
          String.raw`static const Map<String, String> _events\s*=\s*` +
          String.raw`<String, String>\{([\s\S]*?)\};`));
  assert.ok(translations, "Missing translated event map");
  const names = [...translations[1].matchAll(/'([^']+)'\s*:/g)]
      .map((part) => part[1]);
  for (const event of ALLOWED_EVENTS) {
    assert.ok(names.includes(event), `Missing translation: ${event}`);
  }
  assert.doesNotMatch(widget, /\b(?:DAU|WAU|MAU|Retention)\b/i);
});

test("app initialization, function names, and app-check settings agree", () => {
  const main = read("lib/main.dart");
  const appCheck = read("lib/services/firebase_app_check_setup.dart");
  const pubspec = read("pubspec.yaml");
  const client = read("lib/services/monitoring_v2_service.dart");
  const admin = read("lib/admin/admin_monitoring_page.dart");
  const handlers = read("functions/monitoring_v2/handlers.js");
  const index = read("functions/index.js");
  const initialization = read("lib/services/firebase_initialization_service.dart");
  assert.match(main, /await FirebaseInitializationService\.initialize\(\);/);
  assert.match(main, /await FirebaseInitializationService\.initialize\(\);\s*await Hive\.initFlutter\(/);
  assert.doesNotMatch(main, /Firebase\.initializeApp\(/);
  assert.match(initialization,
      /AppEnvironment\.validate\(\);\s*if \(AppEnvironment\.isProduction\)/);
  assert.match(initialization, new RegExp(
      String.raw`if \(AppEnvironment\.isProduction\) \{\s*` +
      String.raw`await Firebase\.initializeApp\(\s*` +
      String.raw`options: DefaultFirebaseOptions\.currentPlatform,\s*\);\s*` +
      String.raw`await FirebaseAppCheckSetup\.initialize\(\);\s*return;\s*\}`));
  assert.match(pubspec, /^\s*firebase_app_check:\s*\^/m);
  assert.match(appCheck, /AndroidProvider\.playIntegrity/);
  assert.match(appCheck, /ReCaptchaV3Provider/);
  assert.match(handlers, /enforceAppCheck:\s*true/);
  for (const name of ["monitoringV2TrackEvent", "monitoringV2GetOverview"]) {
    assert.ok(index.includes(`exports.${name} =`),
        `Missing backend export ${name}`);
    assert.ok(handlers.includes(`${name}:`), `Missing callable ${name}`);
  }
  assert.match(client, /httpsCallable\(\s*'monitoringV2TrackEvent'/);
  assert.match(admin, /httpsCallable\('monitoringV2GetOverview'\)/);
  assert.doesNotMatch(admin, /httpsCallable\('getMonitoringOverview'\)/);
});

test("monitoring stays disabled on both sides until rollout", () => {
  const client = read("lib/services/monitoring_v2_service.dart");
  assert.equal(config.MONITORING_MODE, "disabled");
  assert.equal(config.isMonitoringEnabled(), false);
  assert.match(client, /bool enabled\s*=\s*false/);
  assert.match(read("functions/index.js"),
      /exports\.getMonitoringOverview\s*=\s*onCall/);
});


test("legacy monitoring cannot restart when aggregate V2 is enabled", () => {
  const index = read("functions/index.js");
  assert.match(index, /const isLegacyMonitoringEnabled = \(\) => false;/);
  assert.doesNotMatch(index, /if \(!isMonitoringEnabled\(\)\)/);
  const legacyFunctions = [
    "trackGuestStart", "ensureGuestRegistered", "trackGuestActivity",
    "trackGuestFilamentStatus", "trackRegisteredUserActivity",
  ];
  for (const name of legacyFunctions) {
    const start = index.indexOf(`exports.${name} = onCall(`);
    assert.ok(start >= 0, `Missing legacy callable ${name}`);
    const nextExport = index.indexOf("exports.", start + 8);
    const body = index.slice(start, nextExport < 0 ? undefined : nextExport);
    assert.match(body, /if \(!isLegacyMonitoringEnabled\(\)\)/,
        `Legacy callable ${name} must remain disabled`);
  }
});

// Static wiring checks; runtime isolation requires separate emulator tests.
test("emulator initialization uses demo options and local services", () => {
  const environment = read("lib/config/app_environment.dart");
  const initialization = read("lib/services/firebase_initialization_service.dart");
  assert.match(environment, /defaultValue:\s*'production'/);
  assert.match(environment, /demoProjectId\s*=\s*'demo-filalog-deletion'/);
  assert.match(environment, /functionsRegion\s*=\s*'europe-west1'/);
  assert.match(initialization, /projectId:\s*AppEnvironment\.demoProjectId/);
  assert.match(initialization, /await Firebase\.initializeApp\(options: _demoOptions\)/);
  assert.match(initialization, /if \(Firebase\.apps\.isNotEmpty\)\s*\{\s*throw StateError/);
  assert.match(initialization, /if \(app\.options\.projectId != AppEnvironment\.demoProjectId\)\s*\{\s*throw StateError/);
  assert.match(initialization, /_emulatorHost\s*=\s*'127\.0\.0\.1'/);
  assert.match(initialization, /await FirebaseAuth\.instanceFor\(app: app\)\.useAuthEmulator\(\s*_emulatorHost,\s*AppEnvironment\.authEmulatorPort,/);
  assert.match(initialization, /FirebaseFirestore\.instanceFor\(app: app\)\.useFirestoreEmulator\(\s*_emulatorHost,\s*AppEnvironment\.firestoreEmulatorPort,/);
  assert.match(initialization, /FirebaseFunctions\.instanceFor\(\s*app: app,\s*region: AppEnvironment\.functionsRegion,\s*\)\.useFunctionsEmulator\(\s*_emulatorHost,\s*AppEnvironment\.functionsEmulatorPort,/);
  assert.equal((initialization.match(/FirebaseAppCheckSetup\.initialize\(/g) || []).length, 1);
  assert.doesNotMatch(initialization, /\bcatch\s*\(/);
});
