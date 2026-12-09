'use strict';
const fs = require('node:fs');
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
async function main(){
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
  console.log('Flutter first frame:',ready?'OK':'NICHT ERREICHT');
  console.log('Geladene statische Firebase-SDK-Dateien:',JSON.stringify([...sdk],null,2));
  console.log('Blockierte externe URLs:',JSON.stringify([...blocked],null,2));
  console.log('JavaScript-Ausnahmen:',JSON.stringify([...errors],null,2));
  if(!ready||errors.size||[...blocked].some(url=>!optional.has(url)))process.exitCode=1;
}
main().catch(e=>{console.error(e.message);process.exitCode=1;}).finally(async()=>{
  if(socket)socket.close();for(const p of pending.values())clearTimeout(p.timer);
  if(browser&&browser.exitCode===null&&browser.pid){browser.kill('SIGTERM');await Promise.race([once(browser,'exit'),sleep(3000)]);if(browser.exitCode===null)browser.kill('SIGKILL');}
  server.closeAllConnections();server.close();
  try{fs.rmSync(profile,{recursive:true,force:true});}catch(e){console.error('Profilbereinigung:',e.message);process.exitCode=1;}
});
