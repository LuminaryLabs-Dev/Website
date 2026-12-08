// Three magnetic arches rise from a braided, three-lobed coronal ribbon.
float solarSq(float x){return x*x;}
float solarRadius(float a){return 1.+.22*sin(3.*a+uTime*.22)+.035*sin(7.*a-uTime*.14);}
float density(vec3 p){
 float r=length(p.xy);if(r<.49||abs(p.z)>.76)return 0.;
 float a=atan(p.y,p.x),t=uTime*.22;
 float rr=solarRadius(a);
 float lobe=max(0.,sin(3.*a+t));
 float rise=.42*lobe*lobe;
 float outerEdge=rr+rise+.22;
 if(r>outerEdge)return 0.;
 float z=p.z-.12*sin(2.*a-t);
 float n=noise3(vec3(p.xy*12.,z*8.+t));
 float detail=noise3(vec3(p.xy*24.,z*14.-t*.7));
 float warp=.030*(n-.5)+.010*(detail-.5);
 float x=r-rr-warp,twist=3.*a+z*15.-t;
 float w=mix(1.30,1.,clamp(uQuality,0.,1.));
 float sheet=exp(-solarSq(x/.145)-solarSq(z/.39));
 float f1=exp(-solarSq((x-.047*sin(twist))/(.024*w))-solarSq(z/.235));
 float f2=exp(-solarSq((x+.065-.032*sin(twist+2.1))/(.029*w))-solarSq((z+.10)/.26));
 float loopX=x-rise-.012*(detail-.5);
 float f3=exp(-solarSq(loopX/(.026*w))-solarSq(z/(.086*w)));
 float knot=.62+.38*sin(9.*a-1.30*t+2.35*n+z*7.);
 float ring=sheet*(.11+.27*n)+(f1*(2.35+1.5*n)+f2*(1.55+1.1*n)+f3*(.75+2.35*lobe*lobe))*knot*(.84+.24*detail);
 float outer=smoothstep(.49,.62,r)*(1.-smoothstep(rr+rise+.12,rr+rise+.22,r));
 float depth=1.-smoothstep(.64,.76,abs(p.z));
 return outer*depth*ring;
}
vec3 emission(vec3 p,float d){
 float hot=smoothstep(.15,2.45,d),core=smoothstep(1.75,4.1,d);
 vec3 c=mix(vec3(.62,.009,.0007),vec3(4.25,.40,.026),hot);
 c=mix(c,vec3(8.0,3.45,.78),core);
 return c;
}
vec3 solarBackdrop(vec2 q,vec3 ro,vec3 rd){
 vec3 bg=vec3(.0014,.0022,.007)+star(q*63.)*.095;
 float b=dot(ro,rd),closest=sqrt(max(0.,dot(ro,ro)-b*b));
 float limbRadius=.60,edge=max(.002,2.0/min(uResolution.x,uResolution.y));
 float mask=1.-smoothstep(limbRadius-edge,limbRadius+edge,closest);
 float hit=sphereHit(ro,rd,limbRadius);
 if(hit>0.){
  vec3 p=ro+hit*rd,n=normalize(p);float mu=sat(dot(n,-rd));
  float gran=noise3(p*44.+vec3(0.,0.,uTime*.025));
  float limb=solarSq(solarSq(1.-mu));
  vec3 disc=vec3(.006,.0011,.00025)*(.52+gran*1.65)+vec3(.12,.017,.0015)*limb;
  bg=mix(bg,disc,mask);
 }
 float halo=exp(-solarSq((closest-limbRadius)/(.024+edge)));
 bg+=vec3(.095,.011,.0012)*halo;
 return bg;
}
void mainImage(out vec4 color,in vec2 px){
 vec2 q=uvp(px)*1.19;
 vec3 ro=vec3(0,0,-2.6),rd=normalize(vec3(q,1.65));
 color=vec4(tone(integrateVolume(ro,rd,solarBackdrop(q,ro,rd))),1.);
}
