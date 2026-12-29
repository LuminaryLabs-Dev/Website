// Stable v1 embed. Only the pointer to a release floats. Never import code from a moving branch.
const cdn='https://cdn.jsdelivr.net/gh/LuminaryLabs-Dev/Shaders@';
const raw='https://raw.githubusercontent.com/LuminaryLabs-Dev/Shaders/';
const valid=(value,n)=>typeof value==='string' && value.length===n && /^[a-f0-9]+$/.test(value);
async function release(url){
 const response=await fetch(url,{cache:'no-cache',signal:AbortSignal.timeout(9000),credentials:'omit'});
 if(!response.ok)throw Error('Release unavailable');
 const r=await response.json();
 if(r.schema!==1||(r.viewerHash!==undefined&&!valid(r.viewerHash,64))||!valid(r.revision,40)||!valid(r.indexHash,64))throw Error('Invalid release');
 return r;
}

export async function resolveShaderRelease(){
 let pin;
 try{pin=await release(raw+'main/viewer/release.json')}
 catch{pin=await release(cdn+'main/viewer/release.json')}
 return {...pin,base:cdn+pin.revision+'/',fallback:[raw+pin.revision+'/']};
}

// Serve the verified module with the host. Repository-size limits on third-party
// mirrors must not roll the application back to the original static catalog.
const bundledHash='a738de77e5a3ca2a3a54bbc1fbc91f0a085101f266d756717d95336af7623dea';
const bundledViewer=()=>import('./viewer-a738de77e5a3.js');
async function fetchViewer(){
 const pin=await resolveShaderRelease();
 let timer;
 try{
  // Legacy releases and matching factory runs use the pinned web client.
  const viewer=(!pin.viewerHash||pin.viewerHash===bundledHash)
   ? await bundledViewer()
   : await Promise.race([
      import(pin.base+'viewer/viewer.js'),
      new Promise((_,reject)=>{timer=setTimeout(()=>reject(Error('Viewer timeout')),12000)})
     ]);
  // The raw source uses the immutable catalog revision and its SHA-256 checks.
  return {...pin,viewer,base:raw+pin.revision+'/',fallback:[pin.base]};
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
  if(old===value)return;
  if(!this.#app){
   if(name==='shader-id'&&this.#life&&this.shadowRoot.querySelector('[role=status] button')){
    this.disconnectedCallback();void this.connectedCallback();
   }
   return;
  }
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
   const requested=this.getAttribute('shader-id')??(this.hasAttribute('gallery')?new URL(location.href).searchParams.get('shader-id'):null);
   // An explicit link must never silently navigate to the first entry of an older release.
   if(requested && !data.rows.some(row=>String(row.id)===requested)){
    const message=build.revision==='backup'?'This shader is unavailable in the offline gallery.':'This shader is unavailable in the loaded release.';
    const panel=document.createElement('div');
    panel.setAttribute('role','status');
    panel.style.cssText='font:16px Arial,sans-serif;color:white;background:#090b15;display:grid;place-content:center;justify-items:center;gap:1rem;text-align:center;height:100%';
    panel.textContent=message;
    const retry=document.createElement('button');
    retry.textContent='Try again';
    retry.style.cssText='cursor:pointer;background:#0008;border:none;border-radius:8px;color:white;padding:12px 20px';
    retry.onclick=()=>{latest=null;this.disconnectedCallback();void this.connectedCallback()};
    panel.append(retry);
    if(this.hasAttribute('gallery')){
     const browse=document.createElement('a'),url=new URL(location.href);
     url.searchParams.delete('shader-id');
     browse.href=url.href;browse.style.color='white';browse.textContent='Browse available shaders';
     panel.append(browse);
    }
    this.shadowRoot.replaceChildren(panel);
    this.dispatchEvent(new CustomEvent('viewererror',{detail:new Error(message)}));
    return;
   }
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

