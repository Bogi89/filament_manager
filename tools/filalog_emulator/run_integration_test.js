'use strict';
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const crypto = require('node:crypto');
const net = require('node:net');
const http = require('node:http');
const {spawn, spawnSync} = require('node:child_process');
const root = path.resolve(__dirname, '../..');
const project = 'demo-filalog-deletion';
const auth = 'http://127.0.0.1:9099/identitytoolkit.googleapis.com/v1/';
const docs = `http://127.0.0.1:8080/v1/projects/${project}/databases/(default)/documents/`;
const driver = path.join(root, '.dart_tool/filalog-chromedriver/chromedriver-linux64/chromedriver');
const libs = '/nix/store/3qix2clbn8ic79pl0z6y8w08c7a1yg0s-nss-3.112.2/lib:/nix/store/8hm6kz26gq7cfaw07lg8vs5632abrmdm-nspr-4.38.2/lib:/nix/store/xwd1s74zk3bwilv4p02284ckyy319vhz-libxcb-1.17.0/lib';
async function request(url, body, token) {
  const u = new URL(url);
  assert.equal(u.hostname, '127.0.0.1');
  assert.ok(['9099','8080','5001','4444'].includes(u.port));
  const r = await fetch(url, {method: body === undefined ? 'GET' : 'POST', redirect:'error', signal:AbortSignal.timeout(30000), headers:{'Content-Type':'application/json', ...(token ? {Authorization:`Bearer ${token}`} : {})}, ...(body === undefined ? {} : {body:JSON.stringify(body)})});
  return {status:r.status, data:await r.json()};
}
function run(command, args, cwd, env = process.env, timeoutMs = 300000, abortSignal) {
  return new Promise((resolve, reject) => {
    const child = spawn(command, args, {cwd, env, stdio: 'inherit', detached: true});
    let timedOut = false;
    let escalation;
    const stop = (signal) => {
      try { process.kill(-child.pid, signal); } catch (error) {
        if (error.code !== 'ESRCH') console.error(error.message);
      }
    };
    const timer = setTimeout(() => {
      timedOut = true;
      console.error(`${command}: process timeout after ${timeoutMs / 1000}s`);
      stop('SIGTERM');
      escalation = setTimeout(() => stop('SIGKILL'), 5000);
    }, timeoutMs);
    const interrupt = () => { timedOut = true; stop('SIGTERM'); escalation = setTimeout(() => stop('SIGKILL'), 5000); };
    abortSignal?.addEventListener('abort', interrupt, {once:true});
    if (abortSignal?.aborted) interrupt();
    process.once('SIGINT', interrupt);
    process.once('SIGTERM', interrupt);
    const cleanup = () => {
      clearTimeout(timer); clearTimeout(escalation);
      abortSignal?.removeEventListener('abort', interrupt);
      process.removeListener('SIGINT', interrupt);
      process.removeListener('SIGTERM', interrupt);
    };
    child.once('error', error => { cleanup(); reject(error); });
    child.once('exit', (code, signal) => {
      cleanup();
      if (timedOut) stop('SIGKILL');
      if (code === 0 && !timedOut) resolve();
      else reject(new Error(`${command} failed: ${timedOut ? 'timeout/interrupted' : code ?? signal}`));
    });
  });
}
async function main() {
  assert.equal(process.env.GCLOUD_PROJECT || process.env.GOOGLE_CLOUD_PROJECT,project);
  assert.equal(process.env.FIREBASE_AUTH_EMULATOR_HOST,'127.0.0.1:9099');
  assert.equal(process.env.FIRESTORE_EMULATOR_HOST,'127.0.0.1:8080');
  assert.ok(fs.existsSync(driver));
  for (const file of ['integration_test/account_deletion_test.dart', 'integration_test/account_restart_registration_test.dart', 'test_driver/integration_test.dart']) {
    assert.ok(fs.existsSync(path.join(root, file)), `Missing test file: ${file}`);
  }
  const chrome = spawnSync('which',['chromium'],{encoding:'utf8'}).stdout.trim();
  assert.ok(chrome.startsWith('/'));
  const base = path.join(root,'.dart_tool');
  assert.ok(!fs.lstatSync(base).isSymbolicLink());
  const stage = fs.mkdtempSync(path.join(base,'filalog-integration-'));
  const sockets = new Set();
  const proxy = http.createServer((req,res)=>{res.writeHead(403);res.end();});
  proxy.on('connection',s=>{sockets.add(s);s.on('close',()=>sockets.delete(s));});
  proxy.on('connect',(req,client,head)=>{
    // Only the static Firebase SDK host is allowed through the TLS proxy.
    if(req.url !== 'www.gstatic.com:443'){client.end('HTTP/1.1 403 Forbidden\r\n\r\n');return;}
    const upstream=net.connect(443,'www.gstatic.com');
    sockets.add(upstream);upstream.on('close',()=>sockets.delete(upstream));
    upstream.on('error',()=>client.destroy());client.on('error',()=>upstream.destroy());
    upstream.on('connect',()=>{client.write('HTTP/1.1 200 Connection Established\r\n\r\n');if(head.length)upstream.write(head);upstream.pipe(client);client.pipe(upstream);});
  });
  let driverProcess;
  let driverGateway;
  let retainedSession;
  let retainSession = true;
  let reusedSession = false;
  let firstQuitObserved = false;
  let browserFailure;
  const abortBrowser = new AbortController();
  const logDir = fs.mkdtempSync(path.join(base, "filalog-integration-logs-"));
  fs.chmodSync(logDir, 0o700);
  const logPath = path.join(logDir, "chromedriver.log");
  const logFd = fs.openSync(logPath, "wx", 0o600);
  console.log("ChromeDriver-Protokoll:", logPath);
  try {
    for(const name of ['lib','assets','integration_test','test_driver','pubspec.yaml','pubspec.lock','analysis_options.yaml','l10n.yaml']) {
      const src=path.join(root,name);if(fs.existsSync(src))fs.cpSync(src,path.join(stage,name),{recursive:true});
    }
    fs.mkdirSync(path.join(stage,'web'));
    fs.writeFileSync(path.join(stage,'web/index.html'),'<!doctype html><html lang="de"><head><meta charset="utf-8"><base href="/"><meta name="viewport" content="width=device-width, initial-scale=1"><title>FilaLog TEST ONLY</title></head><body><script src="flutter_bootstrap.js" async></script></body></html>');
    await run('flutter',['pub','get','--offline'],stage);
    assert.equal(fs.readFileSync(path.join(stage,'pubspec.lock'),'utf8'),fs.readFileSync(path.join(root,'pubspec.lock'),'utf8'),'Dependency lock changed');
    await new Promise((resolve,reject)=>{proxy.once('error',reject);proxy.listen(0,'127.0.0.1',resolve);});
    const wrapper=path.join(stage,'chromium-test');
    fs.writeFileSync(wrapper,`#!/bin/sh\nexec '${chrome}' "$@" --proxy-server=http://127.0.0.1:${proxy.address().port} --disable-background-networking --disable-quic --no-first-run --disable-dev-shm-usage\n`,{mode:0o700});
    const email=`ui-${crypto.randomUUID()}@example.invalid`;
    const password=crypto.randomBytes(24).toString('base64url');
    const created=await request(auth+'accounts:signUp?key=demo-filalog-deletion-api-key',{email,password,returnSecureToken:true});
    assert.equal(created.status,200);const uid=created.data.localId;assert.ok(uid);
    const verified=await request(auth+`projects/${project}/accounts:update`,{localId:uid,emailVerified:true},'owner');
    assert.equal(verified.status,200,'Verify test account failed');
    const login=await request(auth+'accounts:signInWithPassword?key=demo-filalog-deletion-api-key',{email,password,returnSecureToken:true});
    assert.equal(login.status,200);assert.equal(login.data.localId,uid);
    const trial=await request(`http://127.0.0.1:5001/${project}/europe-west1/initializeUserTrial`,{data:{}},login.data.idToken);
    assert.equal(trial.status,200);assert.equal(trial.data.result?.initialized,true);
    const document=docs+`users/${encodeURIComponent(uid)}/appData/main`;
    assert.equal((await request(document,undefined,'owner')).status,200);
    console.log('Testkonto und Firestore-Testdokument vorbereitet: OK');
    // Keep ChromeDriver's default profile and reuse the live session across
    // two independent Flutter page loads. No explicit user-data-dir.
    const internalPort = 4445;
    async function driverCall(endpoint, method, body) {
      const response = await fetch('http://127.0.0.1:' + internalPort + endpoint, {
        method, redirect: 'error', signal: AbortSignal.timeout(30000),
        headers: {'Content-Type': 'application/json'},
        ...(body === undefined ? {} : {body: JSON.stringify(body)})
      });
      const data = await response.json();
      assert.ok(response.ok && !data.value?.error, 'ChromeDriver command failed: ' + endpoint);
      return data;
    }
    driverGateway = http.createServer(async (req, res) => {
      try {
        const chunks = [];
        for await (const chunk of req) chunks.push(chunk);
        const body = Buffer.concat(chunks);
        const isCreate = req.method === 'POST' && /^\/session\/?$/.test(req.url);
        const reply = data => {
          res.writeHead(200, {'Content-Type':'application/json'});
          res.end(JSON.stringify(data));
        };
        if (isCreate && retainedSession) {
          assert.ok(firstQuitObserved && !retainSession && !reusedSession,
            'Unexpected WebDriver session creation');
          reusedSession = true;
          console.log('WebDriver: neuer Tab derselben Sitzung fuer App-Neustart');
          reply(retainedSession);
          return;
        }
        if (retainSession && retainedSession && req.method === 'DELETE' &&
            req.url === '/session/' + retainedSession.value.sessionId) {
          const endpoint = '/session/' + retainedSession.value.sessionId;
          const oldWindow = (await driverCall(endpoint + '/window', 'GET')).value;
          const newWindow = (await driverCall(endpoint + '/window/new', 'POST', {type:'tab'})).value.handle;
          assert.ok(newWindow && newWindow !== oldWindow);
          await driverCall(endpoint + '/window', 'POST', {handle:oldWindow});
          await driverCall(endpoint + '/window', 'DELETE');
          await driverCall(endpoint + '/window', 'POST', {handle:newWindow});
          assert.equal((await driverCall(endpoint + '/window', 'GET')).value, newWindow);
          firstQuitObserved = true;
          reply({value:null});
          return;
        }
        const headers = {...req.headers, host: '127.0.0.1:' + internalPort};
        delete headers['transfer-encoding'];
        headers['content-length'] = String(body.length);
        const upstream = http.request({hostname:'127.0.0.1', port:internalPort,
          path:req.url, method:req.method, headers}, response => {
          if (isCreate) {
            const parts = [];
            response.on('data', chunk => parts.push(chunk));
            response.on('end', () => {
              const raw = Buffer.concat(parts);
              try {
                const parsed = JSON.parse(raw.toString('utf8'));
                if (response.statusCode === 200 && parsed.value?.sessionId) {
                  retainedSession = parsed;
                }
              } catch {}
              res.writeHead(response.statusCode, response.headers);
              res.end(raw);
            });
          } else {
            res.writeHead(response.statusCode, response.headers);
            if (response.statusCode >= 400) {
              const parts = [];
              response.on('data', chunk => parts.push(chunk));
              response.on('end', () => {
                const raw = Buffer.concat(parts);
                res.end(raw);
                if (/tab crashed|session deleted as the browser has closed/i.test(raw.toString('utf8'))) {
                  browserFailure = new Error('Chromium renderer/session crashed');
                  abortBrowser.abort();
                }
              });
            } else response.pipe(res);
          }
        });
        upstream.on('error', error => {
          if (!res.headersSent) res.writeHead(502);
          res.end(error.message);
        });
        upstream.end(body);
      } catch (error) {
        res.writeHead(500, {'Content-Type':'application/json'});
        res.end(JSON.stringify({value:{error:'unknown error',message:error.message,stacktrace:''}}));
      }
    });
    await new Promise((resolve,reject) => {
      driverGateway.once('error',reject);
      driverGateway.listen(4444,'127.0.0.1',resolve);
    });
    driverProcess=spawn(driver,['--port='+internalPort,'--verbose'],{env:{...process.env,LD_LIBRARY_PATH:libs+(process.env.LD_LIBRARY_PATH?':'+process.env.LD_LIBRARY_PATH:'')},stdio:['ignore',logFd,logFd],detached:true});
    let driverError;driverProcess.on('error',e=>{driverError=e;});
    let ready=false;
    for(let i=0;i<30;i++){if(driverError)throw driverError;if(driverProcess.exitCode!==null)throw new Error('ChromeDriver exited');try{ready=(await request('http://127.0.0.1:4444/status')).data.value?.ready===true;}catch{}if(ready)break;await new Promise(r=>setTimeout(r,500));}
    assert.ok(ready,'ChromeDriver not ready');
    console.log('Starting Flutter release integration test (180s test timeout, 300s process limit)');
    await run('flutter',['drive','--release','--timeout=180','-d','web-server','--web-hostname=127.0.0.1','--web-port=8090','--driver-port=4444','--browser-name=chrome','--headless','--chrome-binary='+wrapper,'--no-pub','--no-web-resources-cdn','--driver=test_driver/integration_test.dart','--target=integration_test/account_deletion_test.dart','--dart-define=FILALOG_ENVIRONMENT=emulator','--dart-define=FILALOG_TEST_EMAIL='+email,'--dart-define=FILALOG_TEST_PASSWORD='+password,'--dart-define=FILALOG_TEST_UID='+uid],stage,{...process.env,CHROME_EXECUTABLE:wrapper},300000,abortBrowser.signal);
    const after=await request(document,undefined,'owner');assert.equal(after.status,404);assert.equal(after.data.error?.status,'NOT_FOUND');
    const lookup=await request(auth+`projects/${project}/accounts:lookup`,{localId:[uid]},'owner');assert.equal(lookup.status,200);assert.equal((lookup.data.users||[]).length,0);
    const retry=await request(auth+'accounts:signInWithPassword?key=demo-filalog-deletion-api-key',{email,password,returnSecureToken:true});assert.equal(retry.status,400);
    console.log('UI-Kontolöschung, Firestore, Auth und erneute Anmeldung: OK');

    assert.ok(retainedSession && firstQuitObserved, 'First WebDriver session was not retained');
    retainSession = false;
    // Same browser session and origin; independent Flutter runtime.
    let finished = false;
    let newUid;
    const secondRun = run('flutter',['drive','--release','--timeout=180','-d','web-server','--web-hostname=127.0.0.1','--web-port=8090','--driver-port=4444','--browser-name=chrome','--headless','--chrome-binary='+wrapper,'--no-pub','--no-web-resources-cdn','--driver=test_driver/integration_test.dart','--target=integration_test/account_restart_registration_test.dart','--dart-define=FILALOG_ENVIRONMENT=emulator','--dart-define=FILALOG_TEST_EMAIL='+email,'--dart-define=FILALOG_TEST_PASSWORD='+password,'--dart-define=FILALOG_TEST_UID='+uid],stage,{...process.env,CHROME_EXECUTABLE:wrapper},300000,abortBrowser.signal);
    const observed = secondRun.then(() => {finished = true;}, error => {finished = true; throw error;});
    // Attach a rejection handler immediately while polling the local emulator.
    observed.catch(() => {});
    try {
      while (!finished && !newUid) {
        const candidate = await request(auth+'accounts:signInWithPassword?key=demo-filalog-deletion-api-key',{email,password,returnSecureToken:true});
        if (candidate.status === 200) {
          const candidateUid = candidate.data.localId;
          assert.ok(candidateUid && candidateUid !== uid);
          const fresh = await request(docs+`users/${encodeURIComponent(candidateUid)}/appData/main`,undefined,'owner');
          if (fresh.status === 200 && fresh.data.fields?.trialUsed?.booleanValue === true) {
            const verifiedNew = await request(auth+`projects/${project}/accounts:update`,{localId:candidateUid,emailVerified:true},'owner');
            assert.equal(verifiedNew.status,200);
            newUid = candidateUid;
          }
        } else { assert.equal(candidate.status,400); }
        if (!newUid && !finished) await new Promise(r=>setTimeout(r,1000));
      }
    } finally { await observed; }
    assert.ok(reusedSession, 'Browser session was not reused');
    assert.ok(newUid, 'New registration not observed');
    const fresh = await request(docs+`users/${encodeURIComponent(newUid)}/appData/main`,undefined,'owner');
    assert.equal(fresh.status,200);
    for (const key of ['filaments','jobs']) assert.equal((fresh.data.fields?.[key]?.arrayValue?.values || []).length,0);
    assert.equal((await request(document,undefined,'owner')).status,404);
    const old = await request(auth+`projects/${project}/accounts:lookup`,{localId:[uid]},'owner');
    assert.equal(old.status,200);assert.equal((old.data.users||[]).length,0);
    console.log('Neustart und Neuregistrierung: OK');

  } catch (error) {
    console.error("Relevante Browser-Diagnose:");
    const lines = fs.readFileSync(logPath, "utf8").split(/\r?\n/);
    const selected = lines.filter(line => /"value": "(?:FILALOG_TEST:|.*Timed out:|.*EXCEPTION CAUGHT|.*Expected:|.*Actual:|.*Some tests failed)/i.test(line));
    for (const line of selected.slice(-35)) console.error(line.trim().slice(0, 500));
    throw browserFailure || error;
  } finally {
    if (retainedSession && driverProcess && driverProcess.exitCode === null) {
      try {
        await fetch('http://127.0.0.1:4445/session/' + retainedSession.value.sessionId,
          {method:'DELETE', signal:AbortSignal.timeout(5000)});
      } catch {}
    }
    if (driverProcess && driverProcess.exitCode === null && driverProcess.signalCode === null) {
      await new Promise(resolve => {
        const timer = setTimeout(() => { driverProcess.kill('SIGKILL'); resolve(); }, 5000);
        driverProcess.once('exit', () => { clearTimeout(timer); resolve(); });
        driverProcess.kill('SIGTERM');
      });
    }
    if (driverProcess?.pid) {
      try { process.kill(-driverProcess.pid, 'SIGTERM'); } catch (e) { if (e.code !== 'ESRCH') console.error(e.message); }
      await new Promise(resolve => setTimeout(resolve, 1000));
      try { process.kill(-driverProcess.pid, 'SIGKILL'); } catch (e) { if (e.code !== 'ESRCH') console.error(e.message); }
    }
    if (driverGateway) {
      driverGateway.closeAllConnections();
      await new Promise(resolve => driverGateway.close(resolve));
    }
    fs.closeSync(logFd);
    for(const socket of sockets)socket.destroy();
    proxy.close();
    fs.rmSync(stage,{recursive:true,force:true,maxRetries:5,retryDelay:200});
  }
}
main().catch(e=>{console.error('FEHLGESCHLAGEN:',e.message);process.exitCode=1;});
