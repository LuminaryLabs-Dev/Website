// Spectral Prism. An animated planar optical cross-section; the bevel is a
// stylized glass slab, not a volumetric or full spectral transport simulation.
float spBeam(vec2 p,vec2 a,vec2 b,float w){float d=seg(p,a,b)/w;return exp(-d*d);}
vec3 spSpectrum(float x){return max(vec3(0.),vec3(1.)-abs(vec3(x)-vec3(.08,.48,.88))*vec3(2.8,3.6,3.1));}
float spHit(vec2 p,vec2 d,vec2 n,float h){float k=dot(d,n);return k>0.0001?max(0.,(h-dot(p,n))/k):100.;}
// Exact unpolarized dielectric Fresnel for glass-to-air transmission.
float spFresnel(float n,float cosine){
 float ci=sat(cosine),ct2=1.-n*n*(1.-ci*ci);
 if(ct2<=0.)return 1.;
 float ct=sqrt(ct2),rs=(n*ci-ct)/max(.0001,n*ci+ct),rp=(ci-n*ct)/max(.0001,ci+n*ct);
 return sat(.5*(rs*rs+rp*rp));
}
float spFan(vec2 p,vec2 o,vec2 d,float aa){float t=dot(p-o,d);float crossDist=abs(dot(p-o,vec2(-d.y,d.x)));float w=max(aa,.009+.014*max(t,0.));float z=crossDist/w;return exp(-z*z)*smoothstep(-aa,.025,t)*exp(-max(t,0.)*.24);}
void mainImage(out vec4 color,in vec2 px){
 float fit=mix(.80,1.,smoothstep(.55,1.4,uResolution.x/uResolution.y));
 vec2 p=uvp(px)/(.94*fit);p=rot(.042*sin(uTime*.43))*(p+vec2(.13,0.));
 vec2 L=vec2(-.8660254,.5),R=vec2(.8660254,.5),B=vec2(0,-1.);
 float aa=2./min(uResolution.x,uResolution.y)/(.94*fit);
 float tri=max(max(dot(p,L)-.32,dot(p,R)-.32),dot(p,B)-.38);
 float body=1.-smoothstep(-aa,aa,tri);
 vec3 c=mix(vec3(.0018,.0035,.008),vec3(.012,.024,.042),exp(-dot(p,p)*1.18));
 vec2 bp=p-vec2(.065,.045);float back=max(max(dot(bp,L)-.32,dot(bp,R)-.32),dot(bp,B)-.38);
 float backMask=1.-smoothstep(-aa,aa,back);
 c+=backMask*vec3(.009,.018,.032);
 c+=vec3(.16,.36,.62)*exp(-abs(back)/max(.003,aa))*.23*(1.-body*.6);
 float bevel=body*(1.-smoothstep(-.034,-.004,tri));
 float stripCoord=(p.x+.22+p.y*.55)/.09;
 float strip=exp(-stripCoord*stripCoord);
 vec3 glass=mix(vec3(.012,.034,.058),vec3(.025,.074,.11),sat(p.y+.35));
 c+=body*(glass+vec3(.045,.065,.082)*strip)+bevel*vec3(.075,.14,.20);
 c+=body*vec3(.10,.17,.25)*exp(-abs(tri+.03)/max(.0025,aa))*.28;
 // Geometric entry point lies on the left prism face. Snell's law determines
 // subsequent intersections; Cauchy's equation approximates normal dispersion.
 vec2 d=normalize(vec2(1.,.185+.032*sin(uTime*.53)));vec2 a=vec2(-.55,-.12+.024*sin(uTime*.31));
 a+=d*((.32-dot(a,L))/dot(d,L));
 float pulse=.94+.06*sin(uTime*.85);
 c+=vec3(.78,.88,1.)*spBeam(p,a-d*4.,a,max(.011,aa))*1.75*pulse;
 c+=vec3(.14,.22,.36)*spBeam(p,a-d*4.,a,.041)*.24;
 int samples=uQuality>.5?7:5;
 for(int i=0;i<7;i++){
  if(i>=samples)break;
  float f=float(i)/float(samples-1),lambda=mix(.68,.43,f),n=1.425+.022/(lambda*lambda);
  vec3 spec=spSpectrum(f)*7./float(samples);vec2 v=refract(d,L,1./n);
  float tr=spHit(a,v,R,.32),tb=spHit(a,v,B,.38);vec2 N=tr<tb?R:B;
  vec2 e=a+v*min(tr,tb);vec2 outv=refract(v,-N,n);float F=spFresnel(n,dot(v,N));
  c+=spec*spBeam(p,a,e,max(.008,aa))*.21;
  bool tir=dot(outv,outv)<.01;
  if(!tir)c+=spec*spFan(p,e,outv,aa)*(1.-F)*1.12*pulse;
  // Trace one bounded reflected path to the next face. For TIR this is the
  // full reflected branch; otherwise it is a low-energy Fresnel reflection.
  vec2 vr=reflect(v,N);float tl=spHit(e,vr,L,.32),rr=spHit(e,vr,R,.32),bb=spHit(e,vr,B,.38);
  float hit=min(tl,min(rr,bb));vec2 endp=e+vr*hit;vec2 N2=tl<=min(rr,bb)?L:(rr<bb?R:B);
  float energy=tir?1.:F;
  c+=spec*spBeam(p,e,endp,max(.006,aa))*.48*energy*body;
  vec2 out2=refract(vr,-N2,n);
  if(dot(out2,out2)>.01)c+=spec*spFan(p,endp,out2,aa)*energy*(1.-spFresnel(n,dot(vr,N2)))*.27;
 }
 c+=vec3(.68,.86,1.)*exp(-abs(tri)/max(.0025,aa))*.52;
 c+=vec3(.24,.50,.80)*exp(-abs(tri)/.028)*.10;
 c+=vec3(.55,.77,1.)*exp(-dot(p-a,p-a)/.0014)*.22;
 color=vec4(tone(c),1.);
}
