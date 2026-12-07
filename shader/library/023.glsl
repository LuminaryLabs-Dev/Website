// Solar Prominence — a turbulent, braided coronal flux ring.
// The three-lobed incumbent radius and slow phase evolution remain the primary form.
float solarSq(float x){return x*x;}
float solarRadius(float a){return 1.+.22*sin(3.*a+uTime*.22)+.035*sin(7.*a-uTime*.14);}
float density(vec3 p){
 float r=length(p.xy);if(r<.49||r>1.53||abs(p.z)>.76)return 0.;
 float a=atan(p.y,p.x),t=uTime*.22;
 float z=p.z-.12*sin(2.*a-t);
 float rr=solarRadius(a);
 float n=noise3(vec3(p.xy*12.,z*8.+t));
 float x=r-rr-.040*(n-.5),twist=3.*a+z*15.-t;
 float w=mix(1.38,1.,clamp(uQuality,0.,1.));
 float sheet=exp(-solarSq(x/.13)-solarSq(z/.37));
 float f1=exp(-solarSq((x-.050*sin(twist))/(.027*w))-solarSq(z/.24));
 float f2=exp(-solarSq((x+.070-.034*sin(twist+2.1))/(.032*w))-solarSq((z+.1)/.27));
 float f3=exp(-solarSq((x-.082-.035*sin(twist-1.8))/(.035*w))-solarSq((z-.12)/.29));
 // Smooth phase advection, with finer turbulence restricted to the visible flux envelope.
 float knot=.64+.36*sin(9.*a-1.4*t+2.5*n+z*7.);
 float detail=noise3(vec3(p.xy*24.,z*14.-t*.7));
 float taper=smoothstep(.49,.65,r)*(1.-smoothstep(1.35,1.53,r))*(1.-smoothstep(.58,.76,abs(p.z)));
 return taper*(sheet*(.12+.42*n)+(f1*(2.1+1.8*n)+f2*(1.1+1.4*n)+f3*(.7+.9*n))*knot*(.74+.52*detail));
}
vec3 emission(vec3 p,float d){
 float hot=smoothstep(.18,2.8,d),core=smoothstep(2.,4.,d);
 return mix(vec3(1.25,.045,.006),vec3(4.9,1.55,.25),hot)+core*vec3(1.2,1.0,.48);
}
vec3 solarBackdrop(vec2 q,vec3 ro,vec3 rd){
 vec3 bg=vec3(.0015,.0025,.008)+star(q*63.)*.095;
 float b=dot(ro,rd),closest=sqrt(max(0.,dot(ro,ro)-b*b));
 float limbRadius=.60,edge=max(.002,2.0/min(uResolution.x,uResolution.y));
 float mask=1.-smoothstep(limbRadius-edge,limbRadius+edge,closest);
 // A subdued photospheric silhouette preserves the incumbent's central negative space.
 float hit=sphereHit(ro,rd,limbRadius);
 if(hit>0.){
  vec3 p=ro+hit*rd,n=normalize(p);float mu=sat(dot(n,-rd));
  float gran=noise3(p*36.+vec3(0.,0.,uTime*.035));
  vec3 disc=vec3(.0038,.0012,.0006)*(.48+gran)+vec3(.18,.023,.002)*solarSq(solarSq(1.-mu));
  bg=mix(bg,disc,mask);
 }
 bg+=vec3(.075,.010,.0014)*exp(-solarSq((closest-limbRadius)/(.012+edge)));
 return bg;
}
void mainImage(out vec4 color,in vec2 px){
 vec2 q=uvp(px)*1.19;
 vec3 ro=vec3(0,0,-2.6),rd=normalize(vec3(q,1.65));
 color=vec4(tone(integrateVolume(ro,rd,solarBackdrop(q,ro,rd))),1.);
}
