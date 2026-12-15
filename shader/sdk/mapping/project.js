import {vertexSource} from '../runtime/render-core.js';
export const surfaces=['screen','sphere','cube','plane','skybox'];
// Project the completed frame. Existing simulation and mesh passes stay intact.
const fragment=`#version 300 es
precision highp float;
uniform sampler2D imageMap;
uniform vec2 resolution,angles,offset;
uniform float zoom,tiling,turn,lighting;
uniform int mode;
out vec4 color;
mat2 rotate(float a){return mat2(cos(a),sin(a),-sin(a),cos(a));}
vec3 orbit(vec3 v){v.yz=rotate(angles.y)*v.yz;v.xz=rotate(angles.x)*v.xz;return v;}
vec2 polar(vec3 p){return vec2(atan(p.x,p.z)/6.2831853,asin(clamp(p.y,-1.,1.))/3.14159265)+.5;}
void main(){
 vec2 p=(2.*gl_FragCoord.xy-resolution)/min(resolution.x,resolution.y);
 vec3 ro=orbit(vec3(0,0,3.4)),rd=orbit(normalize(vec3(p,-2.6*zoom)));
 vec3 normal=vec3(0,0,1);
 vec2 uv;
 color=vec4(mix(vec3(.012,.017,.034),vec3(.12,.15,.20),exp(-dot(p,p)*.85)),1.);
 if(mode==1){
  float b=dot(ro,rd),h=b*b-dot(ro,ro)+1.;
  if(h<0.)return;
  normal=normalize(ro-rd*(b+sqrt(h)));uv=polar(normal);
 }else if(mode==2){
  vec3 inv=1./mix(rd,vec3(1e-6),lessThan(abs(rd),vec3(1e-6)));
  vec3 a=(-.77-ro)*inv,b=(.77-ro)*inv,lo=min(a,b),hi=max(a,b);
  float t=max(max(lo.x,lo.y),lo.z);
  if(t>min(min(hi.x,hi.y),hi.z))return;
  vec3 q=(ro+rd*t)/1.54;
  normal=-sign(rd)*step(vec3(t),lo);
  uv=.5+(lo.x==t?q.zy:lo.y==t?q.xz:q.xy);
 }else if(mode==3){
  if(abs(rd.z)<.0001||ro.z*rd.z>=0.)return;
  uv=(ro-rd*ro.z/rd.z).xy/vec2(2.3,1.55)+.5;
  if(any(greaterThan(abs(uv-.5),vec2(.5))))return;
 }else uv=polar(rd);
 uv=rotate(turn)*(uv-.5)*tiling+.5+offset;
 float l=mode==4||lighting==0.?1.:.38+.75*max(0.,dot(normal,orbit(normalize(vec3(-.5,lighting==1.?.65:1.6,1.)))));
 color=vec4(texture(imageMap,uv).rgb*l,1.);
}`;
export function createProjector(gl){
 const program=gl.createProgram(),tex=gl.createTexture();
 const dispose=()=>{gl.deleteProgram(program);gl.deleteTexture(tex)};
 for(const [type,code] of [[gl.VERTEX_SHADER,vertexSource],[gl.FRAGMENT_SHADER,fragment]]){
  const s=gl.createShader(type);gl.shaderSource(s,code);gl.compileShader(s);gl.attachShader(program,s);gl.deleteShader(s);
 }
 gl.linkProgram(program);
 if(!gl.getProgramParameter(program,gl.LINK_STATUS)){const e=gl.getProgramInfoLog(program);dispose();throw Error(e)}
 const u=Object.fromEntries('resolution angles zoom mode tiling turn lighting offset'.split(' ').map(k=>[k,gl.getUniformLocation(program,k)]));
 let w=0,h=0;
 function draw({surface='screen',yaw=.5,pitch=-.25,zoom=1,tiling=1,turn=0,lighting=1,x=0,y=0}={}){
  const mode=surfaces.indexOf(surface);if(!mode)return;if(mode<0)throw Error('Unknown surface');
  gl.activeTexture(gl.TEXTURE0);gl.bindTexture(gl.TEXTURE_2D,tex);
  if(w!==gl.drawingBufferWidth||h!==gl.drawingBufferHeight){
   w=gl.drawingBufferWidth;h=gl.drawingBufferHeight;
   gl.texImage2D(gl.TEXTURE_2D,0,gl.RGB8,w,h,0,gl.RGB,gl.UNSIGNED_BYTE,null);
   gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_MIN_FILTER,gl.LINEAR);
  }
  gl.copyTexSubImage2D(gl.TEXTURE_2D,0,0,0,0,0,w,h);
  gl.useProgram(program);gl.uniform2f(u.resolution,w,h);gl.uniform2f(u.angles,yaw,pitch);
  gl.uniform2f(u.offset,x,y);gl.uniform1i(u.mode,mode);
  for(const [k,v] of Object.entries({zoom,tiling,turn,lighting}))gl.uniform1f(u[k],v);
  gl.drawArrays(gl.TRIANGLES,0,3);gl.bindTexture(gl.TEXTURE_2D,null);
 }
 return {draw,dispose};
}
