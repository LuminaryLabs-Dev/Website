import {RENDER_OPTIONS} from './render-profile.mjs';
import {resources} from './scene.mjs';
// Dev uses the installed engine. The static release uses its local bundled
// engine inside a worker, so native CPU rendering never blocks world ticks.
export async function createRenderClient({engine,render,canvas,workerFactory,engineModule,renderModule=engineModule}){
 if(!workerFactory){const graphics=render.installGraphicsLanguage(engine,{...RENDER_OPTIONS,canvas});await graphics.ready;for(const r of resources())await graphics.createResource(r);return graphics;}
 const worker=workerFactory(),context=canvas.getContext('2d');
 if(!context){worker.terminate();throw Error('Canvas 2D presentation unavailable');}
 let pending=null,closed=false,serial=0;
 function finish(error){if(closed)return;closed=true;worker.terminate();const p=pending;pending=null;p?.reject(error);}
 worker.onerror=e=>finish(Error(e.message||'Nexus renderer worker failed'));
 worker.onmessage=({data:m})=>{
  if(closed)return;const p=pending;if(!p||m.id!==p.id)return finish(Error('Unexpected renderer response'));
  pending=null;
  try{
   if(m.type==='error')throw Error(m.message);
   if(p.spec){const {width,height,frameId}=p.spec.frame;if(m.type!=='frame'||m.width!==width||m.height!==height||m.frameId!==frameId||!(m.pixels instanceof Uint8ClampedArray)||m.pixels.length!==width*height*4)throw Error('Invalid renderer framebuffer');
    if(canvas.width!==width)canvas.width=width;if(canvas.height!==height)canvas.height=height;
    context.putImageData(new ImageData(m.pixels,width,height),0,0);
    p.resolve({frameId,presented:true});
   }else{if(m.type!=='ready')throw Error('Renderer initialization failed');p.resolve();}
  }catch(e){p.reject(e);}
 };
 function send(type,fields,spec){if(closed||pending)return Promise.reject(Error('Renderer unavailable or busy'));const id=++serial;return new Promise((resolve,reject)=>{pending={id,spec,resolve,reject};try{worker.postMessage({type,id,...fields});}catch(e){pending=null;reject(e);}});}
 try{await send('init',{engineModule,renderModule});}catch(e){finish(e);throw e;}
 return {render:spec=>send('render',{spec},spec),dispose:()=>finish(Error('Renderer disposed'))};
}
