// Same-origin copy of the pinned SDK for CDN outages and offline testing.
import * as bundled from './sdk/index.js';
export const revision='ef771f279b03cab1757040745e3c77369752de01';
const local=new URL('./',import.meta.url);
const origin='https://cdn.jsdelivr.net/gh/LuminaryLabs-Dev/Shaders@'+revision+'/';
export async function connect(){
 const indexHash='24ebbabbcbec667405957ec30cfee9195c98511f6f1ff80ab2e2d01d93d0ccb4';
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
const form=document.querySelector('#studio form');
const field=name=>form.elements.namedItem(name);
const settings=()=>Object.fromEntries([...new FormData(form)].map(([k,v])=>[k,k==='surface'?v:+v]));
export function studio(gl,canvas,active,refresh){
 let view,angle=.55,pitch=-.28,time=0,last=0,paused=false;
 const info=document.querySelector('#status');
 const triggers=[...form.querySelectorAll('[aria-controls]')];
 const popup=b=>document.getElementById(b.getAttribute('aria-controls'));
 function close(){
  for(const b of triggers){popup(b).hidden=true;b.setAttribute('aria-expanded','false')}
 }
 for(const b of triggers){
  const list=popup(b),name=b.dataset.picker;
  if(name){
   for(const option of field(name).options){
    const choice=document.createElement('button');
    choice.type='button';choice.textContent=option.text;
    choice.onclick=()=>{field(name).value=option.value;close();update();refresh();b.focus()};
    list.append(choice);
   }
  }
  b.onclick=()=>{
   const open=list.hidden;close();
   if(open){
    list.hidden=false;b.setAttribute('aria-expanded','true');
    list.querySelector('[aria-pressed=true]')?.focus();
   }
  };
 }
 for(const event of ['pointerdown','focusin'])document.addEventListener(event,e=>{
  if(!form.contains(e.target))close();
 });
 form.onkeydown=e=>{
  e.stopPropagation();
  const b=triggers.find(x=>!popup(x).hidden);
  if(!b)return;
  if(e.key==='Escape'){close();b.focus()}
  if(b.dataset.picker&&['ArrowUp','ArrowDown'].includes(e.key)){
   e.preventDefault();
   const options=[...popup(b).querySelectorAll('button:enabled')];
   options[(options.indexOf(e.target)+(e.key==='ArrowUp'?-1:1)+options.length)%options.length].focus();
  }
 };
 function update(){
  const item=active()?.item;
  const projected=field('surface').value!=='screen';
  form.querySelector('fieldset').hidden=!projected;
  field('format').querySelector('[value=unity]').disabled=item?.id!==1;
  if(item?.id!==1&&field('format').value==='unity')field('format').value='glsl';
  for(const b of triggers.filter(b=>b.dataset.picker)){
   const select=field(b.dataset.picker),label=select.selectedOptions[0].text;
   b.querySelector('span').textContent=label;
   b.title=(select.name==='format'?'Export format':'Preview surface')+' · '+label;
   b.setAttribute('aria-label',b.title);
   [...popup(b).children].forEach((btn,i)=>{
    btn.disabled=select.options[i].disabled;
    btn.setAttribute('aria-pressed',String(select.selectedIndex===i));
   });
  }
  field('download').disabled=!item;
 }
 form.oninput=()=>{update();refresh()};
 form.onreset=()=>{angle=.55;pitch=-.28;paused=false;field('pause').textContent='Pause';queueMicrotask(()=>{update();refresh()})};
 field('pause').onclick=()=>{paused=!paused;field('pause').textContent=paused?'Resume':'Pause';refresh()};
 field('download').onclick=()=>{
  close();const asset=active();if(!asset)return;
  try{
   const mode=field('format').value;
   const file=mode==='unity'?bundled.unityArchive(asset,+field('speed').value):new Blob([mode==='glsl'?asset.source:JSON.stringify(bundled.webglBundle(asset),null,2)],{type:'text/plain'});
   const a=document.createElement('a');a.href=URL.createObjectURL(file);
   a.download=(asset.item.uid||asset.item.id)+'.'+({unity:'zip',glsl:'glsl',webgl:'json'})[mode];
   a.click();setTimeout(()=>URL.revokeObjectURL(a.href),30000);
  }catch(e){info.textContent=e.message}
 };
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
