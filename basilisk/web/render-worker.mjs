import {RENDER_OPTIONS} from './render-profile.mjs';
import {resources} from './scene.mjs';
let graphics=null,busy=false;
self.onmessage=async({data:m})=>{
 if(busy){self.postMessage({type:'error',id:m.id,message:'Renderer already has an active request'});return;}
 busy=true;
 try{
  if(m.type==='init'&&!graphics){const api=await import(m.engineModule),render=await import(m.renderModule);graphics=render.installGraphicsLanguage(api.createEngine(),RENDER_OPTIONS);await graphics.ready;for(const r of resources())await graphics.createResource(r);self.postMessage({type:'ready',id:m.id});}
  else if(m.type==='render'&&graphics){await graphics.render(m.spec);const f=graphics.capture();self.postMessage({type:'frame',id:m.id,width:f.width,height:f.height,frameId:f.frameId,pixels:f.pixels},[f.pixels.buffer]);}
  else throw Error('Invalid renderer request');
 }catch(error){self.postMessage({type:'error',id:m.id,message:error.message});}finally{busy=false;}
};
