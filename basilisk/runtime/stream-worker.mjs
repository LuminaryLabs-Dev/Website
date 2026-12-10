import {check, describe} from './core.mjs';
// A single in-flight descriptor. The worker never sends original bytes to the host.
let job=null, ack=null;
self.onmessage=({data:m})=>{
 if(m.type==='ack'&&job?.id===m.id&&ack){const resolve=ack;ack=null;resolve();return;}
 if(m.type==='start'&&!job)void run(m);
};
async function run({id,file,config}){
 job={id};
 try{
  check(config);if(!(file instanceof Blob)||!Number.isSafeInteger(file.size))throw Error('Invalid file');
  const {chunkBytes,bytesPerSecond}=config.fluid;
  for(let offset=0;offset<file.size;){
   const n=Math.min(chunkBytes,file.size-offset);
   await new Promise(r=>setTimeout(r,n/bytesPerSecond*1000));
   const bytes=new Uint8Array(await file.slice(offset,offset+n).arrayBuffer());
   if(bytes.length!==n)throw Error('Short read');
   const descriptor=describe(bytes,file.name??'blob',offset);offset+=n;
   await new Promise(resolve=>{ack=resolve;self.postMessage({type:'descriptor',id,descriptor,offset,size:file.size});});
  }
  self.postMessage({type:'done',id});
 }catch(error){self.postMessage({type:'error',id,message:error.message});}finally{job=null;ack=null;}
}
