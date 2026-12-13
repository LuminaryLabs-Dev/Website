// Explicit review pins. Neither metadata nor a self-declared digest grants module execution.
import {safePath,sessionCacheName} from './session-storage.mjs?v=20261016-2';
const sha=async bytes=>Array.from(new Uint8Array(await crypto.subtle.digest('SHA-256',bytes)),b=>b.toString(16).padStart(2,'0')).join('');
export async function prepareSession(manifest,storage,signal){
  if(!manifest.offlineReady || manifest.source.basePath!=='games/arboria-planet-of-roots/build')throw Error('Unexpected session source');
  const files=manifest.files.map(f=>[safePath(f.path),f.bytes,f.sha256]).sort();
  const inventory=JSON.stringify(files);
  const digest=await sha(new TextEncoder().encode(inventory));
  if(digest!=='fbebfce954d540e51bb12f26bed36b2661bffa8bda1388b6d4011144649f4699')throw Error('Unreviewed session');
  if(manifest.source.ref!=='0ee1261913cbf703cca810a067500c1d2cf8b782')throw Error('Unreviewed source');
  const cache=await caches.open(sessionCacheName(storage.sessionId,manifest));
  await cache.put(storage.url(manifest,'__inventory__/'+digest),new Response(inventory));
  const root=new URL('/nexus-arcade/verified-session/'+digest+'/'+storage.sessionId+'/',location.origin);
  const read=async path=>{
    const file=manifest.files.find(f=>f.path===safePath(path));
    if(!file)throw Error('Incomplete session');
    const url=storage.url(manifest,file.path);
    const response=await fetch(url,{cache:'no-store',signal,redirect:'error'});
    const bytes=await response.arrayBuffer();
    if(!response.ok||!response.headers.get('X-Nexus-Arcade-Integrity')||
       file.sha256!==response.headers.get('X-Nexus-Arcade-Integrity')||
       file.bytes!==bytes.byteLength||file.sha256!==await sha(bytes))throw Error('Session integrity failure');
    return bytes;
  };
  const json=async path=>JSON.parse(new TextDecoder().decode(await read(path)));
  const game=await json(manifest.entry);
  const scene=await json(game.startScene);
  if(game.id!==manifest.id||game.version!==manifest.version||!game.scenes.includes(game.startScene)||
    !game.assets.includes(scene.session))throw Error('Invalid project');
  await Promise.all(game.assets.map(read));
  signal.throwIfAborted();
  const {mount}=await import(new URL(scene.session,root).href);
  const container=document.createElement('section');
  container.tabIndex=0;
  container.style.cssText='display:block;min-height:0;overflow:hidden;position:relative';
  const controller=new AbortController();
  let frame;
  const scoped=key=>{if(key!==game.saveNamespace)throw Error('Unscoped records');return key};
  const records={read:key=>localStorage.getItem(scoped(key)),set:(k,v)=>localStorage.setItem(scoped(k),v)};
  const controls={Space:['primary'],Enter:['primary'],KeyF:['seek'],KeyR:['restart'],KeyY:['rain'],
    KeyX:['water'],KeyB:['cycle-species'],Escape:['pause'],ArrowLeft:['rotate',-1],
    ArrowRight:['rotate',1],ArrowUp:['rotate',0,-1],ArrowDown:['rotate',0,1]};
  return {container,async start(){
    const session=await mount(container,{signal:AbortSignal.any([signal,controller.signal]),records});
    const lifetime=controller.signal;
    const buttons=['primary','cycle-species','water','rain'];
    let prior=[],lastMove=0;
    function poll(now){
      if(lifetime.aborted)return;
      const pad=navigator.getGamepads?.()[0];
      if(pad&&document.hasFocus()){
        const held=pad.buttons.map(b=>b.pressed);
        buttons.forEach((action,i)=>{if(held[i]&&!prior[i])session.input(action)});
        if(held[9]&&!prior[9])session.input('pause');
        const [x=0,y=0]=pad.axes;
        if(now-lastMove>=65&&Math.hypot(x,y)>.35){
          session.input('rotate',x,y);
          lastMove=now;
        }
        prior=held;
      }else prior=[];
      frame=requestAnimationFrame(poll);
    }
    frame=requestAnimationFrame(poll);
    container.addEventListener('keydown',e=>{
      if(e.ctrlKey||e.metaKey||e.altKey)return;
      if(/^Digit[1-4]$/.test(e.code)&&!e.repeat){
        const delta=(Number(e.code.at(-1))-1-session.snapshot().selectedSpecies+4)%4;
        for(let i=0;i<delta;i++)session.input('cycle-species');
        return;
      }
      const action=controls[e.code];
      if(!action)return;
      if(e.composedPath()[0]?.tagName==='BUTTON'&&['Space','Enter'].includes(e.code))return;
      e.preventDefault();
      if(!e.repeat||action[0]==='rotate')session.input(...action);
    },{signal:controller.signal});
    container.focus();
    container.dataset.mounted=session.canvas.dataset.renderer;

  },dispose(){controller.abort();cancelAnimationFrame(frame);container.remove()}};
}
