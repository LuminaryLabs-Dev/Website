float taperedWing(vec2 p,vec2 a,vec2 b,float ra,float rb){vec2 v=b-a;float h=sat(dot(p-a,v)/max(dot(v,v),.00001));return length(p-a-v*h)-mix(ra,rb,h);}
float bird(vec2 q,float phase){
 float flap=sin(phase);
 float d=length((q-vec2(.004,0.))*vec2(2.2,.78))-.011;
 d=min(d,length(q-vec2(.043,.006))-.0075);
 d=min(d,taperedWing(q,vec2(.051,.006),vec2(.068,.006),.003,.0007));
 d=min(d,taperedWing(q,vec2(-.012,0.),vec2(-.050,-.014),.004,.001));
 d=min(d,taperedWing(q,vec2(-.012,0.),vec2(-.044,.011),.004,.001));
 for(int j=0;j<2;j++){
  float side=float(j)*2.-1.;
  vec2 root=vec2(side*.002,0.);
  vec2 elbow=vec2(side*.058,.024+flap*.014);
  vec2 shoulder=vec2(side*.143,.056+flap*.040);
  vec2 tip=vec2(side*.194,.028+flap*.030);
  float wing=min(taperedWing(q,root,elbow,.018,.013),taperedWing(q,elbow,shoulder,.013,.004));
  wing=min(wing,taperedWing(q,shoulder,tip,.004,.001));
  d=min(d,wing);
 }
 return d;
}
float ridge(float x,float phase){return -.748+.035*sin(x*1.42+phase)+.018*sin(x*3.9-phase*.7)+.008*sin(x*8.7+phase*1.3);}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float t=uTime,aa=1.65/min(uResolution.x,uResolution.y),aspect=uResolution.x/uResolution.y;
 vec3 low=vec3(.385,.155,.245),mid=vec3(.245,.135,.305),high=vec3(.024,.038,.102);
 float skyHeight=smoothstep(-.96,.12,p.y);
 vec3 c=mix(low,mid,skyHeight);c=mix(c,high,smoothstep(-.02,.93,p.y));
 float horizonGlow=exp(-pow((p.y+.48)/.34,2.))*exp(-pow(p.x*.32,2.));
 c+=horizonGlow*vec3(.245,.092,.048);
 // Domain-warped multi-scale cloud field: broad billows drift east while their edges shear in the wind.
 vec2 cloudP=vec2(p.x*1.15+t*.010,p.y*2.55+.18*sin(p.x*1.3+t*.012));
 float warpA=noise2(cloudP*.62+vec2(2.1,-t*.003));
 float warpB=noise2(cloudP*1.20+vec2(-4.3,t*.002));
 vec2 warped=cloudP+vec2((warpA-.5)*.42,(warpB-.5)*.20);
 float cloudBase=.62*noise2(warped)+.30*noise2(warped*2.03+7.);
 if(uQuality>.5)cloudBase+=.08*noise2(warped*4.11+19.);else cloudBase+=.04;
 float billow=.5+.5*sin(p.y*10.5+p.x*1.6+t*.012+cloudBase*4.5);
 float lowBand=smoothstep(-.88,-.22,p.y)*(1.-smoothstep(.12,.56,p.y));
 float cloudUnder=smoothstep(.34,.51,cloudBase+.06*(billow-.5))*(1.-smoothstep(.49,.71,cloudBase))*lowBand;
 float lowCloud=smoothstep(.435,.685,cloudBase+.075*(billow-.5))*lowBand;
 c=mix(c,vec3(.19,.095,.235),cloudUnder*.22);
 c=mix(c,vec3(.48,.265,.385),lowCloud*.43);
 float cloudEdge=smoothstep(.56,.76,noise2(warped*1.85+vec2(1.3,t*.005))+.12*(billow-.5))*lowBand;
 c=mix(c,vec3(.82,.465,.405),cloudEdge*.24);
 // Thin high cirrus and two separate haze planes establish distance without obscuring the flock.
 float highField=noise2(vec2(p.x*2.25+t*.008,p.y*1.35+sin(p.x*1.1)*.12));
 float cirrus=smoothstep(.58,.78,highField+.10*sin(p.y*18.+p.x*2.2+t*.018))*smoothstep(.05,.78,p.y);
 c=mix(c,vec3(.22,.225,.385),cirrus*.16);
 float hazeBreak=.84+.16*sin(p.x*3.0+t*.012+p.y*2.1);
 float hazeA=exp(-pow((p.y+.405+.035*sin(p.x*1.25+t*.014))/.12,2.))*hazeBreak;
 float hazeB=exp(-pow((p.y+.59+.020*sin(p.x*1.8-t*.010))/.075,2.));
 c=mix(c,vec3(.72,.39,.43),hazeA*.30);c=mix(c,vec3(.49,.29,.38),hazeB*.19);
 float farRidge=ridge(p.x*.90,.25),midRidge=ridge(p.x*1.03,1.15)-.085,nearRidge=ridge(p.x*1.15,2.20)-.155;
 c=mix(c,vec3(.155,.125,.215),1.-smoothstep(-aa,aa,p.y-farRidge));
 c=mix(c,vec3(.095,.085,.170),1.-smoothstep(-aa,aa,p.y-midRidge));
 c=mix(c,vec3(.052,.060,.125),1.-smoothstep(-aa,aa,p.y-nearRidge));
 float wideFrame=smoothstep(.62,1.15,aspect);
 vec2 moonPos=mix(vec2(.14,.42),vec2(.35,.48),wideFrame),m=p-moonPos;float outer=length(m)-.212,inner=length(m-vec2(.094,.035))-.198;float crescent=max(outer,-inner);
 float moonRadius=length(m);float halo=exp(-moonRadius*4.8)*.17+.32*(1.-smoothstep(.018,.075,abs(moonRadius-.273)));c+=vec3(.34,.20,.145)*halo*.30;
 vec3 moonColor=mix(vec3(.865,.775,.70),vec3(1.,.95,.835),smoothstep(-.16,.20,m.x+.06*m.y));
 float moonMask=1.-smoothstep(-aa,aa,crescent);c=mix(c,moonColor,moonMask);
 float crater=(1.-smoothstep(.018,.032,length(m-vec2(-.095,.045))))+.72*(1.-smoothstep(.014,.026,length(m-vec2(-.13,-.055))));c-=moonMask*crater*.032;
 vec2 starCell=floor(p*vec2(39.,29.)),starLocal=fract(p*vec2(39.,29.))-.5;float starHash=h2(starCell);
 float detail=clamp(uQuality,0.,1.);
 float stars=step(mix(.992,.986,detail),starHash)*exp(-dot(starLocal,starLocal)*118.);
 float brightStars=step(mix(.999,.997,detail),starHash)*exp(-dot(starLocal,starLocal)*72.);
 float twinkle=.84+.16*sin(t*.92+starHash*6.28318);
 c+=vec3(.68,.76,1.)*stars*twinkle*smoothstep(-.10,.55,p.y);
 c+=vec3(1.,.79,.63)*brightStars*twinkle*.8*smoothstep(-.10,.55,p.y);
 float span=aspect+.48,widePhase=smoothstep(.62,1.15,aspect);
 float travel=t*.12+span*mix(.05,.52,widePhase),formation=clamp(aspect/1.15,.48,1.),birdScale=clamp(aspect,.62,1.);
 // Nine-bird V formation: the aspect-aware phase keeps the group legible in portrait and widescreen.
 for(int i=0;i<9;i++){
  float fi=float(i),rank=ceil(fi*.5),side=mod(fi,2.)*2.-1.,row=fi==0.?0.:rank;
  vec2 offset=vec2(-row*.145,side*row*.074)*formation;
  float size=birdScale*(.84-row*.045);
  float x=mod(travel+offset.x,2.*span)-span;
  vec2 center=vec2(x,.115+.019*sin(t*.20+rank*.68)+offset.y);
  vec2 q=(p-center)/size;float silhouette=0.;
  if(abs(q.x)<.235&&abs(q.y)<.16){float d=bird(q,t*3.45-rank*.58+side*.27);silhouette=1.-smoothstep(-aa,aa,d);}
  float edgeFade=smoothstep(-aspect-.15,-aspect+.18,x)*(1.-smoothstep(aspect-.18,aspect+.15,x));
  c=mix(c,vec3(.010,.018,.043),silhouette*edgeFade);
 }
 // Three smaller silhouettes sit farther back in the dusk haze.
 for(int i=0;i<3;i++){
  float fi=float(i),side=fi==0.?0.:(fi==1.?-1.:1.);
  float x=mod(t*.082+span*.24-side*.13,2.*span)-span;
  vec2 center=vec2(x,.61+side*.055+.012*sin(t*.15+fi));
  float size=birdScale*.245;vec2 q=(p-center)/size;float silhouette=0.;
  if(abs(q.x)<.235&&abs(q.y)<.16){float d=bird(q,t*3.1+fi*1.7);silhouette=1.-smoothstep(-aa,aa,d);}
  float edgeFade=smoothstep(-aspect-.14,-aspect+.17,x)*(1.-smoothstep(aspect-.17,aspect+.14,x));
  c=mix(c,vec3(.16,.15,.25),silhouette*edgeFade*.66);
 }
 color=vec4(clamp(c,0.,1.),1.);
}