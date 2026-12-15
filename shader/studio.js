// Same-origin copy of the pinned SDK for CDN outages and offline testing.
import * as bundled from './sdk/index.js';
export const revision='ad2e2d507a10b59eb080eabafde4895da6fc8bb3';
const local=new URL('./',import.meta.url);
const origin='https://cdn.jsdelivr.net/gh/LuminaryLabs-Dev/Shaders@'+revision+'/';
export async function connect(){
 const indexHash='119e0896be90a4fae1ac5893811316fff6757d75a536b5fda755923b15c04cdd';
 try{
  const lib=await bundled.createLibrary({base:origin,indexHash,timeout:4000});
  const rows=await lib.catalog();
  let backup;
  return {rows,async text(path,signal,low){
   try{return await lib.text(path,signal,low)}
   catch(error){
    if(signal?.aborted)throw error;
    backup??=bundled.createLibrary({base:local,indexHash});
    return (await backup).text(path,signal,low);
   }
  }};
 }catch(e){
  console.warn('Using pinned gallery backup',e);
  const lib=await bundled.createLibrary({base:local,indexHash});
  return {rows:await lib.catalog(),text:lib.text};
 }
}
const form=document.querySelector('#studio form'),details=form.parentElement;
const field=name=>form.elements.namedItem(name);
const settings=()=>Object.fromEntries([...new FormData(form)].map(([k,v])=>[k,k==='surface'?v:+v]));
export function studio(gl,canvas,active,refresh){
 let view,angle=.55,pitch=-.28,time=0,last=0,paused=false;
 const info=form.querySelector('small');
 function update(){
  const item=active()?.item;
  const projected=field('surface').value!=='screen';
  form.querySelector('fieldset').hidden=!projected;
  info.textContent=(projected?'Projected artwork · drag to orbit':'Native artwork')+(item?.id===1?' · URP is experimental, UV only':' · URP unavailable');
  field('format').querySelector('[value=unity]').disabled=item?.id!==1;
  if(item?.id!==1&&field('format').value==='unity')field('format').value='glsl';
  field('download').disabled=!item;
 }
 form.oninput=()=>{update();refresh()};
 form.onreset=()=>{angle=.55;pitch=-.28;paused=false;field('pause').textContent='Pause';queueMicrotask(()=>{update();refresh()})};
 field('pause').onclick=()=>{paused=!paused;field('pause').textContent=paused?'Resume':'Pause';refresh()};
 field('download').onclick=()=>{
  const asset=active();if(!asset)return;
  try{
   const mode=field('format').value;
   const file=mode==='unity'?bundled.unityArchive(asset,+field('speed').value):new Blob([mode==='glsl'?asset.source:JSON.stringify(bundled.webglBundle(asset),null,2)],{type:'text/plain'});
   const a=document.createElement('a');a.href=URL.createObjectURL(file);
   a.download=(asset.item.uid||asset.item.id)+'.'+({unity:'zip',glsl:'glsl',webgl:'json'})[mode];
   a.click();setTimeout(()=>URL.revokeObjectURL(a.href),30000);
  }catch(e){info.textContent=e.message}
 };
 details.onkeydown=e=>{e.stopPropagation();if(e.key==='Escape'){details.open=false;details.querySelector('summary').focus()}};
 canvas.onpointerdown=e=>{if(field('surface').value!=='screen')canvas.setPointerCapture(e.pointerId)};
 canvas.onpointermove=e=>{if(canvas.hasPointerCapture(e.pointerId)){angle+=e.movementX*.012;pitch=Math.min(1.45,Math.max(-1.45,pitch-e.movementY*.012));refresh()}};
 canvas.addEventListener('webglcontextlost',()=>{view=null});
 update();
 return {
  reset(){time=last=0;update()},
  clock(seconds){
   const dt=Math.max(0,seconds-last);last=seconds;
   if(!paused){time+=dt*Number(field('speed').value);if(field('rotate').checked)angle+=dt*.4}
   return time;
  },
  project(){
   if(field('surface').value==='screen')return;
   view??=bundled.createProjector(gl);view.draw({...settings(),yaw:angle,pitch});
  }
 };
}
