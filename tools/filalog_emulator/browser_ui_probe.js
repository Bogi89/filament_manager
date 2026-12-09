'use strict';
const fs = require('node:fs');
const crypto = require('node:crypto');
const assert = require('node:assert/strict');
const path = require('node:path');
const http = require('node:http');
const {spawn} = require('node:child_process');
const {once} = require('node:events');
const root = path.resolve(__dirname, '../..');
const web = fs.realpathSync(process.argv[2] || '');
const base = fs.realpathSync(path.join(root, '.dart_tool'));
if (!/^filalog-web-[^/]+\/web$/.test(path.relative(base, web))) throw Error('Expected isolated web build');
if (typeof WebSocket !== 'function') throw Error('Use --experimental-websocket');
const html = fs.readFileSync(path.join(web, 'index.html'), 'utf8');
if (html.includes('cdn.paddle.com')) throw Error('Unsafe HTML');
const profile = fs.mkdtempSync(path.join(base, 'filalog-browser-'));
const types = {'.html':'text/html','.js':'application/javascript','.mjs':'application/javascript','.wasm':'application/wasm','.json':'application/json','.png':'image/png','.woff2':'font/woff2','.ttf':'font/ttf'};
const server = http.createServer((req,res)=>{
  try {
    const name = decodeURIComponent(new URL(req.url,'http://127.0.0.1').pathname);
    const file = fs.realpathSync(path.join(web,name === '/' ? 'index.html' : name));
    if (!file.startsWith(web + path.sep) || !fs.statSync(file).isFile()) throw Error('Invalid path');
    res.writeHead(200,{'Content-Type':types[path.extname(file)] || 'application/octet-stream','Cache-Control':'no-store'});
    fs.createReadStream(file).pipe(res);
  } catch {res.writeHead(404);res.end();}
});
const sleep = ms=>new Promise(r=>setTimeout(r,ms));
let browser, socket;
const pending = new Map();
let seq=0;
const blocked = new Set(), errors = new Set(), sdk = new Set();
const optional = new Set(["https://accounts.google.com/gsi/client", "https://fonts.gstatic.com/s/roboto/v32/KFOmCnqEu92Fr1Me4GZLCzYlKw.woff2"]);
optional.add("https://fonts.gstatic.com/s/notosanssymbols/v43/rP2up3q65FkAtHfwd-eIS2brbDN6gxP34F9jRRCe4W3gfQ8gb_VFRkzrbQ.woff2");
const sdkCache = new Map();
async function serveSdk(requestId, url) {
  if (!sdkCache.has(url)) sdkCache.set(url, (async()=>{
    const response = await fetch(url, {redirect:"error", signal:AbortSignal.timeout(20000)});
    if (!response.ok) throw Error("SDK HTTP "+response.status);
    const type = response.headers.get("content-type") || "";
    if (!/javascript|ecmascript/.test(type)) throw Error("Unexpected SDK content type");
    return Buffer.from(await response.arrayBuffer()).toString("base64");
  })());
  const body = await sdkCache.get(url);
  await call("Fetch.fulfillRequest", {requestId,responseCode:200,responseHeaders:[{name:"Content-Type",value:"application/javascript"},{name:"Access-Control-Allow-Origin",value:"*"}],body});
  sdk.add(url);
}
function call(method,params={}) {
  return new Promise((resolve,reject)=>{
    const id=++seq;
    const timer=setTimeout(()=>{pending.delete(id);reject(Error('CDP timeout: '+method));},10000);
    pending.set(id,{resolve,reject,timer});
    socket.send(JSON.stringify({id,method,params}));
  });
}
async function createTestAccount() {
  const project = 'demo-filalog-deletion';
  assert.equal(process.env.GCLOUD_PROJECT || process.env.GOOGLE_CLOUD_PROJECT, project);
  assert.equal(process.env.FIREBASE_AUTH_EMULATOR_HOST, '127.0.0.1:9099');
  assert.equal(process.env.FIRESTORE_EMULATOR_HOST, '127.0.0.1:8080');
  const email = `ui-${crypto.randomUUID()}@example.invalid`;
  const password = crypto.randomBytes(24).toString('base64url');
  async function post(url, body, owner=false) {
    const response = await fetch(url,{method:'POST',redirect:'error',signal:AbortSignal.timeout(20000),headers:{'Content-Type':'application/json',...(owner?{Authorization:'Bearer owner'}:{})},body:JSON.stringify(body)});
    if (!response.ok) throw Error('Emulator account setup HTTP '+response.status);
    return response.json();
  }
  const endpoint = 'http://127.0.0.1:9099/identitytoolkit.googleapis.com/v1/';
  const created = await post(endpoint+'accounts:signUp?key=demo-filalog-deletion-api-key',{email,password,returnSecureToken:true});
  assert.ok(created.localId);
  await post(endpoint+`projects/${project}/accounts:update`,{localId:created.localId,emailVerified:true},true);
  const lookup = await post(endpoint+`projects/${project}/accounts:lookup`,{localId:[created.localId]},true);
  assert.equal(lookup.users?.[0]?.emailVerified,true);
  console.log('Verifiziertes Emulator-Testkonto: OK');
  return {email,password,uid:created.localId};
}
async function main(){
  const account = await createTestAccount();
  await Promise.all([9099,8080,5001].map(async port=>{await fetch('http://127.0.0.1:'+port,{signal:AbortSignal.timeout(3000)});}));
  server.listen(8090,'127.0.0.1'); await once(server,'listening');
  browser=spawn('chromium',['--headless','--disable-gpu','--disable-background-networking','--no-first-run','--no-default-browser-check','--remote-debugging-address=127.0.0.1','--remote-debugging-port=0','--user-data-dir='+profile,'--proxy-server=http://127.0.0.1:1','about:blank'],{stdio:['ignore','ignore','ignore']});
  let spawnError; browser.on('error',e=>{spawnError=e;});
  const portFile=path.join(profile,'DevToolsActivePort');
  for(let i=0;!fs.existsSync(portFile)&&i<100;i++){if(spawnError)throw spawnError;if(browser.exitCode!==null)throw Error('Chromium exited');await sleep(100);}
  const port=Number(fs.readFileSync(portFile,'utf8').split('\n')[0]);
  const targets=await (await fetch('http://127.0.0.1:'+port+'/json/list')).json();
  socket=new WebSocket(targets.find(t=>t.type==='page').webSocketDebuggerUrl);
  await new Promise((resolve,reject)=>{const timer=setTimeout(()=>reject(Error('WebSocket timeout')),10000);socket.addEventListener('open',()=>{clearTimeout(timer);resolve();},{once:true});socket.addEventListener('error',()=>{clearTimeout(timer);reject(Error('WebSocket failed'));},{once:true});});
  socket.addEventListener('message',event=>{
    const m=JSON.parse(event.data);
    if(m.id){const p=pending.get(m.id);if(p){clearTimeout(p.timer);pending.delete(m.id);m.error?p.reject(Error(m.error.message)):p.resolve(m.result);}return;}
    if(m.method==='Runtime.exceptionThrown') errors.add(m.params.exceptionDetails.exception?.description || m.params.exceptionDetails.text);
    if(m.method==='Fetch.requestPaused'){
      const {requestId,request}=m.params;let allowed=false;
      if(request.method==='GET' && /^https:\/\/www\.gstatic\.com\/firebasejs\/11\.9\.1\/firebase-[a-z0-9-]+\.js$/.test(request.url)) {
        serveSdk(requestId,request.url).catch(async e=>{errors.add('SDK: '+e.message);try{await call('Fetch.failRequest',{requestId,errorReason:'BlockedByClient'});}catch(err){errors.add(err.message);}});
        return;
      }
      try{const u=new URL(request.url);allowed=['data:','blob:','about:'].includes(u.protocol)||(u.protocol==='http:'&&u.hostname==='127.0.0.1'&&['8090','9099','8080','5001'].includes(u.port));if(!allowed)blocked.add(u.origin+u.pathname);}catch{}
      call(allowed?'Fetch.continueRequest':'Fetch.failRequest',allowed?{requestId}:{requestId,errorReason:'BlockedByClient'}).catch(e=>errors.add(e.message));
    }
  });
  await call('Page.enable');await call('Runtime.enable');await call('Network.enable');await call('Network.setBypassServiceWorker',{bypass:true});
  await call('Fetch.enable',{patterns:[{urlPattern:'*'}]});
  await call('Page.addScriptToEvaluateOnNewDocument',{source:"window.__filalogFirstFrame=false;window.addEventListener('flutter-first-frame',()=>{window.__filalogFirstFrame=true;});"});
  await call('Page.navigate',{url:'http://127.0.0.1:8090/'});
  let ready=false;
  for(let i=0;i<60;i++){await sleep(1000);const r=await call('Runtime.evaluate',{expression:'window.__filalogFirstFrame === true',returnByValue:true});if(r.result.value===true){ready=true;break;}}
  if (!ready) throw Error('Flutter first frame missing');
  await call('Accessibility.enable');
  const evaluate = async expression => {
    const result = await call('Runtime.evaluate', {expression, returnByValue:true});
    if (result.exceptionDetails) throw Error('DOM evaluation failed');
    return result.result.value;
  };
  // Resolve the accessibility button through CDP, including shadow DOM.
  for (let attempt=0;attempt<10;attempt++) {
    const tree=await call('Accessibility.getFullAXTree');
    const button=tree.nodes.find(n=>!n.ignored && n.role?.value==='button' && /enable accessibility|bedienungshilfen/i.test(n.name?.value || ''));
    if (!button?.backendDOMNodeId) {await sleep(500);continue;}
    const {object}=await call('DOM.resolveNode',{backendNodeId:button.backendDOMNodeId});
    if (!object.objectId) throw Error('Accessibility button could not be resolved');
    const result=await call('Runtime.callFunctionOn',{objectId:object.objectId,functionDeclaration:`function(){this.focus();const r=this.getBoundingClientRect();return {x:r.x+r.width/2,y:r.y+r.height/2,width:r.width,height:r.height};}`,returnByValue:true});
    const rect=result.result.value;
    console.log('Accessibility button bounds:',JSON.stringify(rect));
    if(rect && rect.width>0 && rect.height>0){
      await call('Input.dispatchMouseEvent',{type:'mouseMoved',x:rect.x,y:rect.y});
      await call('Input.dispatchMouseEvent',{type:'mousePressed',x:rect.x,y:rect.y,button:'left',clickCount:1});
      await call('Input.dispatchMouseEvent',{type:'mouseReleased',x:rect.x,y:rect.y,button:'left',clickCount:1});
    }
    await sleep(1000);
    const after=await call('Accessibility.getFullAXTree');
    if(!after.nodes.some(n=>!n.ignored && /enable accessibility|bedienungshilfen/i.test(n.name?.value || '')))break;
    await call('Runtime.callFunctionOn',{objectId:object.objectId,functionDeclaration:'function(){this.click();}'});
    await sleep(1000);
  }
  let nodes=[];
  for(let i=0;i<30;i++) {
    await sleep(500);
    const tree=await call('Accessibility.getFullAXTree');
    nodes=tree.nodes.filter(n=>!n.ignored && n.name?.value && !['RootWebArea','StaticText','InlineTextBox'].includes(n.role?.value)).map(n=>({role:n.role?.value,name:n.name.value}));
    if(nodes.some(n=>['button','link','textbox','checkbox'].includes(n.role) && !/accessibility|bedienungshilfen/i.test(n.name))) break;
  }
  console.log('Flutter accessibility tree:',JSON.stringify(nodes,null,2));
  const semantics=await evaluate(`(() => {let count=0;function walk(root){count+=root.querySelectorAll('flt-semantics').length;for(const el of root.querySelectorAll('*'))if(el.shadowRoot)walk(el.shadowRoot);}walk(document);return count;})()`);
  console.log('Flutter semantics nodes:',semantics);
  if(!semantics || !nodes.some(n=>['button','link','textbox','checkbox'].includes(n.role) && !/accessibility|bedienungshilfen/i.test(n.name))) process.exitCode=1;
  if (!semantics) throw Error('Semantics unavailable');
  const tree = await call('Accessibility.getFullAXTree');
  const matches = tree.nodes.filter(n => !n.ignored && n.role?.value === 'button' && n.name?.value === 'Anmelden');
  if (matches.length !== 1 || !matches[0].backendDOMNodeId) throw Error('Login button not uniquely identified');
  const {object: login} = await call('DOM.resolveNode', {backendNodeId: matches[0].backendDOMNodeId});
  const clicked = await call('Runtime.callFunctionOn', {objectId: login.objectId, functionDeclaration: 'function(){this.click();return true;}', returnByValue:true});
  if (clicked.exceptionDetails || clicked.result.value !== true) throw Error('Login activation failed');
  let loginNodes = [], found = false;
  for (let i=0;i<40;i++) {
    await sleep(500);
    const next = await call('Accessibility.getFullAXTree');
    loginNodes = next.nodes.filter(n=>!n.ignored && !['RootWebArea','StaticText','InlineTextBox'].includes(n.role?.value)).map(n=>({role:n.role?.value,name:n.name?.value || ''}));
    if (loginNodes.filter(n=>n.role==='textbox').length >= 2) {found=true;break;}
  }
  console.log('Anmeldeseite accessibility tree:', JSON.stringify(loginNodes,null,2));
  console.log('Anmeldefelder erkannt:', found?'OK':'NICHT ERREICHT');
  if (!found) throw Error('Login fields missing');
  async function resolveControl(role,name) {
    const tree = await call('Accessibility.getFullAXTree');
    const matches = tree.nodes.filter(n=>!n.ignored && n.role?.value===role && n.name?.value===name && n.backendDOMNodeId);
    if(matches.length!==1) throw Error('Control not unique: '+name);
    const {object}=await call('DOM.resolveNode',{backendNodeId:matches[0].backendDOMNodeId});
    if(!object.objectId) throw Error('Control unavailable: '+name);
    return object.objectId;
  }
  async function fill(name,value) {
    const objectId=await resolveControl('textbox',name);
    // Use real pointer input first, not focus on the accessibility proxy.
    const result=await call('Runtime.callFunctionOn',{objectId,functionDeclaration:'function(){this.scrollIntoView({block:"center"});const r=this.getBoundingClientRect();return {x:r.x+r.width/2,y:r.y+r.height/2,width:r.width,height:r.height};}',returnByValue:true});
    if(result.exceptionDetails || !result.result.value?.width || !result.result.value?.height) throw Error('Field bounds unavailable: '+name);
    const {x,y}=result.result.value;
    await call('Input.dispatchMouseEvent',{type:'mouseMoved',x,y});
    await call('Input.dispatchMouseEvent',{type:'mousePressed',x,y,button:'left',buttons:1,clickCount:1});
    await call('Input.dispatchMouseEvent',{type:'mouseReleased',x,y,button:'left',buttons:0,clickCount:1});
    const editorInfo=`(() => {let el=document.activeElement;while(el?.shadowRoot?.activeElement)el=el.shadowRoot.activeElement;return {tag:el?.tagName,type:el?.type||null,editable:!!el&&(el instanceof HTMLInputElement||el instanceof HTMLTextAreaElement)&&!el.disabled&&!el.readOnly,length:typeof el?.value==='string'?el.value.length:null};})()`;
    let info;
    for(let i=0;i<30;i++){info=await evaluate(editorInfo);if(info.editable && (name==='Passwort'?info.type==='password':info.type!=='password'))break;await sleep(100);}
    console.log('Editor-Diagnose '+name+':',JSON.stringify(info));
    if(!info?.editable || (name==='Passwort'?info.type!=='password':info.type==='password'))throw Error('Wrong active editor: '+name);
    await call('Input.insertText',{text:value});
    const check=`(() => {let el=document.activeElement;while(el?.shadowRoot?.activeElement)el=el.shadowRoot.activeElement;return el?.value === ${JSON.stringify(value)};})()`;
    let accepted=false;
    for(let i=0;i<20;i++){if(await evaluate(check)){accepted=true;break;}await sleep(100);}
    if(!accepted){
      console.log('Editor nach insertText '+name+':',JSON.stringify(await evaluate(editorInfo)));
      // Retry using the browser keyboard event path, replacing any partial input.
      await call('Input.dispatchKeyEvent',{type:'rawKeyDown',key:'a',code:'KeyA',modifiers:2,windowsVirtualKeyCode:65});
      await call('Input.dispatchKeyEvent',{type:'keyUp',key:'a',code:'KeyA',modifiers:2,windowsVirtualKeyCode:65});
      for(const char of value){await call('Input.dispatchKeyEvent',{type:'char',text:char,unmodifiedText:char});}
      for(let i=0;i<20;i++){if(await evaluate(check)){accepted=true;break;}await sleep(100);}
    }
    if(!accepted){console.log('Editor nach Tastatureingabe '+name+':',JSON.stringify(await evaluate(editorInfo)));throw Error('Text not accepted: '+name);}
    console.log('Eingabe bestätigt: '+name+' (Wert verborgen)');
  }
  await fill('E-Mail',account.email);
  await fill('Passwort',account.password);
  const submit=await resolveControl('button','Anmelden');
  const submitted=await call('Runtime.callFunctionOn',{objectId:submit,functionDeclaration:'function(){this.click();return true;}',returnByValue:true});
  if(submitted.exceptionDetails || submitted.result.value!==true) throw Error('Login submit failed');
  let dashboard=false, current=[];
  for(let i=0;i<90;i++) {
    await sleep(500);
    const tree=await call('Accessibility.getFullAXTree');
    current=tree.nodes.filter(n=>!n.ignored && n.name?.value).map(n=>({role:n.role?.value,name:n.name.value}));
    if(current.some(n=>/^(Einstellungen)(,.*)?$/i.test(n.name)) && current.some(n=>/^(Dashboard|Übersicht)(,.*)?$/i.test(n.name))) {dashboard=true;break;}
  }
  // Redact test credentials even if the login form remains visible.
  const redact=value=>value.split(account.email).join('[test-email]').split(account.password).join('[test-password]');
  console.log('Oberfläche nach Anmeldung:',redact(JSON.stringify(current,null,2)));
  console.log('Dashboard und Einstellungen erreicht:',dashboard?'OK':'NICHT ERREICHT');
  if(!dashboard) process.exitCode=1;
  const doc=await fetch(`http://127.0.0.1:8080/v1/projects/demo-filalog-deletion/databases/(default)/documents/users/${encodeURIComponent(account.uid)}/appData/main`,{headers:{Authorization:'Bearer owner'},redirect:'error',signal:AbortSignal.timeout(10000)});
  const data=await doc.json();
  const trial=doc.ok && data.fields?.trialUsed?.booleanValue===true && !!data.fields?.trialStart?.stringValue;
  console.log('Testzeitraum nach UI-Anmeldung:',trial?'OK':'NICHT ERREICHT');
  if(!trial) process.exitCode=1;
  console.log('Flutter first frame:',ready?'OK':'NICHT ERREICHT');
  console.log('Geladene statische Firebase-SDK-Dateien:',JSON.stringify([...sdk],null,2));
  console.log('Blockierte externe URLs:',JSON.stringify([...blocked],null,2));
  console.log('JavaScript-Ausnahmen:',JSON.stringify([...errors],null,2));
  if(!ready||errors.size||[...blocked].some(url=>!optional.has(url)))process.exitCode=1;
}
main().catch(e=>{console.error(e.message);process.exitCode=1;}).finally(async()=>{
  if(socket && socket.readyState===1){try{await Promise.race([call('Browser.close'),sleep(2000)]);}catch{}}
  if(socket)socket.close();for(const p of pending.values())clearTimeout(p.timer);
  if(browser&&browser.exitCode===null&&browser.pid){browser.kill('SIGTERM');await Promise.race([once(browser,'exit'),sleep(3000)]);if(browser.exitCode===null && browser.signalCode===null){browser.kill('SIGKILL');await Promise.race([once(browser,'exit'),sleep(3000)]);}}
  server.closeAllConnections();server.close();
  await sleep(1000);
  try{fs.rmSync(profile,{recursive:true,force:true,maxRetries:10,retryDelay:300});console.log('Profilbereinigung: OK');}catch(e){console.error('Profilbereinigung:',e.message);process.exitCode=1;}
});
