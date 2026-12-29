const CACHE='kr-academy-ultra-2027-v3';
const ROOT=new URL('./',self.location.href);
const SHELL=['./index.html','./config.js','./manifest.webmanifest','./icon-192.png','./icon-512.png'];
self.addEventListener('install',e=>e.waitUntil(caches.open(CACHE).then(c=>c.addAll(SHELL))));
self.addEventListener('activate',e=>e.waitUntil(caches.keys().then(keys=>Promise.all(keys.filter(k=>k.startsWith('kr-academy-ultra-')&&k!==CACHE).map(k=>caches.delete(k)))).then(()=>self.clients.claim())));
self.addEventListener('fetch',e=>{
 const u=new URL(e.request.url);if(e.request.method!=='GET'||u.origin!==ROOT.origin)return;
 if(e.request.mode==='navigate'&&(u.pathname===ROOT.pathname||u.pathname===new URL('./index.html',ROOT).pathname)){
  e.respondWith(fetch(e.request).then(async r=>{if(!r.ok)throw Error('offline');if(r.type==='basic'){const copy=r.clone();try{await (await caches.open(CACHE)).put('./index.html',copy)}catch{}}return r}).catch(()=>caches.open(CACHE).then(c=>c.match('./index.html'))));return;
 }
 if(!SHELL.map(path=>new URL(path,ROOT).href).includes(u.href))return;
 e.respondWith(caches.open(CACHE).then(async c=>(await c.match(e.request))||fetch(e.request)));
});
