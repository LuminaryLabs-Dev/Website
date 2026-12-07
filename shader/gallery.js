const canvas = document.querySelector('#view');
const status = document.querySelector('#status');
const prev = document.querySelector('#prev'), next = document.querySelector('#next');
const gl = canvas.getContext('webgl2', {alpha:false, antialias:false, powerPreference:'low-power'});
let catalog = [], selected = 0, current = null, request, generation = 0, frame = 0, start = 0, last = -Infinity;
const reduced = matchMedia('(prefers-reduced-motion: reduce)');
const lastShaderCookie = 'luminary_shader_id';
function rememberedShaderId() {
  try {
    return document.cookie.split(';').map(part=>part.trim())
      .find(part=>part.startsWith(lastShaderCookie+'='))?.slice(lastShaderCookie.length+1) ?? null;
  } catch { return null; }
}
function rememberShader(id) {
  try {
    const secure = location.protocol==='https:' ? '; Secure' : '';
    document.cookie = lastShaderCookie+'='+id+'; Path=/shaders/; Max-Age=31536000; SameSite=Lax'+secure;
  } catch { /* Persistence is optional. */ }
}
function compile(type, source) {
  const s = gl.createShader(type);
  gl.shaderSource(s, source); gl.compileShader(s);
  if (!gl.getShaderParameter(s, gl.COMPILE_STATUS)) { const error = gl.getShaderInfoLog(s); gl.deleteShader(s); throw Error(error); }
  return s;
}
function program(source) {
  let vs, fs, p;
  try {
    vs = compile(gl.VERTEX_SHADER, '#version 300 es\nvoid main(){gl_Position=vec4(float((gl_VertexID<<1)&2)*2.0-1.0,float(gl_VertexID&2)*2.0-1.0,0,1);}');
    fs = compile(gl.FRAGMENT_SHADER, '#version 300 es\nprecision highp float;\nuniform vec2 uResolution;\nuniform float uTime;\nout vec4 fragColor;\n'+source+'\nvoid main(){mainImage(fragColor,gl_FragCoord.xy);}');
    p = gl.createProgram(); gl.attachShader(p,vs); gl.attachShader(p,fs); gl.linkProgram(p);
    if (!gl.getProgramParameter(p,gl.LINK_STATUS)) throw Error(gl.getProgramInfoLog(p));
    return {p, resolution:gl.getUniformLocation(p,'uResolution'), time:gl.getUniformLocation(p,'uTime'), source};
  } catch(e) { if(p) gl.deleteProgram(p); throw e; }
  finally { if(vs) gl.deleteShader(vs); if(fs) gl.deleteShader(fs); }
}
function resize() {
  const w=Math.max(1,canvas.clientWidth), h=Math.max(1,canvas.clientHeight);
  const scale=Math.min(devicePixelRatio||1,1.5,Math.sqrt(921600/(w*h)));
  const x=Math.max(1,Math.floor(w*scale)), y=Math.max(1,Math.floor(h*scale));
  if(canvas.width!==x||canvas.height!==y){canvas.width=x;canvas.height=y;}
}
function draw(now) {
  if(!current||document.hidden||gl.isContextLost()) return;
  if(now-last<1000/30-1) return;
  last=now; resize(); gl.viewport(0,0,canvas.width,canvas.height); gl.useProgram(current.p);
  gl.uniform2f(current.resolution,canvas.width,canvas.height); gl.uniform1f(current.time,reduced.matches?0:(now-start)/1000); gl.drawArrays(gl.TRIANGLES,0,3);
  if(!current.remembered&&!gl.isContextLost()&&gl.getError()===gl.NO_ERROR){
    current.remembered=true; rememberShader(current.id);
  }
}
function tick(now){frame=0;draw(now);if(!document.hidden&&!reduced.matches&&current&&!gl.isContextLost())frame=requestAnimationFrame(tick);}
function wake(){if(frame)cancelAnimationFrame(frame);frame=0;last=-Infinity;if(!document.hidden)tick(performance.now());}
function indexFromUrl(){
  const explicitId=new URL(location.href).searchParams.get('shader-id');
  const id=explicitId ?? rememberedShaderId();
  const i=catalog.findIndex(s=>String(s.id)===id);
  return i<0?0:i;
}
function setUrl(id, mode){const url=new URL(location.href);url.searchParams.set('shader-id',String(id));history[mode+'State'](null,'',url);}
async function select(index,mode='push'){
  selected=(index+catalog.length)%catalog.length; const item=catalog[selected]; const token=++generation;
  request?.abort(); request=new AbortController();
  if(mode!=='pop')setUrl(item.id,mode); else if(new URL(location.href).searchParams.get('shader-id')!==String(item.id))setUrl(item.id,'replace');
  status.textContent='';
  try{
    const response=await fetch(new URL(item.source,import.meta.url),{signal:request.signal});
    if(!response.ok)throw Error('HTTP '+response.status);const source=await response.text();
    if(token!==generation||gl.isContextLost())return;
    const candidate=program(source);if(current)gl.deleteProgram(current.p);current={...candidate,id:item.id,remembered:false};start=performance.now();document.title=item.name+' — Luminary Labs';canvas.setAttribute('aria-label',item.name);wake();
  }catch(e){if(token!==generation||e.name==='AbortError')return;console.error(e);status.textContent='Shader unavailable. Use an arrow to continue.';}
}
async function copy(){if(!current)return;try{await navigator.clipboard.writeText(current.source);status.textContent='Shader copied';setTimeout(()=>{if(status.textContent==='Shader copied')status.textContent='';},1400);}catch{status.textContent='Copy unavailable in this browser.';}}
prev.onclick=()=>select(selected-1);next.onclick=()=>select(selected+1);
window.addEventListener('keydown',e=>{if(e.altKey||e.ctrlKey||e.metaKey||e.repeat)return;if(e.key==='Escape'){location.assign('/');return;}if(!catalog.length||!gl)return;if(e.key==='ArrowLeft'||e.key==='ArrowRight'){e.preventDefault();select(selected+(e.key==='ArrowLeft'?-1:1));}else if(e.key.toLowerCase()==='c')copy();});
window.addEventListener('popstate',()=>{if(catalog.length&&gl)select(indexFromUrl(),'pop');});
window.addEventListener('resize',wake);document.addEventListener('visibilitychange',wake);reduced.addEventListener('change',wake);
canvas.addEventListener('webglcontextlost',e=>{e.preventDefault();request?.abort();generation++;current=null;if(frame)cancelAnimationFrame(frame);frame=0;status.textContent='Graphics context lost. Waiting for recovery.';});
canvas.addEventListener('webglcontextrestored',()=>{if(catalog.length)select(selected,'replace');});
async function init(){if(!gl){status.textContent='WebGL 2 is unavailable on this device.';return;}try{const response=await fetch(new URL('catalog.json',import.meta.url));if(!response.ok)throw Error('HTTP '+response.status);catalog=await response.json();if(!Array.isArray(catalog)||!catalog.length||new Set(catalog.map(s=>s.id)).size!==catalog.length||catalog.some(s=>!Number.isSafeInteger(s.id)||s.id<1||typeof s.name!=='string'||!/^library\/[\w-]+\.glsl$/.test(s.source)))throw Error('Invalid catalog');prev.disabled=next.disabled=false;await select(indexFromUrl(),'replace');}catch(e){console.error(e);catalog=[];status.textContent='Shader catalog unavailable.';}}
init();
