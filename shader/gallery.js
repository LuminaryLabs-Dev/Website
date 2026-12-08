import {createExperience,prepareExperience} from './render-core.js';
import {categories,validateCatalog,orderCatalog,resolveId} from './catalog.js';
const $=id=>document.querySelector('#'+id),canvas=$('view'),status=$('status'),prev=$('prev'),next=$('next'),toggle=$('filter-toggle'),panel=$('filter-panel'),cat=$('category'),tag=$('tag'),sort=$('sort'),count=$('count'),description=$('description'),qualitySelect=$('quality');
const gl=canvas.getContext('webgl2',{alpha:false,antialias:false,depth:true,powerPreference:'low-power'}),reduced=matchMedia('(prefers-reduced-motion: reduce)');
const cookieName='luminary_shader_id';let catalog=[],ordered=[],current=null,desired=null,request,generation=0,frame=0,start=0,last=-Infinity,scale=1,quality=1,autoSlow=0,hiddenAt=null;
const PRELOAD_COUNT=2,experienceCache=new Map(),preloadJobs=new Map(),helperTextCache=new Map();let preloadQueue=[],preloadRunning=false,activePreloadJob=null;
const sourceUrl=p=>new URL(p,import.meta.url);
const slower=$('playback-slower'),faster=$('playback-faster'),playbackToggle=$('playback-toggle');
// Proportional interval scaling keeps fine control across the full speed range.
const MIN_INTERVAL=0.025,MAX_INTERVAL=2.0,SPEED_FACTOR=0.75;
let playbackInterval=0.5,playing=false,playbackTimer=null,selecting=false;
function clearPlaybackTimer(){if(playbackTimer!==null)clearTimeout(playbackTimer);playbackTimer=null;}
function updatePlaybackUI(){const enabled=ordered.length>1&&!!gl&&!gl.isContextLost();const interval=playbackInterval.toFixed(3)+'s';slower.disabled=!enabled||playbackInterval>=MAX_INTERVAL;faster.disabled=!enabled||playbackInterval<=MIN_INTERVAL;playbackToggle.disabled=!enabled;slower.title='Slower (Down Arrow) · '+interval;faster.title='Faster (Up Arrow) · '+interval;playbackToggle.setAttribute('aria-pressed',String(playing));playbackToggle.setAttribute('aria-label',playing?'Pause shader slideshow':'Play shader slideshow');playbackToggle.title=(playing?'Pause':'Play')+' (Space) · '+interval;}
function schedulePlayback(){clearPlaybackTimer();if(!playing||selecting||document.hidden||!panel.hidden||ordered.length<2||!gl||gl.isContextLost())return;playbackTimer=setTimeout(()=>{playbackTimer=null;void navigate(1,'replace');},playbackInterval*1000);}
function pausePlayback(){playing=false;clearPlaybackTimer();updatePlaybackUI();}
function togglePlayback(){if(playing){pausePlayback();return;}if(playbackToggle.disabled)return;playing=true;updatePlaybackUI();schedulePlayback();}
function changePlayback(delta){if(playbackToggle.disabled)return;const next=delta<0?playbackInterval*SPEED_FACTOR:playbackInterval/SPEED_FACTOR;playbackInterval=Math.min(MAX_INTERVAL,Math.max(MIN_INTERVAL,next));updatePlaybackUI();schedulePlayback();}
slower.onclick=()=>changePlayback(1);faster.onclick=()=>changePlayback(-1);playbackToggle.onclick=togglePlayback;
function remembered(){try{return document.cookie.split(';').map(s=>s.trim()).find(s=>s.startsWith(cookieName+'='))?.slice(cookieName.length+1)??null;}catch{return null;}}
function remember(id){try{document.cookie=cookieName+'='+id+'; Path=/shaders/; Max-Age=31536000; SameSite=Lax'+(location.protocol==='https:'?'; Secure':'');}catch{}}
function setUrl(id,mode){const url=new URL(location.href);url.searchParams.set('shader-id',String(id));if(url.href!==location.href)history[mode+'State'](null,'',url);}
function resize(){const w=Math.max(1,canvas.clientWidth),h=Math.max(1,canvas.clientHeight),cap=current?.item.complexity==='advanced'?640000:921600;const d=Math.min(devicePixelRatio||1,1.5,Math.sqrt(cap/(w*h)))*scale;const x=Math.max(1,Math.floor(w*d)),y=Math.max(1,Math.floor(h*d));if(canvas.width!==x||canvas.height!==y){canvas.width=x;canvas.height=y;}}
function draw(now){if(!current||document.hidden||gl.isContextLost()||now-last<1000/30-1)return;const elapsed=now-last;last=now;resize();current.draw(canvas.width,canvas.height,reduced.matches?0:Math.max(0,(now-start)/1000),quality,reduced.matches);if(!current.remembered&&!gl.isContextLost()&&gl.getError()===gl.NO_ERROR){current.remembered=true;remember(current.item.id);}if(qualitySelect.value==='auto'&&Number.isFinite(elapsed)){autoSlow=elapsed>70?autoSlow+1:Math.max(0,autoSlow-1);if(autoSlow>=12){scale=Math.max(.48,scale*.85);quality=Math.max(.0,quality-.25);autoSlow=0;}}}
function tick(now){frame=0;try{draw(now);}catch(e){console.error(e);status.textContent='Rendering interrupted. Select another shader.';return;}if(!document.hidden&&!reduced.matches&&current&&!gl.isContextLost())frame=requestAnimationFrame(tick);}
function wake(){if(frame)cancelAnimationFrame(frame);frame=0;last=-Infinity;if(!document.hidden)tick(performance.now());}
function describe(){description.textContent=current?current.item.name+' · '+current.item.tags.join(' · '):'';}
function waitForIdle(signal){
 return new Promise((resolve,reject)=>{
  if(signal?.aborted){reject(new DOMException('Shader preload aborted','AbortError'));return;}
  let handle=null;const idle=typeof requestIdleCallback==='function';
  const cleanup=()=>signal?.removeEventListener('abort',abort);
  const finish=()=>{cleanup();resolve();};
  const abort=()=>{if(idle&&handle!==null)cancelIdleCallback(handle);else if(handle!==null)clearTimeout(handle);cleanup();reject(new DOMException('Shader preload aborted','AbortError'));};
  if(idle)handle=requestIdleCallback(finish,{timeout:1200});else handle=setTimeout(finish,32);
  signal?.addEventListener('abort',abort,{once:true});
 });
}
async function getText(path,signal,lowPriority=false){
 const shared=path==='library/common.glsl'||path==='library/ray.glsl'||path==='library/volume.glsl';
 if(shared&&helperTextCache.has(path))return helperTextCache.get(path);
 const options={signal};if(lowPriority)options.priority='low';
 const r=await fetch(sourceUrl(path),options);if(!r.ok)throw Error('HTTP '+r.status+' '+path);
 const source=await r.text();if(shared&&!signal?.aborted)helperTextCache.set(path,source);return source;
}
function neighborItems(id){
 const index=ordered.findIndex(x=>x.id===id);if(index<0||ordered.length<2)return [];
 const result=[];
 for(const i of [(index+1)%ordered.length,(index-1+ordered.length)%ordered.length]){
  const item=ordered[i];if(item.id!==id&&!result.some(x=>x.id===item.id))result.push(item);
  if(result.length>=PRELOAD_COUNT)break;
 }
 return result;
}
function isPreloadTarget(id){return !!current&&neighborItems(current.item.id).some(x=>x.id===id);}
async function preloadOne(job){
 const {item,controller}=job,signal=controller.signal;
 try{
  await waitForIdle(signal);
  if(signal.aborted||!isPreloadTarget(item.id)||gl.isContextLost())return null;
  const paths=['library/common.glsl',...item.requires.map(x=>'library/'+x+'.glsl'),item.source];
  const parts=await Promise.all(paths.map(path=>getText(path,signal,true)));
  if(signal.aborted||!isPreloadTarget(item.id)||gl.isContextLost())return null;
  const source=parts.join('\n');
  const experience=await prepareExperience(gl,item,source,signal);
  if(signal.aborted||!isPreloadTarget(item.id)||gl.isContextLost()){experience.dispose();return null;}
  const entry={item,source,experience};experienceCache.set(item.id,entry);return entry;
 }catch(e){if(e.name!=='AbortError')console.warn('Shader preload failed for '+item.id,e);return null;}
}
async function pumpPreloads(){
 if(preloadRunning)return;preloadRunning=true;
 while(preloadQueue.length){
  const job=preloadQueue.shift();activePreloadJob=job;let entry=null;
  try{entry=await preloadOne(job);}catch(e){console.warn('Shader preload queue failed',e);}
  finally{
   job.resolve(entry);if(preloadJobs.get(job.item.id)===job)preloadJobs.delete(job.item.id);
   activePreloadJob=null;
   if(job.controller.signal.aborted&&current&&!document.hidden){
    if(typeof queueMicrotask==='function')queueMicrotask(syncPreloads);else Promise.resolve().then(syncPreloads);
   }
  }
 }
 preloadRunning=false;
}
function queuePreload(item){
 const controller=new AbortController();let resolve;
 const job={item,controller,promise:new Promise(r=>{resolve=r;}),resolve:null};
 job.resolve=resolve;preloadJobs.set(item.id,job);preloadQueue.push(job);void pumpPreloads();
}
function prioritizePreload(id){
 const job=preloadJobs.get(id);if(!job)return;
 const index=preloadQueue.indexOf(job);if(index>0){preloadQueue.splice(index,1);preloadQueue.unshift(job);}
 if(activePreloadJob&&activePreloadJob!==job)activePreloadJob.controller.abort();
}
function abortPreloads(){for(const job of preloadJobs.values())job.controller.abort();}
function syncPreloads(){
 if(!current||!gl||gl.isContextLost())return;
 const neighbors=neighborItems(current.item.id),keep=new Set([current.item.id,...neighbors.map(x=>x.id)]);
 for(const [id,entry] of experienceCache){
  if(!keep.has(id)){if(entry.experience!==current)entry.experience.dispose();experienceCache.delete(id);}
 }
 for(const [id,job] of preloadJobs)if(!keep.has(id))job.controller.abort();
 if(document.hidden)return;
 for(const item of neighbors)if(!experienceCache.has(item.id)&&!preloadJobs.has(item.id))queuePreload(item);
}
async function select(id,mode='push',force=false){
 const item=catalog.find(x=>x.id===id);if(!item||!gl)return;
 clearPlaybackTimer();selecting=true;desired=id;request?.abort();request=new AbortController();
 const signal=request.signal,token=++generation;status.textContent='';
 let candidate=null,candidateEntry=null,old=current,committed=false;
 try{
  if(!force)candidateEntry=experienceCache.get(id)||null;
  if(!candidateEntry&&!force){
   const pending=preloadJobs.get(id);
   if(pending){prioritizePreload(id);candidateEntry=await pending.promise;}
  }
  if(token!==generation||gl.isContextLost())return;
  if(!candidateEntry){
   const paths=['library/common.glsl',...item.requires.map(x=>'library/'+x+'.glsl'),item.source];
   const parts=await Promise.all(paths.map(path=>getText(path,signal)));
   if(token!==generation||gl.isContextLost())return;
   const source=parts.join('\n');candidateEntry={item,source,experience:createExperience(gl,item,source)};
  }
  if(token!==generation){if(candidateEntry.experience!==old&&!experienceCache.has(id))candidateEntry.experience.dispose();return;}
  candidate=candidateEntry.experience;
  const previousEntry=experienceCache.get(id);
  current=candidate;current.remembered=false;
  scale=qualitySelect.value==='standard'?.7:1;quality=qualitySelect.value==='standard'?0:1;autoSlow=0;start=performance.now();resize();
  current.draw(canvas.width,canvas.height,0,quality,reduced.matches);
  const err=gl.getError();
  if(err!==gl.NO_ERROR){current=old;if(candidate!==old){if(experienceCache.get(id)===candidateEntry)experienceCache.delete(id);candidate.dispose();}candidate=null;throw Error('WebGL draw error '+err);}
  experienceCache.set(id,candidateEntry);
  if(previousEntry&&previousEntry.experience===old&&old!==candidate)old.dispose();
  committed=true;remember(id);current.remembered=true;document.title=item.name+' — Luminary Labs';canvas.setAttribute('aria-label',item.name);
  setUrl(id,mode==='pop'?'replace':mode);describe();wake();syncPreloads();
 }catch(e){
  if(token!==generation||e.name==='AbortError'){if(!committed&&candidate&&candidate!==old&&!experienceCache.has(id))candidate.dispose();return;}
  if(!committed&&candidate&&candidate!==old){if(experienceCache.get(id)?.experience===candidate)experienceCache.delete(id);candidate.dispose();if(current===candidate)current=old;}
  console.error(e);status.textContent='Shader unavailable. Use an arrow to continue.';if(current)wake();
 }finally{if(token===generation){selecting=false;schedulePlayback();}}
}
function options(el,items,first){el.replaceChildren(new Option(first,''),...items.map(([v,n])=>new Option(n,v)));}
function tagOptions(){const previous=tag.value;const set=[...new Set(catalog.filter(r=>!cat.value||r.category===cat.value).flatMap(r=>r.tags))].sort();options(tag,set.map(x=>[x,x.replaceAll('-',' ')]),'All techniques & themes');if(set.includes(previous))tag.value=previous;}
function updateOrder({choose=true}={}){ordered=orderCatalog(catalog,{category:cat.value,tag:tag.value,sort:sort.value});count.textContent=ordered.length+' / '+catalog.length+' shaders';prev.disabled=next.disabled=ordered.length<2;if(ordered.length<2)pausePlayback();else{updatePlaybackUI();schedulePlayback();}if(!ordered.length){status.textContent='No matching shaders.';syncPreloads();return;}if(choose&&!ordered.some(x=>x.id===desired))select(ordered[0].id);else syncPreloads();}
function navigate(delta,mode='push'){if(!ordered.length)return;let i=ordered.findIndex(x=>x.id===desired);if(i<0)i=delta>0?-1:0;return select(ordered[(i+delta+ordered.length)%ordered.length].id,mode);}
function openMenu(open){panel.hidden=!open;toggle.setAttribute('aria-expanded',String(open));if(open){describe();cat.focus();}schedulePlayback();}
function resetFilters(){cat.value='';tagOptions();tag.value='';updateOrder({choose:false});}
prev.onclick=()=>navigate(-1);next.onclick=()=>navigate(1);toggle.onclick=()=>openMenu(panel.hidden);cat.onchange=()=>{tagOptions();updateOrder();openMenu(false);toggle.focus();};tag.onchange=sort.onchange=()=>{updateOrder();openMenu(false);toggle.focus();};qualitySelect.onchange=()=>{scale=qualitySelect.value==='standard'?.7:1;quality=qualitySelect.value==='standard'?0:1;autoSlow=0;wake();openMenu(false);toggle.focus();};
document.addEventListener('pointerdown',e=>{if(!panel.hidden&&!panel.contains(e.target)&&!toggle.contains(e.target))openMenu(false);});
async function copy(){if(!current)return;try{await navigator.clipboard.writeText(current.source);status.textContent='Shader source copied';setTimeout(()=>{if(status.textContent==='Shader source copied')status.textContent='';},1400);}catch{status.textContent='Copy unavailable in this browser.';}}
window.addEventListener('keydown',e=>{if(e.key==='Escape'){if(!panel.hidden){openMenu(false);toggle.focus();}else location.assign('/');return;}if(e.altKey||e.ctrlKey||e.metaKey||e.repeat||['SELECT','INPUT','TEXTAREA','BUTTON'].includes(document.activeElement?.tagName)&&!panel.hidden)return;if(e.target?.isContentEditable||['SELECT','INPUT','TEXTAREA'].includes(e.target?.tagName))return;if(e.code==='Space'||e.key===' '){e.preventDefault();togglePlayback();}else if(e.key==='ArrowUp'||e.key==='ArrowDown'){e.preventDefault();changePlayback(e.key==='ArrowUp'?-1:1);}else if(e.key==='ArrowLeft'||e.key==='ArrowRight'){e.preventDefault();navigate(e.key==='ArrowLeft'?-1:1);}else if(e.key.toLowerCase()==='c')copy();});
window.addEventListener('popstate',()=>{if(!catalog.length)return;const id=resolveId(catalog,new URL(location.href).searchParams.get('shader-id'),remembered());if(!ordered.some(r=>r.id===id))resetFilters();select(id,'pop');});
window.addEventListener('resize',wake);document.addEventListener('visibilitychange',()=>{if(document.hidden){clearPlaybackTimer();abortPreloads();hiddenAt=performance.now();if(frame)cancelAnimationFrame(frame);frame=0;}else{if(hiddenAt!==null){start+=performance.now()-hiddenAt;hiddenAt=null;}wake();schedulePlayback();syncPreloads();}});reduced.addEventListener('change',()=>{if(current&&current.mode==='multipass')select(current.item.id,'replace',true);else wake();});
canvas.addEventListener('webglcontextlost',e=>{e.preventDefault();request?.abort();abortPreloads();generation++;selecting=false;pausePlayback();current=null;experienceCache.clear();if(frame)cancelAnimationFrame(frame);frame=0;status.textContent='Graphics context lost. Waiting for recovery.';});canvas.addEventListener('webglcontextrestored',()=>{updatePlaybackUI();if(catalog.length)select(desired??catalog[0].id,'replace');});
async function init(){if(!gl){status.textContent='WebGL 2 is unavailable on this device.';return;}try{const r=await fetch(sourceUrl('catalog.json'));if(!r.ok)throw Error('HTTP '+r.status);catalog=validateCatalog(await r.json());options(cat,Object.entries(categories).filter(([k])=>catalog.some(x=>x.category===k)),'All shaders');tagOptions();updateOrder({choose:false});toggle.disabled=false;await select(resolveId(catalog,new URL(location.href).searchParams.get('shader-id'),remembered()),'replace');}catch(e){console.error(e);status.textContent='Shader catalog unavailable.';}}
init();
