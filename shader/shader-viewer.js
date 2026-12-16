// Stable v1 embed. Only the pointer to a release floats. Never import code from a moving branch.
const cdn='https://cdn.jsdelivr.net/gh/LuminaryLabs-Dev/Shaders@';
const raw='https://raw.githubusercontent.com/LuminaryLabs-Dev/Shaders/';
const valid=(value,n)=>typeof value==='string' && value.length===n && /^[a-f0-9]+$/.test(value);
async function release(url){
 const response=await fetch(url,{cache:'no-cache',signal:AbortSignal.timeout(5500),credentials:'omit'});
 if(!response.ok)throw Error('Release unavailable');
 const r=await response.json();
 if(r.schema!==1||!valid(r.revision,40)||!valid(r.indexHash,64))throw Error('Invalid release');
 return r;
}

async function fetchViewer(){
 let pin;
 try{pin=await release(raw+'main/viewer/release.json')}
 catch{pin=await release(cdn+'main/viewer/release.json')}
 const base=cdn+pin.revision+'/';
 let timer;
 try{
  const viewer=await Promise.race([
   import(base+'viewer/viewer.js'),
   new Promise((_,reject)=>{timer=setTimeout(()=>reject(Error('Viewer timeout')),8000)})
  ]);
  return {viewer,...pin,base,fallback:[raw+pin.revision+'/']};
 }finally{clearTimeout(timer)}
}
let latest;
function resolveViewer(){
 return latest??=fetchViewer().catch(error=>{latest=null;throw error});
}

class ShaderViewer extends HTMLElement {
 static observedAttributes=['shader-id','surface'];
 #life;
 #app;
 constructor(){
  super();
  this.attachShadow({mode:'open'});
 }
 get shaderId(){return this.#app?.id??null}
 set shaderId(id){this.select(id)}
 select(id){return this.#app?this.#app.select(id):this.setAttribute('shader-id',String(id))}
 attributeChangedCallback(name,old,value){
  if(old===value||!this.#app)return;
  if(name==='surface')this.#app.surface(value);
  else this.#app.select(value);
 }
 async connectedCallback(){
  if(this.#life)return;
  this.#life=new AbortController();
  const {signal}=this.#life;
  const backup=this.getAttribute('backup');
  const base=backup?new URL(backup,document.baseURI):null;
  const indexHash=this.getAttribute('backup-hash');
  const canRecover=base?.origin===location.origin&&valid(indexHash,64);
  try {
   let build,data;
   try{
    build=await resolveViewer();
    if(signal.aborted)return;
    // The SDK verifies every file. Only allow a local backup of the same catalog.
    const fallback=[...build.fallback];
    if(canRecover&&build.indexHash===indexHash)fallback.push(base.href);
    data=await build.viewer.open({...build,fallback,signal});
   }catch(error){
    if(signal.aborted)return;
    if(!canRecover)throw error;
    console.warn('Using local shader viewer snapshot',error);
    build={revision:'backup',viewer:await import(new URL('viewer-backup.js',base).href)};
    data=await build.viewer.open({base:base.href,fallback:[],indexHash,signal});
   }
   if(signal.aborted)return;
   this.dataset.revision=build.revision;
   this.#app=build.viewer.mount(this,data,signal);
  }catch(error){
   if(signal.aborted)return;
   console.error(error);
   this.shadowRoot.textContent='Shader gallery unavailable. Reload to retry.';
   this.dispatchEvent(new CustomEvent('viewererror',{detail:error}));
  }
 }
 disconnectedCallback(){
  this.#life?.abort();
  this.#life=null;
  this.#app=null;
  this.shadowRoot.replaceChildren();
 }
}
if(!customElements.get('shader-viewer'))customElements.define('shader-viewer',ShaderViewer);

