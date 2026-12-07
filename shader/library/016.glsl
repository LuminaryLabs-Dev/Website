// The Endless Dunes — continuous aeolian terrain, grazing sun and aerial perspective.
// The heightfield uses a phase-warped asymmetric wave; its analytic gradient
// supplies macro normals and a world-anchored ripple direction.
float dunePhase(vec2 p){return .66*p.x+.42*p.y+.82*sin(.16*p.y+.13*p.x)+.40*sin(.31*p.y-.14*p.x);}
vec2 phaseGradient(vec2 p){return vec2(.66,.42)+.82*cos(dot(p,vec2(.13,.16)))*vec2(.13,.16)+.40*cos(dot(p,vec2(-.14,.31)))*vec2(-.14,.31);}
float heightField(vec2 p){float a=dunePhase(p);return .93*sin(a)+.29*sin(2.*a+.65)+.27*sin(.31*p.y-.19*p.x)+.12*sin(.91*p.y+.45*p.x);}
vec2 duneGradient(vec2 p){float a=dunePhase(p);return (.93*cos(a)+.58*cos(2.*a+.65))*phaseGradient(p)+.27*cos(dot(p,vec2(-.19,.31)))*vec2(-.19,.31)+.12*cos(dot(p,vec2(.45,.91)))*vec2(.45,.91);}
vec3 duneSky(vec3 r,vec3 l){float h=sat(r.y*2.2);float a=sat(dot(r,l));vec3 skyColor=mix(vec3(.79,.49,.25),vec3(.065,.25,.58),sqrt(h));return skyColor+vec3(.88,.42,.12)*pow(a,18.)+vec3(10.,5.8,2.1)*smoothstep(.9991,.9996,a);}
float duneShade(vec3 p,vec3 l){float s=1.;float t=.13;for(int i=0;i<18;i++){if(i>=12&&uQuality<.5)break;vec3 k=p+l*t;float d=k.y-heightField(k.xz);s=min(s,sat(6.*d/t+.07));t+=.14+.19*t;if(t>12.||s<.008)break;}return smoothstep(0.,1.,s);}
void mainImage(out vec4 color,in vec2 px){
 vec2 q=uvp(px);float clock=uTime;vec3 ro=vec3(.45*sin(clock*.095),2.67+.14*sin(clock*.13),clock*.55);vec3 rd=normalize(vec3(q.x-.045*sin(clock*.07),q.y-.23,1.85));vec3 l=normalize(vec3(.50,.26,.82));vec3 c=duneSky(rd,l);float t=.05;
 // A conservative upper bound on |grad(height)| is 1.86. Restrict the step
 // by the resulting maximum directional slope; use a pixel-sized hit tolerance.
 float bound=abs(rd.y)+1.90*length(rd.xz);bool hit=false;
 for(int j=0;j<340;j++){if(j>=260&&uQuality<.5)break;vec3 p=ro+rd*t;float d=p.y-heightField(p.xz);if(d<.012+.0006*t){hit=true;break;}t+=max(.008,d/max(.1,bound));if(t>92.)break;}
 if(hit){vec3 p=ro+rd*t;float a=dunePhase(p.xz);vec2 g=duneGradient(p.xz);vec2 pg=phaseGradient(p.xz);vec3 n=normalize(vec3(-g.x,1.,-g.y));
  float rp=36.*a+1.7*sin(.9*p.z-.3*p.x)+.38*sin(2.6*p.z+.8*p.x);float footprint=t*36.*length(pg)/max(1.,min(uResolution.x,uResolution.y));footprint/=max(.22,abs(dot(n,rd)));float fade=exp(-footprint*footprint*.42)*(1.-smoothstep(6.,24.,t));
  float ripple=sin(rp)+.18*sin(2.*rp+.6);vec2 rg=.15*(cos(rp)+.36*cos(2.*rp+.6))*normalize(pg);vec3 ns=normalize(vec3(-g.x-rg.x*fade,1.,-g.y-rg.y*fade));
  float strata=.5+.5*sin(a+.5);vec3 base=mix(vec3(.48,.155,.042),vec3(.92,.38,.095),strata);base*=1.+.07*ripple*fade;
  // Preserve FBM as a band-limited, wind-aligned sand albedo variation.
  if(t<18.){float grain=fb(vec2(p.x*.8+p.z*.24,p.z*1.6-p.x*.48));base*=1.+.16*(grain-.45)*(1.-smoothstep(5.,18.,t));}
  float sh=duneShade(vec3(p.x,heightField(p.xz)+.038,p.z),l);float diffuse=sat(dot(ns,l));float back=sat(dot(ns,normalize(vec3(.65,.55,-.35))));vec3 lit=base*(vec3(.12,.19,.32)+vec3(.12,.12,.13)*back+vec3(3.7,2.35,1.12)*diffuse*sh);lit+=brdf(base,0.,.83,ns,-rd,l,vec3(1.8,1.05,.45))*sh;
  vec3 haze=duneSky(normalize(vec3(rd.x,0.,rd.z)),l);float trans=exp(-t*.030)*(1.-smoothstep(52.,92.,t));c=mix(haze,lit,trans);
 }
 color=vec4(tone(c),1.);
}
