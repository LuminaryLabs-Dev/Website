// The same wrapper is consumed by the browser and the source-faithful QA harness.
export const vertexSource = '#version 300 es\nvoid main(){gl_Position=vec4(float((gl_VertexID<<1)&2)*2.0-1.0,float(gl_VertexID&2)*2.0-1.0,0,1);}';
export const meshVertex = `#version 300 es
layout(location=0) in vec3 aPosition;
uniform float uTime;
uniform vec2 uResolution;
out vec3 vObject;out vec3 vPosition;out vec3 vNormal;
void main(){float a=uTime*.25,c=cos(a),s=sin(a);vec3 p=vec3(c*aPosition.x+s*aPosition.z,aPosition.y,-s*aPosition.x+c*aPosition.z);vObject=aPosition;vPosition=p;vNormal=normalize(p);float z=3.5-p.z;float aspect=uResolution.x/uResolution.y;gl_Position=vec4(p.x*2.3/max(1.,aspect),p.y*2.3*min(1.,aspect),z*.8-1.,z);}`;
export function fragmentSource(source, mode='single-pass', update=false){return `#version 300 es
precision highp float;precision highp int;
uniform vec2 uResolution,uStateResolution;
uniform float uTime,uQuality,uBpm,uDuration;
uniform int uStep;
uniform sampler2D uState;
${mode==='mesh'?'in vec3 vObject;in vec3 vPosition;in vec3 vNormal;':''}
out vec4 fragColor;
${source}
${update?'void main(){fragColor=stepState(gl_FragCoord.xy/uStateResolution);}':'void main(){mainImage(fragColor,gl_FragCoord.xy);}'}
`;}
function compile(gl,type,source){const s=gl.createShader(type);gl.shaderSource(s,source);gl.compileShader(s);if(!gl.getShaderParameter(s,gl.COMPILE_STATUS)){const e=gl.getShaderInfoLog(s);gl.deleteShader(s);throw Error(e);}return s;}
function link(gl,vertex,fragment){let v,f,p;try{v=compile(gl,gl.VERTEX_SHADER,vertex);f=compile(gl,gl.FRAGMENT_SHADER,fragment);p=gl.createProgram();gl.attachShader(p,v);gl.attachShader(p,f);gl.linkProgram(p);if(!gl.getProgramParameter(p,gl.LINK_STATUS))throw Error(gl.getProgramInfoLog(p));return {p,uniforms:Object.fromEntries(['uResolution','uStateResolution','uTime','uQuality','uBpm','uDuration','uStep','uState'].map(n=>[n,gl.getUniformLocation(p,n)]))};}catch(e){if(p)gl.deleteProgram(p);throw e;}finally{if(v)gl.deleteShader(v);if(f)gl.deleteShader(f);}}
function sphere(){const out=[],p=(i,j)=>{const a=i*Math.PI/32,b=j*Math.PI/24;return [Math.sin(a)*Math.cos(b),Math.cos(a),Math.sin(a)*Math.sin(b)];};for(let i=0;i<32;i++)for(let j=0;j<48;j++){const a=p(i,j),b=p(i+1,j),c=p(i+1,j+1),d=p(i,j+1);out.push(...a,...b,...c,...a,...c,...d);}return new Float32Array(out);}
function idleYield(signal){
 return new Promise((resolve,reject)=>{
  if(signal?.aborted){reject(new DOMException('Shader preparation aborted','AbortError'));return;}
  let handle=null;const idle=typeof requestIdleCallback==='function';
  const cleanup=()=>signal?.removeEventListener('abort',abort);
  const finish=()=>{cleanup();resolve();};
  const abort=()=>{if(idle&&handle!==null)cancelIdleCallback(handle);else if(handle!==null)clearTimeout(handle);cleanup();reject(new DOMException('Shader preparation aborted','AbortError'));};
  if(idle)handle=requestIdleCallback(finish,{timeout:1200});else handle=setTimeout(finish,32);
  signal?.addEventListener('abort',abort,{once:true});
 });
}
async function linkPrepared(gl,vertex,fragment,signal){
 let v,f,p;const parallel=gl.getExtension('KHR_parallel_shader_compile');
 try{
  await idleYield(signal);
  v=gl.createShader(gl.VERTEX_SHADER);if(!v)throw Error('Unable to allocate vertex shader');
  gl.shaderSource(v,vertex);gl.compileShader(v);
  await idleYield(signal);
  f=gl.createShader(gl.FRAGMENT_SHADER);if(!f)throw Error('Unable to allocate fragment shader');
  gl.shaderSource(f,fragment);gl.compileShader(f);
  await idleYield(signal);
  p=gl.createProgram();if(!p)throw Error('Unable to allocate shader program');
  gl.attachShader(p,v);gl.attachShader(p,f);gl.linkProgram(p);
  if(parallel){
   while(!gl.getProgramParameter(p,parallel.COMPLETION_STATUS_KHR))await idleYield(signal);
  }else{
   await idleYield(signal);await new Promise(resolve=>setTimeout(resolve,80));
  }
  if(signal?.aborted||gl.isContextLost())throw new DOMException('Shader preparation aborted','AbortError');
  if(!gl.getShaderParameter(v,gl.COMPILE_STATUS))throw Error(gl.getShaderInfoLog(v)||'Vertex shader compilation failed');
  if(!gl.getShaderParameter(f,gl.COMPILE_STATUS))throw Error(gl.getShaderInfoLog(f)||'Fragment shader compilation failed');
  if(!gl.getProgramParameter(p,gl.LINK_STATUS))throw Error(gl.getProgramInfoLog(p)||'Shader program link failed');
  return {p,uniforms:Object.fromEntries(['uResolution','uStateResolution','uTime','uQuality','uBpm','uDuration','uStep','uState'].map(n=>[n,gl.getUniformLocation(p,n)]))};
 }catch(e){if(p)gl.deleteProgram(p);throw e;}
 finally{if(v)gl.deleteShader(v);if(f)gl.deleteShader(f);}
}
function buildExperience(gl,item,source,program,updateProgram=null){
 const mode=item.renderMode||'single-pass',resource={item,source,mode,step:0,lastTime:null,accumulator:0,resources:[]};
 const track=(kind,obj)=>{resource.resources.push([kind,obj]);return obj;};
 function dispose(){for(const [kind,obj] of resource.resources.reverse())gl['delete'+kind](obj);resource.resources=[];}
 track('Program',program.p);resource.program=program;
 if(updateProgram){track('Program',updateProgram.p);resource.update=updateProgram;}
 try{
  if(mode==='mesh'){
   const vertices=sphere();resource.count=vertices.length/3;resource.vao=track('VertexArray',gl.createVertexArray());
   const buffer=track('Buffer',gl.createBuffer());gl.bindVertexArray(resource.vao);gl.bindBuffer(gl.ARRAY_BUFFER,buffer);
   gl.bufferData(gl.ARRAY_BUFFER,vertices,gl.STATIC_DRAW);gl.enableVertexAttribArray(0);gl.vertexAttribPointer(0,3,gl.FLOAT,false,0,0);
   gl.bindVertexArray(null);gl.bindBuffer(gl.ARRAY_BUFFER,null);
  }
  if(mode==='multipass'){
   if(!resource.update)throw Error('Multipass update program unavailable');
   resource.size=256;resource.read=0;resource.targets=[];
   const floating=gl.getExtension('EXT_color_buffer_float');if(!floating)throw Error('Floating-point simulation buffers are unavailable');
   for(let i=0;i<2;i++){
    const texture=track('Texture',gl.createTexture());gl.bindTexture(gl.TEXTURE_2D,texture);
    gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_MIN_FILTER,gl.NEAREST);gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_MAG_FILTER,gl.NEAREST);
    gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_WRAP_S,gl.REPEAT);gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_WRAP_T,gl.REPEAT);
    gl.texImage2D(gl.TEXTURE_2D,0,gl.RGBA16F,resource.size,resource.size,0,gl.RGBA,gl.HALF_FLOAT,null);
    const fbo=track('Framebuffer',gl.createFramebuffer());gl.bindFramebuffer(gl.FRAMEBUFFER,fbo);
    gl.framebufferTexture2D(gl.FRAMEBUFFER,gl.COLOR_ATTACHMENT0,gl.TEXTURE_2D,texture,0);
    if(gl.checkFramebufferStatus(gl.FRAMEBUFFER)!==gl.FRAMEBUFFER_COMPLETE)throw Error('Simulation buffer incomplete');
    gl.clearColor(0,0,0,1);gl.clear(gl.COLOR_BUFFER_BIT);resource.targets.push({texture,fbo});
   }
   gl.bindFramebuffer(gl.FRAMEBUFFER,null);gl.bindTexture(gl.TEXTURE_2D,null);
  }
 }catch(e){gl.bindFramebuffer(gl.FRAMEBUFFER,null);gl.bindVertexArray(null);dispose();throw e;}
 function uniforms(p,w,h,time,quality){gl.useProgram(p.p);const u=p.uniforms;gl.uniform2f(u.uResolution,w,h);gl.uniform2f(u.uStateResolution,resource.size||1,resource.size||1);gl.uniform1f(u.uTime,time);gl.uniform1f(u.uQuality,quality);gl.uniform1f(u.uBpm,item.bpm||120);gl.uniform1f(u.uDuration,item.duration||32);gl.uniform1i(u.uStep,resource.step);gl.uniform1i(u.uState,0);}
 function advance(time,quality){const a=resource.targets[resource.read],b=resource.targets[1-resource.read];gl.bindFramebuffer(gl.FRAMEBUFFER,b.fbo);gl.viewport(0,0,resource.size,resource.size);gl.activeTexture(gl.TEXTURE0);gl.bindTexture(gl.TEXTURE_2D,a.texture);uniforms(resource.update,resource.size,resource.size,time,quality);gl.drawArrays(gl.TRIANGLES,0,3);resource.read=1-resource.read;resource.step++;}
 resource.draw=(w,h,time,quality,freeze=false)=>{gl.disable(gl.BLEND);gl.disable(gl.DEPTH_TEST);gl.bindVertexArray(null);if(mode==='multipass'){const delta=resource.lastTime===null?0:Math.max(0,Math.min(.15,time-resource.lastTime));resource.lastTime=time;if(resource.step===0){advance(0,quality);if(freeze)for(let i=0;i<24;i++)advance((i+1)/30,quality);}if(!freeze){const interval=item.id===49?1/12:1/30;resource.accumulator=Math.min(.18,resource.accumulator+delta);for(let k=0;k<5&&resource.accumulator>=interval;k++){resource.accumulator-=interval;advance(time-resource.accumulator,quality);}}gl.activeTexture(gl.TEXTURE0);gl.bindTexture(gl.TEXTURE_2D,resource.targets[resource.read].texture);}
  gl.bindFramebuffer(gl.FRAMEBUFFER,null);gl.viewport(0,0,w,h);uniforms(resource.program,w,h,time,quality);if(mode==='mesh'){gl.enable(gl.DEPTH_TEST);gl.clearColor(.012,.018,.028,1);gl.clear(gl.COLOR_BUFFER_BIT|gl.DEPTH_BUFFER_BIT);gl.bindVertexArray(resource.vao);gl.drawArrays(gl.TRIANGLES,0,resource.count);gl.bindVertexArray(null);gl.disable(gl.DEPTH_TEST);}else gl.drawArrays(gl.TRIANGLES,0,3);if(mode==='multipass')gl.bindTexture(gl.TEXTURE_2D,null);};
 resource.dispose=dispose;return resource;
}
export function createExperience(gl,item,source){
 const mode=item.renderMode||'single-pass',program=link(gl,mode==='mesh'?meshVertex:vertexSource,fragmentSource(source,mode));
 let updateProgram=null;
 if(mode==='multipass'){try{updateProgram=link(gl,vertexSource,fragmentSource(source,mode,true));}catch(e){gl.deleteProgram(program.p);throw e;}}
 return buildExperience(gl,item,source,program,updateProgram);
}
export async function prepareExperience(gl,item,source,signal){
 const mode=item.renderMode||'single-pass';let program=null,updateProgram=null;
 try{
  program=await linkPrepared(gl,mode==='mesh'?meshVertex:vertexSource,fragmentSource(source,mode),signal);
  if(mode==='multipass')updateProgram=await linkPrepared(gl,vertexSource,fragmentSource(source,mode,true),signal);
  await idleYield(signal);
  if(signal?.aborted||gl.isContextLost())throw new DOMException('Shader preparation aborted','AbortError');
 }catch(e){if(program)gl.deleteProgram(program.p);if(updateProgram)gl.deleteProgram(updateProgram.p);throw e;}
 return buildExperience(gl,item,source,program,updateProgram);
}
