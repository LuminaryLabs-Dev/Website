float canopy(vec2 q){float a=noise2(q*.14);float b=noise2(q*.31+17.);float river=abs(q.x-4.*sin(q.y*.12));return (1.7+6.*a*a+2.2*b)*smoothstep(1.2,4.2,river);}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel); vec2 q=p*vec2(26.,20.);float t=uTime*.25;
 vec3 c=vec3(.012,.035,.052)+vec3(.025,.05,.06)*exp(-dot(p,p));
 float aa=max(.045,26.*2./min(uResolution.x,uResolution.y));
 for(int i=-13;i<=1;i++){
  float row=floor(q.y/.3969)+float(i);float z=row*.63;
  float x=floor(q.x+z*.34+.5);vec2 world=vec2(x,z);float h=canopy(world);
  vec2 proj=vec2(x-z*.34,z*.63+h*.52);float dist=length((q-proj)*vec2(1.,1.2));
  float dotmask=1.-smoothstep(.16,.16+aa,dist);float scan=exp(-abs(z-28.*sin(t))*.28);
  vec3 pigment=mix(vec3(.055,.25,.38),vec3(.74,.93,.43),sat(h/9.));
  c+=dotmask*pigment*(.42+1.1*scan);
 }
 c*=1.-.17*min(3.,dot(p,p));color=vec4(clamp(c,0.,1.),1.);
}
