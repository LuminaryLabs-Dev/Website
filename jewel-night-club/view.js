// R07 HOUSE mesh. Metric coordinates, Z up, triangle lighting baked from the walkthrough.
const vertex = `#version 300 es
layout(location=0) in vec3 point;
layout(location=1) in vec2 pixel;
layout(location=2) in vec2 surface;
uniform vec3 eye,forward,rightDir,up;
uniform vec2 lens;
out vec3 p;
out vec2 uv;
flat out vec2 material;
void main(){
  p=point*.001-vec3(8,20,2);
  vec3 d=p-eye;
  float depth=dot(d,forward);
  gl_Position=vec4(vec2(dot(d,rightDir),dot(d,up))*lens,depth*1.0008-.080032,depth);
  uv=pixel+.5;
  material=surface;
}`
const fragment = `#version 300 es
precision highp float;
in vec3 p;
in vec2 uv;
flat in vec2 material;
uniform sampler2D atlas;
uniform vec3 eye;
out vec4 frag;
float hash(vec2 q){
  vec3 h=fract(q.xyx*vec3(.1031,.1030,.0973));
  h+=dot(h,h.yzx+33.33);
  return fract((h.x+h.y)*h.z);
}
float noise(vec2 q){
  vec2 i=floor(q),f=fract(q);
  f=f*f*(3.-2.*f);
  return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+1.),f.x),f.y);
}
void main(){
  vec3 n=normalize(cross(dFdx(p),dFdy(p)));
  vec3 dir=normalize(p-eye);
  vec3 light=texture(atlas,uv/vec2(textureSize(atlas,0))).rgb;
  vec3 c=light*light*4.;
  int id=int(material.x);
  float metal=material.y/255.;
  vec2 q=vec2(abs(n.x)>.65?p.y:p.x,abs(n.z)>.65?p.y:p.z);
  float grain=(noise(q*48.)-.5)*(1.-smoothstep(.01,.04,length(fwidth(q))));
  if(id==1||id==6||id==11)c*=.96+grain*.23+.10*noise(q*7.);
  if(id==2){
    float row=q.y*12.6;
    c*=.84+.15*min(1.,min(18.*fract(row),42.*fract(q.x*4.2+.5*floor(row))))+.07*grain;
  }
  if(id==3||id==5){
    float plank=floor(q.x*4.);
    float hue=hash(vec2(plank,floor(q.y*.52+hash(vec2(plank,3.)))));
    c*=.82+.21*noise(q*vec2(78,3))+.23*(hue-.5)+grain*.04;
  }
  if(id==7)c*=2.2;
  if(id==9)c*=.6+.84*noise(q*19.)+.55*grain;
  if(p.z<3.68 && p.y>.12 && p.x>p.y*.385 && p.x<38.21+p.y*.385)c*=1.45;
  float fres=1.-abs(dot(dir,n));fres*=fres;
  if(id==4)c+=vec3(.14,.23,.37)*(.22+.41*max(0.,1.-2.*fract(q.x*.8+.12*q.y))+.25*noise(q*vec2(3.,.2)))*(.65+fres);
  if(id==3||id==5||id==8||metal>.25){
    vec3 r=reflect(dir,n);
    float sheen=0.;
    if(r.z>.09){
      vec2 hit=p.xy+r.xy*((3.34-p.z)/r.z);
      vec2 a=vec2((hit.x-16.7)*.77,5.*(fract(hit.y/2.15)-.5));
      vec2 b=hit-vec2(28,10.1);
      sheen=1./(1.+dot(a,a))+.6/(1.+dot(b,b));
    }
    c+=vec3(.59,.71,.93)*(.024+sheen*.34)*(.22+1.55*fres+metal);
  }
  c=sqrt(clamp(c*(1.58*c+.25)/(c*(1.58*c+.78)+.167),0.,1.));
  frag=vec4(c,1);
}`
export function createView(gl,buffer){
  const [height,count]=new Uint32Array(buffer,0,2)
  const base=720008, bytes=2048*height*3
  if(base+bytes+count*12!==buffer.byteLength)throw Error('Invalid mesh')
  const program=gl.createProgram()
  function attach(type,source){
    const s=gl.createShader(type)
    gl.shaderSource(s,source);gl.compileShader(s)
    if(!gl.getShaderParameter(s,gl.COMPILE_STATUS))throw Error(gl.getShaderInfoLog(s))
    gl.attachShader(program,s);gl.deleteShader(s)
  }
  attach(gl.VERTEX_SHADER,vertex);attach(gl.FRAGMENT_SHADER,fragment)
  gl.linkProgram(program)
  if(!gl.getProgramParameter(program,gl.LINK_STATUS))throw Error(gl.getProgramInfoLog(program))
  gl.useProgram(program)
  gl.bindTexture(gl.TEXTURE_2D,gl.createTexture())
  gl.texImage2D(gl.TEXTURE_2D,0,gl.RGB8,2048,height,0,gl.RGB,gl.UNSIGNED_BYTE,new Uint8Array(buffer,base,bytes))
  gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_MIN_FILTER,gl.LINEAR)
  gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_MAG_FILTER,gl.LINEAR)
  gl.bindBuffer(gl.ARRAY_BUFFER,gl.createBuffer())
  gl.bufferData(gl.ARRAY_BUFFER,new Uint8Array(buffer,base+bytes),gl.STATIC_DRAW)
  for(const [loc,size,type,off] of [[0,3,gl.UNSIGNED_SHORT,0],[1,2,gl.UNSIGNED_SHORT,6],[2,2,gl.UNSIGNED_BYTE,10]]){
    gl.enableVertexAttribArray(loc)
    gl.vertexAttribPointer(loc,size,type,false,12,off)
  }
  gl.enable(gl.DEPTH_TEST)
  gl.clearColor(.80,.86,.92,1)
  const [eye,fw,right,up,lens]=['eye','forward','rightDir','up','lens'].map(k=>gl.getUniformLocation(program,k))
  return (x,y,z,a,b)=>{
    const scale=Math.min(devicePixelRatio,1.6,Math.sqrt(1800000/(innerWidth*innerHeight)))
    const w=Math.round(innerWidth*scale),h=Math.round(innerHeight*scale)
    if(gl.canvas.width!==w||gl.canvas.height!==h){
      gl.canvas.width=w;gl.canvas.height=h
      gl.viewport(0,0,w,h)
    }
    const ca=Math.cos(a),sa=Math.sin(a),cb=Math.cos(b),sb=Math.sin(b)
    const f=Math.max(1.32,Math.min(1.93,1.16*w/h))
    gl.uniform2f(lens,f*h/w,f)
    gl.uniform3f(eye,x,y,z)
    gl.uniform3f(fw,ca*cb,sa*cb,sb)
    gl.uniform3f(right,sa,-ca,0)
    gl.uniform3f(up,-ca*sb,-sa*sb,cb)
    gl.clear(gl.COLOR_BUFFER_BIT|gl.DEPTH_BUFFER_BIT)
    gl.drawArrays(gl.TRIANGLES,0,count)
  }
}
