import {check, proposal} from './core.mjs';
import {linearDecision} from './intelligence.mjs';
// Host holds authoritative state; worker extraction is paced and backpressured.
export function streamFile({file,config,execution,onProgress=()=>{},signal,workerFactory=()=>new Worker(new URL('./stream-worker.mjs',import.meta.url),{type:'module'})}){
 check(config);
 if(config.semantic.provider!=='decision')return Promise.reject(Error('Browser model provider not qualified; select decision'));
 if(signal?.aborted)return Promise.reject(Error('Cancelled'));
 const decide=linearDecision();
 return new Promise((resolve,reject)=>{
  const worker=workerFactory(),id=1;let closed=false,offset=0,busy=false;
  const finish=error=>{if(closed)return;closed=true;worker.terminate();signal?.removeEventListener('abort',abort);error?reject(error):resolve(execution.state);};
  const abort=()=>finish(Error('Cancelled'));
  signal?.addEventListener('abort',abort,{once:true});
  worker.onerror=e=>finish(Error(e.message||'Stream worker failed'));
  worker.onmessage=async({data:m})=>{
   if(closed||m.id!==id)return;
   if(m.type==='error')return finish(Error(m.message));
   if(m.type==='done')return offset===file.size&&!busy?finish():finish(Error('Incomplete stream'));
   if(m.type!=='descriptor'||busy)return finish(Error('Invalid stream sequence'));
   busy=true;
   try{
    const d=m.descriptor,n=Math.min(config.fluid.chunkBytes,file.size-offset);
    if(d?.version!==1||d.offset!==offset||d.length!==n||m.offset!==offset+n||m.size!==file.size||d.source!==String(file.name??'blob').slice(0,128)||!Array.isArray(d.tags)||d.tags.length>12||!Number.isInteger(d.hash))throw Error('Invalid descriptor');
    const context=execution.state,p=await decide(d,context,config);
    if(closed)return;
    // The inexpensive decision policy can be recomputed against current context.
    const current=execution.state;
    const command=p.revision===current.revision?p:proposal(d,current,config);
    const receipt=execution.apply(command);offset=m.offset;
    onProgress({offset,size:file.size,receipt});busy=false;
    if(!closed)worker.postMessage({type:'ack',id});
   }catch(error){finish(error);}
  };
  try{worker.postMessage({type:'start',id,file,config:structuredClone(config)});}catch(error){finish(error);}
 });
}
