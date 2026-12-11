import {check} from '../runtime/core.mjs';
import {createBasiliskRuntime} from '../runtime/web-kits.mjs';
import {sceneFrame,move,look,sectorAt,spawnCamera,MAX_PITCH,observeView,applyTraversal} from './scene.mjs';
import {RESOLUTIONS,nativeFrame} from './render-profile.mjs';
import {createRenderClient} from './render-client.mjs';
const $=id=>document.getElementById(id),canvas=$('view'),keys=new Set();
let runtime,graphics,controller,camera=spawnCamera(),stopped=false,serial=0,last=0,acc=0,renderAt=0,clock=0,lastSector=-1;
const controls=['start','save','load'];
const message=t=>$('status').textContent=t;
const movement=new Set(['KeyW','KeyA','KeyS','KeyD','ArrowUp','ArrowDown','ArrowLeft','ArrowRight','PageUp','PageDown','ShiftLeft','ShiftRight']);
async function json(name){const r=await fetch(new URL('../configs/'+name+'.json',import.meta.url));if(!r.ok)throw Error('Configuration unavailable: '+name);return r.json();}
function focusView(){canvas.focus({preventScroll:true});}
function clearInput(){keys.clear();}
let offerSignature='',rendering=false,failedResolution=null;
$('resolution').addEventListener('change',()=>{failedResolution=null;});
function requestedFrame(s,time){const [width,height]=RESOLUTIONS[$('resolution').value]??RESOLUTIONS['4k'];return nativeFrame(sceneFrame(s,camera,width,height,++serial,time));}
function currentOffers(){return runtime&&!stopped?runtime.affordances(observeView(camera,runtime.config.nexus.sectors)):[];}
function activateOffer(id){try{
 const offer=currentOffers().find(x=>x.id===id);if(!offer)throw Error('That relationship is no longer available. Look toward a connected region.');
 const count=runtime.config.nexus.sectors,receipt=runtime.interact(observeView(camera,count),{id:offer.id,revision:offer.revision});
 camera=applyTraversal(camera,receipt,count);lastSector=-1;
 $('reveal').textContent=receipt.destination===null?`Transferred ${receipt.amount} charge to region ${receipt.target+1}`:`Traversed to region ${receipt.destination+1} · ${receipt.amount} charge`;
 $('reveal').dataset.until=String(clock+3);message($('reveal').textContent);focusView();refreshOffers();
 }catch(error){message(error.message);refreshOffers();}}
function refreshOffers(){const offers=currentOffers(),signature=JSON.stringify(offers.map(x=>[x.id,x.label]));if(signature===offerSignature)return;offerSignature=signature;const panel=$('affordances');panel.replaceChildren();
 if(!offers.length){const note=document.createElement('small');note.textContent='Observe a connected region to develop an interaction.';panel.append(note);return;}
 offers.forEach((offer,i)=>{const button=document.createElement('button');button.type='button';button.textContent=(i===0?'E · ':'')+offer.label;button.onclick=()=>activateOffer(offer.id);panel.append(button);});}

