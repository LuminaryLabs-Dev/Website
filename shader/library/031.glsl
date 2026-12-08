// A luminous cut-glass prism separates a moving beam into a restrained spectral fan.
float spBeam(vec2 p,vec2 a,vec2 b,float w){float d=seg(p,a,b)/max(w,.0001);return exp(-d*d);}
vec3 spSpectrum(float x){return max(vec3(0.),vec3(1.)-abs(vec3(x)-vec3(.08,.48,.88))*vec3(2.8,3.6,3.1));}
float spHit(vec2 p,vec2 d,vec2 n,float h){float k=dot(d,n);return k>0.0001?max(0.,(h-dot(p,n))/k):100.;}
float spFresnel(float n,float cosine){float ci=sat(cosine),ct2=1.-n*n*(1.-ci*ci);if(ct2<=0.)return 1.;float ct=sqrt(ct2),rs=(n*ci-ct)/max(.0001,n*ci+ct),rp=(ci-n*ct)/max(.0001,ci+n*ct);return sat(.5*(rs*rs+rp*rp));}
float spFan(vec2 p,vec2 o,vec2 d,float aa,float decay,float portrait){float t=dot(p-o,d),crossDist=abs(dot(p-o,vec2(-d.y,d.x)));float w=max(aa,.008+.012*max(t,0.));float z=crossDist/w;float framing=1.;if(portrait>.001)framing=1.-smoothstep(.85,1.25,max(t,0.));return exp(-z*z)*smoothstep(-aa,.022,t)*exp(-max(t,0.)*decay)*framing;}
void mainImage(out vec4 color,in vec2 px){
 float aspect=uResolution.x/max(1.,uResolution.y);
 float portrait=1.-smoothstep(.65,1.1,aspect);
 float fanDecay=mix(.48,.21,smoothstep(.65,1.3,aspect));
 float fit=mix(.82,1.,smoothstep(.55,1.4,aspect));
 float shift=mix(.22,.13,smoothstep(.75,1.35,aspect));
 vec2 p=uvp(px)/(1.02*fit);p=rot(.065*sin(uTime*.38))*(p+vec2(shift,.012*sin(uTime*.17)));
 vec2 L=vec2(-.8660254,.5),R=vec2(.8660254,.5),B=vec2(0,-1.);
 float aa=2./min(uResolution.x,uResolution.y)/(1.02*fit);
 float dL=dot(p,L)-.32,dR=dot(p,R)-.32,dB=dot(p,B)-.38;
 float tri=max(max(dL,dR),dB),body=1.-smoothstep(-aa,aa,tri);
 float innerEdge=max(0.,min(-dL,min(-dR,-dB)));
 vec3 c=mix(vec3(.0018,.0035,.008),vec3(.012,.024,.042),exp(-dot(p,p)*1.18));
 float opticalHalo=exp(-dot(p-vec2(.02,.035),p-vec2(.02,.035))*2.2);
 c+=vec3(.012,.028,.052)*opticalHalo;
 vec2 bp=p-vec2(.065,.045);
 float back=max(max(dot(bp,L)-.32,dot(bp,R)-.32),dot(bp,B)-.38);
 float backMask=1.-smoothstep(-aa,aa,back);
 c+=backMask*vec3(.009,.018,.032);
 c+=vec3(.16,.36,.62)*exp(-abs(back)/max(.003,aa))*.23*(1.-body*.6);
 float bevel=body*(1.-smoothstep(-.034,-.004,tri));
 float stripCoord=(p.x+.22+p.y*.55)/.09;
 float strip=exp(-stripCoord*stripCoord);
 float facet=sat(.5+.5*(p.y*.85-p.x*.22));
 vec3 glass=mix(vec3(.006,.019,.037),vec3(.045,.118,.168),facet);
 c+=body*(glass+vec3(.045,.065,.082)*strip)+bevel*vec3(.075,.14,.20);
 float rim=body*exp(-innerEdge/.015);
 c+=rim*vec3(.26,.48,.72);
 c+=body*vec3(.10,.17,.25)*exp(-abs(tri+.03)/max(.0025,aa))*.27;
 float causticA=exp(-abs(p.y-(.035+.12*sin(2.8*p.x+uTime*.38)))/.018);
 vec3 causticSpectrum=spSpectrum(sat(.5+.9*p.x));
 c+=body*causticA*causticSpectrum*.19;
 // Snell refraction and Cauchy dispersion determine each wavelength's path.
 vec2 d=normalize(vec2(1.,.185+.060*sin(uTime*.46)+.018*sin(uTime*.17)));
 vec2 a=vec2(-.55,-.12+.040*sin(uTime*.31));
 float entryDen=dot(d,L);a+=d*((.32-dot(a,L))/(abs(entryDen)>.001?entryDen:-.001));
 float pulse=.86+.14*sin(uTime*.82);
 c+=vec3(.78,.88,1.)*spBeam(p,a-d*4.,a,max(.011,aa))*1.78*pulse;
 c+=vec3(.14,.22,.36)*spBeam(p,a-d*4.,a,.041)*.24;
 int samples=uQuality>.5?5:4;
 for(int i=0;i<7;i++){
  if(i>=samples)break;
  float f=float(i)/float(samples-1),lambda=mix(.68,.43,f);
  float n=1.425+.022/(lambda*lambda);
  vec3 spec=spSpectrum(f)*7./float(samples);
  vec2 v=refract(d,L,1./n);
  float tr=spHit(a,v,R,.32),tb=spHit(a,v,B,.38),tExit=min(tr,tb);
  if(tExit<50.){
   vec2 N=tr<tb?R:B,e=a+v*tExit;
   vec2 outv=refract(v,-N,n);float F=spFresnel(n,dot(v,N));
   c+=spec*spBeam(p,a,e,max(.007,aa))*.32;
   c+=spec*spBeam(p,e-v*.012,e,max(.004,aa))*.17;
   if(dot(outv,outv)>.01)c+=spec*spFan(p,e,outv,aa,fanDecay,portrait)*(1.-F)*1.22*pulse;
   // A Fresnel-weighted reflected branch supplies the secondary spectral ghost.
   vec2 vr=reflect(v,N);
   float tl=spHit(e,vr,L,.32),rr=spHit(e,vr,R,.32),bb=spHit(e,vr,B,.38);
   float hit=min(tl,min(rr,bb));
   if(hit<50.){
    vec2 endp=e+vr*hit;
    vec2 N2=tl<=min(rr,bb)?L:(rr<bb?R:B);
    float energy=dot(outv,outv)<.01?1.:sqrt(F);
    c+=spec*spBeam(p,e,endp,max(.006,aa))*.75*energy;
    vec2 out2=refract(vr,-N2,n);
    if(dot(out2,out2)>.01)c+=spec*spFan(p,endp,out2,aa,fanDecay,portrait)*energy*(1.-spFresnel(n,dot(vr,N2)))*.45;
   }
  }
 }
 c+=vec3(.68,.86,1.)*exp(-abs(tri)/max(.0025,aa))*.60;
 c+=vec3(.24,.50,.80)*exp(-abs(tri)/.028)*.12;
 c+=vec3(.55,.77,1.)*exp(-dot(p-a,p-a)/.0014)*.25;
 color=vec4(tone(c),1.);
}