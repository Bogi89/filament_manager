'use strict';
const assert = require('node:assert/strict');
const crypto = require('node:crypto');
const project = 'demo-filalog-deletion';
const auth = 'http://127.0.0.1:9099/identitytoolkit.googleapis.com/v1/accounts:';
const functions = `http://127.0.0.1:5001/${project}/europe-west1/`;
const documents = `http://127.0.0.1:8080/v1/projects/${project}/databases/(default)/documents/`;
let passed = 0;
function pass(label) { passed++; console.log(`BESTANDEN: ${label}`); }
async function request(url, {method = 'GET', body, token} = {}) {
  const parsed = new URL(url);
  assert.equal(parsed.hostname, '127.0.0.1');
  assert.ok(['9099', '8080', '5001'].includes(parsed.port));
  const response = await fetch(url, {method, redirect: 'error', signal: AbortSignal.timeout(600000), headers: {'Content-Type': 'application/json', ...(token ? {Authorization: `Bearer ${token}`} : {})}, ...(body === undefined ? {} : {body: JSON.stringify(body)})});
  return {status: response.status, data: await response.json()};
}
async function account(action, body) { return request(`${auth}${action}?key=demo-filalog-deletion-api-key`, {method: 'POST', body}); }
async function callable(name, data, token) { return request(functions + name, {method: 'POST', body: {data}, token}); }
async function main() {
  assert.equal(process.env.GCLOUD_PROJECT || process.env.GOOGLE_CLOUD_PROJECT, project, 'Demo project required');
  assert.equal(process.env.FIREBASE_AUTH_EMULATOR_HOST, '127.0.0.1:9099');
  assert.equal(process.env.FIRESTORE_EMULATOR_HOST, '127.0.0.1:8080');
  const email = `deletion-${crypto.randomUUID()}@example.invalid`;
  const password = crypto.randomBytes(24).toString('base64url');
  const key = crypto.randomBytes(32).toString('base64url');
  const created = await account('signUp', {email, password, returnSecureToken: true});
  assert.equal(created.status, 200, 'Auth signUp failed');
  const {localId: uid, idToken: token} = created.data;
  assert.ok(uid && token);
  pass('Testkonto erstellt');
  const trial = await callable('initializeUserTrial', {}, token);
  assert.equal(trial.status, 200, 'Trial callable failed');
  assert.equal(trial.data.result?.initialized, true);
  pass('Testzeitraum initialisiert');
  const path = documents + `users/${encodeURIComponent(uid)}/appData/main`;
  const before = await request(path, {token: 'owner'});
  assert.equal(before.status, 200);
  assert.equal(before.data.fields?.trialUsed?.booleanValue, true);
  assert.ok(before.data.fields?.trialStart?.stringValue);
  pass('Firestore-Testzeitraum vorhanden');
  const login = await account('signInWithPassword', {email, password, returnSecureToken: true});
  assert.equal(login.status, 200);
  assert.equal(login.data.localId, uid);
  assert.ok(login.data.idToken);
  pass('Erneute Authentifizierung erfolgreich');
  const deleted = await callable('deleteAccount', {confirm: true, statusKey: key}, login.data.idToken);
  assert.equal(deleted.status, 200, 'Deletion callable failed');
  assert.equal(deleted.data.result?.deleted, true);
  pass('Kontolöschung bestätigt');
  const status = await callable('getAccountDeletionStatus', {uid, statusKey: key});
  assert.equal(status.status, 200);
  assert.equal(status.data.result?.status, 'completed');
  pass('Löschstatus completed');
  const wrong = await callable('getAccountDeletionStatus', {uid, statusKey: crypto.randomBytes(32).toString('base64url')});
  assert.equal(wrong.status, 200);
  assert.equal(wrong.data.result?.status, 'unknown');
  pass('Falscher Statusschlüssel abgewiesen');
  const after = await request(path, {token: 'owner'});
  assert.equal(after.status, 404);
  assert.equal(after.data.error?.status, 'NOT_FOUND');
  pass('Firestore-Testdokument entfernt');
  const retry = await account('signInWithPassword', {email, password, returnSecureToken: true});
  assert.equal(retry.status, 400);
  assert.ok(['EMAIL_NOT_FOUND', 'INVALID_LOGIN_CREDENTIALS', 'INVALID_PASSWORD'].includes(retry.data.error?.message));
  const lookup = await request(`http://127.0.0.1:9099/identitytoolkit.googleapis.com/v1/projects/${project}/accounts:lookup`, {method: 'POST', token: 'owner', body: {localId: [uid]}});
  assert.equal(lookup.status, 200);
  assert.equal((lookup.data.users || []).length, 0);
  pass('Auth-Konto entfernt und Anmeldung nicht mehr möglich');
  console.log(`Ergebnis: ${passed}/9`);
}
main().catch(error => { console.error('FEHLGESCHLAGEN:', error.message); console.error(`Ergebnis: ${passed}/9`); process.exitCode = 1; });