function updateHUD(state,id){$('stats').textContent=`${state.sectors.filter(v=>v.discovered).length}/${state.sectors.length} regions · ${state.evolution?.branches??0} branches · ${(state.bytes/1048576).toFixed(2)} MiB`;const s=state.sectors[id];$('detail').textContent=s?`Region ${id+1} / ${s.form} · ${s.seeds.length} attention seeds`:'Outside region';$('detail').dataset.form=s?.form??'';refreshOffers();}
async function boot(){
 const [api,render,fluid,semantic,nexus]=await Promise.all([import('../engine/index.mjs'),import('../engine/index.mjs'),json('fluid'),json('semantic'),json('nexus')]);
 const config=check({fluid,semantic,nexus});if(semantic.provider!=='decision')throw Error('Browser requires decision provider');
 runtime=createBasiliskRuntime(api,config);graphics=await createRenderClient({engine:runtime.engine,render,canvas,workerFactory:()=>new Worker(new URL('./render-worker.mjs',import.meta.url),{type:'module'}),engineModule:new URL('../engine/index.mjs',import.meta.url).href});
 const initial=requestedFrame(runtime.state,0),initialResolution=$('resolution').value,started=performance.now();
 try{await graphics.render(initial);$('render-info').textContent=`${initial.frame.width} × ${initial.frame.height} native · ${Math.round(performance.now()-started)} ms/frame`;message('NexusGL native output ready. 4K is the default; choose a lower native resolution only if desired.');}catch(error){failedResolution=initialResolution;message('Initial render failed: '+error.message+' — choose another native resolution.');}
 $('rate').value=fluid.bytesPerSecond/1024;controls.forEach(id=>$(id).disabled=false);$('enter').disabled=false;$('enter').textContent='Enter world';updateHUD(runtime.state,sectorAt(camera,nexus.sectors));document.body.dataset.ready='true';requestAnimationFrame(frame);
}
async function frame(now){
 if(stopped)return;
 try{
  if(document.hidden){last=0;requestAnimationFrame(frame);return;}
  // Cap long stalls, but advance fixed world ticks independently of the draw cadence.
  const dt=last?Math.min(.5,Math.max(0,(now-last)/1000)):0;last=now;clock+=dt;
  const count=runtime.config.nexus.sectors;let remaining=dt;
  while(remaining>1e-6){const step=Math.min(.05,remaining,.25-acc);camera=move(camera,keys,step,count);remaining-=step;acc+=step;const id=sectorAt(camera,count);if(id>=0&&id!==lastSector){lastSector=id;if(!runtime.state.sectors[id].discovered){runtime.discover(id);$('reveal').textContent='Region '+(id+1)+' discovered';$('reveal').dataset.until=String(clock+3);}}
   if(acc>=.25-1e-9){runtime.tick(observeView(camera,count));acc=0;}}
  if(!rendering&&failedResolution!==$('resolution').value&&now-renderAt>=1000/30){const s=runtime.state;const spec=requestedFrame(s,clock),start=performance.now(),requestedResolution=$('resolution').value;rendering=true;renderAt=now;updateHUD(s,sectorAt(camera,count));if(Number($('reveal').dataset.until)<clock)$('reveal').textContent='';
   void graphics.render(spec).then(()=>{if(!stopped)$('render-info').textContent=`${spec.frame.width} × ${spec.frame.height} native · ${Math.round(performance.now()-start)} ms/frame`;}).catch(error=>{failedResolution=requestedResolution;if(!stopped)message('Render failed: '+error.message+' — choose another native resolution.');}).finally(()=>{rendering=false;});}
  requestAnimationFrame(frame);
 }catch(error){fail(error);}
}
function fail(error){stopped=true;controller?.abort();controls.forEach(id=>$(id).disabled=true);$('enter').disabled=true;document.body.dataset.ready='false';message('Nexus runtime blocked: '+error.message);}
function enter(){if(!runtime||stopped)return;focusView();if(typeof canvas.requestPointerLock==='function'){try{Promise.resolve(canvas.requestPointerLock()).catch(()=>message('Mouse lock unavailable. Use arrow keys and Page Up/Down.'));}catch{message('Mouse lock unavailable. Use arrow keys and Page Up/Down.');}}}
$('enter').onclick=enter;canvas.addEventListener('click',enter);
document.addEventListener('pointerlockchange',()=>{clearInput();const locked=document.pointerLockElement===canvas;document.body.dataset.locked=String(locked);$('enter').textContent=locked?'Exploring':'Enter world';if(locked)focusView();});
document.addEventListener('pointerlockerror',()=>message('Mouse lock unavailable. Keyboard look remains active.'));
document.addEventListener('mousemove',e=>{if(document.pointerLockElement===canvas&&Number.isFinite(e.movementX)&&Number.isFinite(e.movementY))camera=look(camera,e.movementX*.0025,-e.movementY*.0025);});
window.addEventListener('keydown',e=>{if(movement.has(e.code)&&!['INPUT','BUTTON','SELECT','TEXTAREA'].includes(document.activeElement?.tagName)){e.preventDefault();keys.add(e.code);}});
window.addEventListener('keydown',e=>{if(e.code==='KeyE'&&!e.repeat&&!['INPUT','BUTTON','SELECT','TEXTAREA'].includes(document.activeElement?.tagName)){const first=currentOffers()[0];if(first){e.preventDefault();activateOffer(first.id);}}});
window.addEventListener('keyup',e=>keys.delete(e.code));window.addEventListener('blur',clearInput);document.addEventListener('visibilitychange',()=>{if(document.hidden)clearInput();});
$('start').onclick=async()=>{const file=$('file').files[0];if(!file||controller||stopped)return;const config=runtime.config;config.fluid.bytesPerSecond=Number($('rate').value)*1024;
 try{check(config);}catch(e){message(e.message);return;}
 controller=new AbortController();$('start').disabled=$('load').disabled=true;$('cancel').disabled=false;$('progress').value=0;focusView();
 try{await runtime.engine.kitBindings.basiliskFluid({file,config,execution:runtime,signal:controller.signal,onProgress:({offset,size,receipt})=>{$('progress').value=size?offset/size:1;message((receipt.deferred?'Deferred: ':'Manifested: ')+receipt.form+' / region '+(receipt.sector+1));}});$('progress').value=1;message('Stream complete.');}catch(e){message(e.message);}finally{controller=null;$('cancel').disabled=true;if(!stopped)$('start').disabled=$('load').disabled=false;}
};
$('cancel').onclick=()=>controller?.abort();
$('save').onclick=()=>{try{localStorage.setItem('basilisk.nexus.v1',JSON.stringify({version:1,world:runtime.save(),camera}));message('World and viewpoint saved.');}catch(e){message(e.message);}};
$('load').onclick=()=>{try{if(controller)return;const v=JSON.parse(localStorage.getItem('basilisk.nexus.v1'));if(v?.version!==1||![v.camera?.x,v.camera?.z,v.camera?.yaw].every(Number.isFinite)||v.camera.pitch!==undefined&&(!Number.isFinite(v.camera.pitch)||Math.abs(v.camera.pitch)>MAX_PITCH)||sectorAt(v.camera,runtime.config.nexus.sectors)<0)throw Error('Invalid or missing save');runtime.restore(v.world);camera=look({...v.camera,pitch:v.camera.pitch??-.04},0,0);lastSector=-1;acc=0;clock=runtime.state.tick*.25;message('World restored.');focusView();}catch(e){message(e.message);}};
window.addEventListener('pagehide',()=>{stopped=true;controller?.abort();clearInput();void graphics?.dispose();});
window.addEventListener('pageshow',e=>{if(e.persisted)location.reload();});
boot().catch(fail);
