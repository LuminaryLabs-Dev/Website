// The Endless Dunes — wind-carved terrain, mineral sand and golden-hour atmosphere.
// A warped asymmetric wave, slow ridge modulation and crosswind swells form the dune field.
float dunePhase(vec2 p){
 return .62*p.x+.38*p.y+.82*sin(.14*p.y+.11*p.x)+.28*sin(.27*p.y-.12*p.x);
}
vec2 phaseGradient(vec2 p){
 return vec2(.62,.38)+.82*cos(.14*p.y+.11*p.x)*vec2(.11,.14)
  +.28*cos(.27*p.y-.12*p.x)*vec2(-.12,.27);
}
float duneEnvelope(vec2 p){return .90+.16*sin(.085*p.x+.055*p.y);}
vec2 envelopeGradient(vec2 p){return .16*cos(.085*p.x+.055*p.y)*vec2(.085,.055);}
float heightField(vec2 p){
 float a=dunePhase(p),wave=.82*sin(a)+.26*sin(2.*a+.72);
 return duneEnvelope(p)*wave+.12*sin(.16*p.x-.11*p.y);
}
vec2 duneGradient(vec2 p){
 float a=dunePhase(p),env=duneEnvelope(p);
 float wave=.82*sin(a)+.26*sin(2.*a+.72);
 float waveD=.82*cos(a)+.52*cos(2.*a+.72);
 vec2 crossD=.12*cos(.16*p.x-.11*p.y)*vec2(.16,-.11);
 return env*waveD*phaseGradient(p)+wave*envelopeGradient(p)+crossD;
}
vec3 duneSky(vec3 r,vec3 l,float clock){
 float h=sat(r.y*2.2),a=sat(dot(r,l));
 vec3 skyColor=mix(vec3(.78,.46,.24),vec3(.035,.13,.32),sqrt(h));
 float horizon=exp(-abs(r.y)*15.);
 float halo=exp(-max(0.,1.-a)*24.);
 float cloudA=sin(r.x*4.2+r.z*7.1+clock*.015+sin(r.z*2.0))
  *sin(r.x*11.2-r.z*3.8+clock*.011);
 float cloud=smoothstep(.32,.88,cloudA)*smoothstep(.08,.55,r.y);
 float dustPhase=r.x*24.+r.z*9.+clock*.16+2.1*sin(r.x*5.);
 float dustBand=exp(-abs(r.y-.012)*23.)*(.5+.5*sin(dustPhase));
 vec3 sunGlow=vec3(1.0,.43,.13)*pow(a,11.)*.20;
 vec3 sunDisk=vec3(10.8,6.3,2.5)*smoothstep(.99918,.99964,a);
 return skyColor+vec3(.20,.085,.032)*horizon+sunGlow+sunDisk
  +vec3(.22,.095,.034)*halo+vec3(.11,.052,.021)*dustBand*.16
  +vec3(.13,.11,.09)*cloud*.11;
}
float duneShade(vec3 p,vec3 l){
 float s=1.,t=.12;
 for(int i=0;i<10;i++){
  if(i>=7&&uQuality<.5)break;
  vec3 k=p+l*t;float d=k.y-heightField(k.xz);
  s=min(s,sat(4.9*d/t+.035));t+=.12+.16*t;
  if(t>11.||s<.008)break;
 }
 return smoothstep(0.,1.,s);
}
float duneAmbientOcclusion(vec2 p){
 float e=.14,h=heightField(p);
 float lap=heightField(p+vec2(e,0.))+heightField(p-vec2(e,0.))
  +heightField(p+vec2(0.,e))+heightField(p-vec2(0.,e))-4.*h;
 return 1.-.28*smoothstep(.012,.12,max(0.,lap));
}
void mainImage(out vec4 color,in vec2 px){
 vec2 q=uvp(px);float clock=uTime,aspect=uResolution.x/max(1.,uResolution.y);
 vec3 ro=vec3(.38*sin(clock*.08)+.10*sin(clock*.031),
  2.60+.12*sin(clock*.11)+.03*sin(clock*.041),clock*.52);
 vec3 rd=normalize(vec3(q.x-.035*sin(clock*.055),q.y-.205+.009*sin(clock*.08),1.85));
 float aspectBlend=smoothstep(.8,1.5,aspect);
 vec3 l=normalize(vec3(mix(.10,.48,aspectBlend)+.010*sin(clock*.022),.28,.82));
 vec3 c=duneSky(rd,l,clock);float t=.05;
 // A conservative analytic bound for |grad(heightField)| is 1.41; 1.46 includes margin.
 float bound=abs(rd.y)+1.46*length(rd.xz);bool hit=false;
 for(int j=0;j<190;j++){
  if(j>=140&&uQuality<.5)break;
  vec3 p=ro+rd*t;float d=p.y-heightField(p.xz);
  if(d<.010+.00055*t){hit=true;break;}
  t+=max(.009,.98*d/max(.1,bound));if(t>92.)break;
 }
 if(hit){
  vec3 p=ro+rd*t;float a=dunePhase(p.xz);vec2 g=duneGradient(p.xz),pg=phaseGradient(p.xz);
  vec3 n=normalize(vec3(-g.x,1.,-g.y));
  float wind=.5+.5*sin(clock*.12+.45*sin(clock*.031));
  float rp=46.*a+1.35*sin(.82*p.z-.28*p.x)+.32*sin(2.25*p.z+.72*p.x)-clock*.72;
  float footprint=t*46.*length(pg)/max(1.,min(uResolution.x,uResolution.y));
  footprint/=max(.22,abs(dot(n,rd)));
  float fade=exp(-footprint*footprint*.42)*(1.-smoothstep(6.,25.,t));
  float ripple=sin(rp)+.22*sin(2.*rp+.6)+.07*sin(3.*rp-1.1);
  vec2 rg=.135*(cos(rp)+.44*cos(2.*rp+.6)+.21*cos(3.*rp-1.1))*normalize(pg);
  vec3 ns=normalize(vec3(-g.x-rg.x*fade,1.,-g.y-rg.y*fade));
  float strata=.5+.5*sin(a+.5);
  float mineral=.5+.5*sin(2.1*a+.35*sin(.19*p.z-.11*p.x));
  vec3 base=mix(vec3(.30,.078,.027),vec3(1.03,.49,.17),pow(strata,.84));
  base*=mix(.88,1.13,mineral);
  if(t<19.){
   vec2 grainUV=vec2(p.x*1.75+p.z*.29,p.z*3.15-p.x*.66)+vec2(clock*.032,-clock*.011);
   float grain=fb(grainUV);
   float grainFade=exp(-footprint*footprint*.72)*(1.-smoothstep(6.,19.,t));
   base*=1.+.25*(grain-.48)*grainFade;
  }
  float sh=duneShade(vec3(p.x,heightField(p.xz)+.030,p.z),l);
  float ao=duneAmbientOcclusion(p.xz);
  float diffuse=sat(dot(ns,l));
  float back=sat(dot(ns,normalize(vec3(.62,.58,-.34))));
  float grazing=pow(1.-sat(dot(ns,-rd)),3.5);
  vec3 ambient=vec3(.080,.115,.19)+vec3(.12,.09,.06)*back;
  vec3 direct=vec3(4.75,2.9,1.28)*diffuse*sh;
  vec3 lit=base*(ambient+direct)*ao;
  lit+=brdf(base,0.,.78,ns,-rd,l,vec3(2.05,1.24,.56))*sh;
  lit+=vec3(.58,.21,.06)*grazing*.075;
  lit*=mix(1.,mix(.84,1.12,wind),fade*.20);
  vec3 haze=duneSky(normalize(vec3(rd.x,0.,rd.z)),l,clock);
  float trans=exp(-t*.025)*(1.-smoothstep(56.,96.,t));
  c=mix(haze,lit,trans);
 }
 float vignette=1.-.10*smoothstep(.50,1.75,length(q));
 color=vec4(tone(c*vignette),1.);
}
