// Jacquard Loom — continuous crimped warp and weft, analytic shading.
vec3 jlYarn(vec2 q, vec2 cell, float axis, vec3 dye, vec2 slope, float aa, float footprint){
 vec2 f=fract(q)-.5;
 float x=mix(f.x,f.y,axis), a=mix(q.y,q.x,axis);
 // Alternation is encoded continuously along each strand, including cell seams.
 float phase=PI*(a-.5+mix(cell.x,cell.y,axis)+axis);
 float crimp=.16*cos(phase), dz=-.16*PI*sin(phase);
 float r=clamp(x/.465,-.997,.997), h=sqrt(max(.006,1.-r*r));
 float crossSlope=-.34*r/(.465*h);
 vec2 grad=mix(vec2(crossSlope,dz),vec2(dz,crossSlope),axis)+slope;
 vec3 n=normalize(vec3(-grad,1.));
 vec3 light=normalize(vec3(-.52,.62,.74));
 vec3 halfway=normalize(light+vec3(0.,0.,1.));
 float diff=.48+.68*max(0.,dot(n,light));
 vec3 tangent=normalize(mix(vec3(0.,1.,dz),vec3(1.,0.,dz),axis));
 float nh=max(0.,dot(n,halfway));
 float th=1.-abs(dot(tangent,halfway));
 float nh2=nh*nh, th2=th*th;
 float spec=nh2*nh2*nh2*nh2*nh*th2*th2*th*.29;
 float fiberPhase=6.2831853*(x*4.5+a*.65);
 float bandwidth=6.2831853*5.15*footprint;
 float fiber=1.+.18*cos(fiberPhase)*clamp(1.-bandwidth/6.2831853,0.,1.);
 fiber*=.94+.06*cos(6.2831853*(a*.23+mix(cell.x,cell.y,axis)*.37));
 if(uQuality>.5){
  float fine=6.2831853*(x*9.+a*.92);
  fiber+=.055*cos(fine)*clamp(1.-9.92*footprint,0.,1.);
 }
 float edge=1.-smoothstep(.44-aa,.465+aa,abs(x));
 vec3 c=dye*diff*fiber+spec*vec3(.91,.82,.63);
 c*=.86+.14*smoothstep(-.16,.16,crimp);
 return mix(vec3(.018,.024,.026),c,edge);
}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel),q=rot(.18)*p*20.;
 // Material coordinates remain attached to the continuously bending cloth.
 float t=uTime*.28;
 q+=vec2(.7*sin(p.y*3.+t),.7*cos(p.x*3.+t));
 q+=.19*vec2(sin(2.1*p.y-.7*t),sin(2.8*p.x+.65*t));
 vec2 cell=floor(q),f=fract(q)-.5;
 // Woven medallions: a central gold diamond, narrow bronze outline,
 // contrasting inner lozenge and tiny secondary diamond between medallions.
 vec2 m=abs(fract(cell/20.+.5)-.5);
 float d=m.x+m.y;
 float mainGold=1.-smoothstep(.28,.34,d);
 float outline=(1.-smoothstep(.39,.44,d))*smoothstep(.33,.38,d);
 float inset=1.-smoothstep(.075,.13,d);
 float inter=1.-smoothstep(.055,.10,abs(m.x-.5)+abs(m.y-.5));
 vec3 warp=mix(vec3(.055,.25,.26),vec3(.83,.52,.18),mainGold);
 vec3 weft=mix(vec3(.08,.20,.24),vec3(.98,.76,.35),mainGold);
 warp=mix(warp,vec3(.56,.30,.09),max(outline,inter));
 weft=mix(weft,vec3(.83,.50,.19),max(outline,inter));
 warp=mix(warp,vec3(.035,.25,.24),inset);weft=mix(weft,vec3(.10,.36,.30),inset);
 float fold=4.*p.y+1.1*sin(p.x*2.)-uTime*.34;
 float broad=2.5*p.x-1.3*p.y+uTime*.19;
 vec2 slope=.38*cos(fold)*vec2(.55*cos(p.x*2.),1.)+.13*cos(broad)*vec2(1.,-.52);
 float footprint=max(fwidth(q.x),fwidth(q.y));
 float aa=clamp(footprint*.48,.012,.18);
 float z0=.34*sqrt(max(0.,1.-(f.x/.465)*(f.x/.465)))+.16*cos(PI*(q.y-.5+cell.x));
 float z1=.34*sqrt(max(0.,1.-(f.y/.465)*(f.y/.465)))+.16*cos(PI*(q.x-.5+cell.y+1.));
 float w=smoothstep(-aa,aa,z1-z0);
 float m0=1.-smoothstep(.44-aa,.465+aa,abs(f.x)),m1=1.-smoothstep(.44-aa,.465+aa,abs(f.y));
 vec3 a=jlYarn(q,cell,0.,warp,slope,aa,footprint),b=jlYarn(q,cell,1.,weft,slope,aa,footprint);
 vec3 c=mix(mix(b,a,m0),mix(a,b,m1),w);
 c*=.84+.16*cos(fold);
 c*=.94+.06*cos(broad);
 color=vec4(clamp(c,0.,1.),1.);
}
