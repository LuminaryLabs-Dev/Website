// Pendulum Canon — Harmonic Observatory, pass 3.
// Fifteen incommensurate pendulums form a travelling harmonic canon inside a precision instrument.
float sdRoundBox2(vec2 p,vec2 b,float r){vec2 q=abs(p)-b;return length(max(q,0.))+min(max(q.x,q.y),0.)-r;}
float stroke(float d,float w,float aa){return 1.-smoothstep(w,w+aa,d);}
float segmentD2(vec2 p,vec2 a,vec2 b){vec2 v=b-a;float h=clamp(dot(p-a,v)/max(dot(v,v),.000001),0.,1.);vec2 q=p-a-h*v;return dot(q,q);}
float segmentStroke(vec2 p,vec2 a,vec2 b,float w,float aa){float d2=segmentD2(p,a,b);return 1.-smoothstep(w*w,(w+aa)*(w+aa),d2);}
float canonFrequency(float k){return .30+.013*k+.0002*k*k;}
float canonPhase(float k,float t){return 6.28318530718*canonFrequency(k)*t+.36*sin(k*1.61803398875)*sin(t*.55);}
float canonAngle(float k,float t,float fit){float ph=canonPhase(k,t);return fit*(.33*sin(ph)+.030*sin(2.*ph+.34)+.008*sin(3.*ph-.18));}
float canonLength(float k){return .84+.016*k;}
vec3 canonHue(float k){return mix(vec3(.075,.56,.76),vec3(.88,.37,.15),smoothstep(0.,14.,k));}
vec3 bobSurface(vec2 p,vec2 center,float radius,vec3 base,float aa){
 vec2 q=(p-center)/radius;float r2=dot(q,q),r=sqrt(max(r2,0.)),z=sqrt(max(0.,1.-r2));
 vec3 n=normalize(vec3(q.x,-q.y,z)),v=vec3(0.,0.,1.);
 vec3 l=normalize(vec3(-.48,.70,.72)),warm=normalize(vec3(.72,-.20,.66));
 float diffuse=.20+.68*max(dot(n,l),0.)+.12*max(dot(n,warm),0.);
 float s=max(dot(reflect(-l,n),v),0.),s2=s*s,s4=s2*s2,s8=s4*s4,s16=s8*s8,s32=s16*s16;float spec=s32*s8*s4;float w=max(dot(reflect(-warm,n),v),0.),w2=w*w,w4=w2*w2,w8=w4*w4,w16=w8*w8;float warmSpec=w16*w8*w2;
 float fres=1.-z;fres*=fres*fres;float gx=(r-.67)*44.,rx=(r-.91)*62.;float groove=exp(-gx*gx),rim=exp(-rx*rx);
 float glint=exp(-dot(q-vec2(-.25,.29),q-vec2(-.25,.29))*260.);
 float core=exp(-r2*18.);
 vec3 body=base*diffuse+vec3(.80,.93,1.)*spec*.78+vec3(1.,.67,.39)*warmSpec*.22;
 body+=base*fres*.22+vec3(.16,.57,.72)*groove*.14+vec3(.92,.73,.48)*rim*.25;
 body+=vec3(1.,.95,.82)*glint*.42+base*core*.12;
 return body*(1.-smoothstep(1.-aa/radius,1.+aa/radius,r));
}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float t=uTime,aa=2./min(uResolution.x,uResolution.y),aspect=uResolution.x/uResolution.y;
 float fit=min(1.,aspect/1.62),spacing=.140*fit,ballR=.044*mix(.82,1.,fit);
 vec3 c=vec3(.0025,.006,.014)+vec3(.012,.025,.044)*exp(-dot(p*vec2(.78,1.04),p*vec2(.78,1.04))*.72);
 c+=vec3(.010,.016,.023)*exp(-dot(p-vec2(0.,-.06),p-vec2(0.,-.06))*2.4);
 // Three reference arcs reveal the allowed swing envelope without crowding the composition.
 int arcCount=int(mix(1.,3.,uQuality));
 for(int j=0;j<3;j++){
  if(j>=arcCount)break;float k=float(j)*5.+2.;vec2 pivot=vec2((k-7.)*spacing,.62);float len=canonLength(k),limit=.42*fit;
  vec2 v=p-pivot;float radial=abs(length(v)-len),ang=atan(v.x,-v.y);
  vec2 e0=pivot+vec2(sin(-limit),-cos(-limit))*len,e1=pivot+vec2(sin(limit),-cos(limit))*len;
  float d=mix(min(length(p-e0),length(p-e1)),radial,step(abs(ang),limit));
  c+=canonHue(k)*exp(-d*76.)*.052;
 }
 // Continuous phase trace: a low-energy readout of the oscillator frequency field.
 float nx=clamp(p.x/(7.*spacing)*.5+.5,0.,1.);
 float tracePhase=6.2831853*mix(.30,.52,nx)*t+.36*sin(nx*14.*1.61803398875)*sin(t*.55);
 float traceY=-.735+.038*sin(tracePhase)+.008*sin(2.*tracePhase+.34);
 c+=vec3(.028,.24,.31)*exp(-abs(p.y-traceY)*180.)*.46;
 c+=vec3(.015,.044,.056)*stroke(abs(p.y+.735),.00065,aa)*.20;
 // Fifteen independent voices, slightly anharmonic and progressively phase-shifted.
 for(int i=0;i<15;i++){
  float k=float(i),x=(k-7.)*spacing,len=canonLength(k),theta=canonAngle(k,t,fit);
  vec2 pivot=vec2(x,.62),tip=pivot+vec2(sin(theta),-cos(theta))*len;
  vec3 hue=canonHue(k),metal=mix(vec3(.24,.38,.44),vec3(.63,.43,.26),k/14.);
  float wireD2=segmentD2(p,pivot,tip);
  c+=hue*(1.-smoothstep(.00005,.0012,wireD2))*.022;
  c=mix(c,vec3(.003,.009,.017),1.-smoothstep(.0055*.0055,(.0055+aa)*(.0055+aa),wireD2));
  c=mix(c,metal,1.-smoothstep(.0018*.0018,(.0018+aa)*(.0018+aa),wireD2));
  c+=vec3(.24,.34,.37)*(1.-smoothstep(.000001,.000035,wireD2))*.018;
  // Machined bearing and polished pivot pin.
  vec2 pv=p-pivot;float pd2=dot(pv,pv);
  c=mix(c,vec3(.010,.022,.033),1.-smoothstep(.014*.014,(.014+aa)*(.014+aa),pd2));
  float bearingRing=abs(pd2-.010*.010);c=mix(c,vec3(.57,.47,.33),1.-smoothstep(.0015*.0015,(.0015+aa)*(.0015+aa),bearingRing));
  c=mix(c,vec3(.86,.74,.53),1.-smoothstep(.0028*.0028,(.0028+aa)*(.0028+aa),pd2));
  // A soft cast shadow separates the enamel bob from the dark field.
  vec2 bp=p-tip;float bd2=dot(bp,bp);
  c+=hue*(1.-smoothstep(.0003,.012,bd2))*.030;
  if(bd2<(ballR+aa*2.)*(ballR+aa*2.)){
   float bd=sqrt(bd2);
   c=mix(c,vec3(.004,.012,.021),stroke(bd,ballR+.003,aa));
   c=mix(c,vec3(.64,.52,.35),stroke(abs(bd-ballR*.91),.0011,aa));
   c=mix(c,bobSurface(p,tip,ballR,hue,aa),1.-smoothstep(ballR-aa,ballR+aa,bd));
  }
 }
 // The overhead rail: a dark steel extrusion with an illuminated bronze index edge.
 vec2 rp=p-vec2(0.,.68);float rail=sdRoundBox2(rp,vec2(1.04*fit,.022),.012);
 c=mix(c,vec3(.006,.015,.026),stroke(rail,0.,aa));
 c=mix(c,vec3(.24,.34,.39),stroke(abs(rail-.003),.001,aa));
 c=mix(c,vec3(.72,.59,.40),stroke(abs(rail+.006),.001,aa)*.72);
 c+=vec3(.14,.26,.30)*stroke(abs(p.y-.701),.001,aa)*.30;
 // Calibrated suspension marks share the exact oscillator spacing.
 float tickX=abs(fract(p.x/spacing+.5)-.5)*spacing;
 float tick=stroke(tickX,.00065,aa)*stroke(abs(p.y-.706),.008,aa)*step(abs(p.x),1.04*fit);
 c=mix(c,vec3(.83,.70,.48),tick*.72);
 for(int s=0;s<2;s++){
  float ex=(float(s)*2.-1.)*1.04*fit;float ed=length(p-vec2(ex,.68));
  c=mix(c,vec3(.78,.57,.31),stroke(ed,.016,aa));
 }
 // Controlled vignette keeps the instrument readable in wide and portrait viewports.
 float vignette=1.-.22*smoothstep(.35,1.65,length(p*vec2(.72,1.)));
 color=vec4(clamp(c*vignette,0.,1.),1.);
}