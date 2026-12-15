import {validateCatalog} from '../catalog/catalog.js';
import {createExperience} from '../runtime/render-core.js';
const root=new URL('../',import.meta.url);
export async function sha256(buffer){
 const bytes=new Uint8Array(await crypto.subtle.digest('SHA-256',buffer));
 return Array.from(bytes,b=>b.toString(16).padStart(2,'0')).join('');
}
export async function createLibrary({base=root,fallback=[],limit=48,timeout=10000,indexHash,signal}={}){
 const cache=new Map();
 async function read(path,hash,abort,priority='auto'){
  if(!/^(catalog\/(index|\d+)\.json|library\/[a-z0-9-]+\.glsl)$/.test(path))throw Error('Unsafe asset path');
  abort?.throwIfAborted();
  const key=path+'@'+hash;
  if(cache.has(key))return cache.get(key);
  let failure;
  for(const from of [base,...fallback]){
   try{
    const timer=AbortSignal.timeout(timeout);
    const r=await fetch(new URL(path,from),{signal:abort?AbortSignal.any([timer,abort]):timer,priority});
    if(!r.ok)throw Error(path+' HTTP '+r.status);
    const bytes=await r.arrayBuffer();
    if(hash&&await sha256(bytes)!==hash)throw Error('Integrity mismatch '+path);
    const value=new TextDecoder().decode(bytes);
    if(limit>0){cache.set(key,value);if(cache.size>limit)cache.delete(cache.keys().next().value)}
    return value;
   }catch(e){abort?.throwIfAborted();failure=e}
  }
  throw failure;
 }
 const index=JSON.parse(await read('catalog/index.json',indexHash,signal));
 if(index.schema!==1||!index.pages.length)throw Error('Invalid library version');
 const ids=new Map();
 for(const page of index.pages){
  if(!/^[a-f0-9]{64}$/.test(page.hash))throw Error('Invalid catalog digest');
  for(const id of page.ids){if(ids.has(id))throw Error('Duplicate ID');ids.set(id,page)}
 }
 async function page(p,abort){
  const rows=validateCatalog(JSON.parse(await read(p.path,p.hash,abort)));
  if(rows.length!==p.ids.length||rows.some((x,i)=>x.id!==p.ids[i]||x.hash!==index.files[x.source]))throw Error('Invalid page');
  return rows;
 }
 async function catalog(abort){return (await Promise.all(index.pages.map(p=>page(p,abort)))).flat()}
 async function text(path,abort,low){
  const hash=index.files[path];
  if(!/^[a-f0-9]{64}$/.test(hash))throw Error('Undeclared dependency '+path);
  return read(path,hash,abort,low?'low':'auto');
 }
 async function load(id,{signal}={}){
  const p=ids.get(Number(id));if(!p)throw Error('Unknown shader '+id);
  const item=(await page(p,signal)).find(x=>x.id===Number(id));
  const source=(await Promise.all([...item.dependencies,item.source].map(x=>text(x,signal)))).join('\n');
  return {item,source,profile:index.profiles[item.profile],create:gl=>createExperience(gl,item,source)};
 }
 return {catalog,text,load,size:ids.size,clear:()=>cache.clear()};
}
