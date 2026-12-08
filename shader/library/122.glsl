// Embroidered Compass — P03: final textile relief, braided bezel, stable moving light.
float ecRing(float r,float radius,float width,float aa){return 1.-smoothstep(width-aa,width+aa,abs(r-radius));}
float ecCrossStitch(vec2 p){vec2 q=fract(p*28.)-.5;float d=min(abs(q.x-q.y),abs(q.x+q.y))*.70710678;float aa=max(fwidth(d),.003);float clip=1.-smoothstep(.34,.47,max(abs(q.x),abs(q.y)));return (1.-smoothstep(.035,.035+aa,d))*clip;}
float ecRoseRadius(float a){return .410+.098*cos(8.*a)+.012*cos(16.*a);}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float r=length(p),a=atan(p.y,p.x+1e-7);float aa=max(fwidth(r),.001);
 float roseR=ecRoseRadius(a);float rose=smoothstep(.115,.15,r)*(1.-smoothstep(roseR-.012,roseR+.010,r));
 // Deep woven ground: broad cloth folds, warp/weft relief and restrained grain.
 float coarse=noise2(p*7.4+vec2(uTime*.003,-uTime*.002));
 float freq=min(228.,min(uResolution.x,uResolution.y)*.355);
 float warp=.5+.5*cos(p.x*freq+.12*sin(p.y*6.8));
 float weft=.5+.5*cos(p.y*freq+.10*sin(p.x*6.1));
 float fold=.5+.5*sin(4.0*p.y+1.18*sin(2.45*p.x)-uTime*.027);
 float clothHeight=.0022*(sin(p.x*freq)*sin(p.y*freq))+.007*(fold-.5)+.0025*(coarse-.5);
 vec2 clothGrad=vec2(dFdx(clothHeight),dFdy(clothHeight));
 vec3 clothN=normalize(vec3(-clothGrad*185.,1.));
 vec3 lightDir=normalize(vec3(-.48,.68,1.));
 float clothDiffuse=.83+.24*max(dot(clothN,lightDir),0.);
 float weave=.50+.20*(warp+weft)+.14*(coarse-.5)+.08*(fold-.5);
 vec3 cloth=mix(vec3(.012,.028,.044),vec3(.043,.097,.111),sat(.23+.50*coarse+.17*fold));
 cloth*=weave*clothDiffuse;
 cloth*=1.-.23*smoothstep(.54,1.42,r);
 vec3 gold=vec3(.88,.47,.18),amber=vec3(1.,.70,.34),ivory=vec3(1.,.88,.70);
 vec3 deepTeal=vec3(.075,.30,.30),rust=vec3(.53,.13,.045);
 float sector=cos(4.*a);vec3 silk=mix(deepTeal,amber,smoothstep(-.35,.60,sector));
 silk=mix(silk,ivory,.095+.055*cos(8.*a));
 // Cross-stitch cells use fine filament grain and a raised satin edge.
 vec2 stitchP=rot(.10*sin(8.*a))*p;
 float stitch=ecCrossStitch(stitchP)*rose;
 float threadFilament=.975+.025*cos((stitchP.x+stitchP.y*.30)*206.);
 if(uQuality>.5)threadFilament+=.010*cos(stitchP.x*318.-stitchP.y*82.);
 float edge=ecRing(r,roseR,.006,aa)*smoothstep(.11,.16,r);
 float edgePhase=fract((a+PI)*88./(2.*PI));float edgeDash=1.-smoothstep(.27,.40,abs(edgePhase-.5));
 float edgeBaste=edgeDash*ecRing(r,roseR-.014,.007,aa);
 float innerHem=ecRing(r,.142,.004,aa),innerHem2=ecRing(r,.166,.003,aa);
 // Eight directional satin lanes preserve the rose's compass-like reading.
 float ray=1.-smoothstep(.0025,.009,r*abs(sin(4.*a)));
 float rayRange=smoothstep(.15,.19,r)*(1.-smoothstep(roseR-.030,roseR+.004,r));
 float rayDash=1.-smoothstep(.26,.43,abs(fract(r*66.+.5)-.5));
 float satin=ray*rayRange*rayDash;
 float height=stitch*.90+edge*.86+edgeBaste*.72+innerHem*.55+innerHem2*.35+satin*.26;
 vec2 grad=vec2(dFdx(height),dFdy(height));vec3 n=normalize(vec3(-grad*34.,1.));
 float diffuse=.52+.62*max(dot(n,lightDir),0.);
 float spec=pow(max(dot(n,normalize(lightDir+vec3(0.,0.,1.))),0.),24.);
 vec3 thread=silk*diffuse*threadFilament+ivory*spec*.32;
 vec3 c=cloth;
 c*=1.-.30*ecRing(r,roseR+.016,.015,aa);
 c=mix(c,thread,stitch);
 c=mix(c,thread*.97,satin*.70);
 c=mix(c,ivory*.96,edge*.94);
 c=mix(c,amber,edgeBaste*.92);
 c=mix(c,gold,innerHem+innerHem2*.62);
 // Four quiet bezel seams and a two-ply braided perimeter cord.
 float ring1=ecRing(r,.615,.003,aa),ring2=ecRing(r,.675,.003,aa),ring3=ecRing(r,.805,.004,aa),ring4=ecRing(r,.875,.004,aa);
 float phase=fract((a+PI)*112./(2.*PI));float dash=1.-smoothstep(.25,.39,abs(phase-.5));
 float outerStitch=dash*ecRing(r,.835,.010,aa);
 float ropePhase=a*168.+1.55*sin(a*84.)+uTime*.028;
 float ropeMask=ecRing(r,.855,.011,aa);
 float ropeA=ropeMask*(.5+.5*cos(ropePhase));float ropeB=ropeMask*(.5+.5*cos(ropePhase+PI));
 float idx=floor((a+PI)*64./(2.*PI));float local=fract((a+PI)*64./(2.*PI))-.5;
 float major=1.-step(.5,mod(idx,8.));float tickLen=mix(.012,.036,major);
 float ticks=(1.-smoothstep(.002,.005,abs(r-(.715+tickLen*.5))))*(1.-smoothstep(.15,.28,abs(local)));
 float diamond=1.-smoothstep(.004,.016,abs(r-.745)+.018*abs(sin(4.*a)));
 float cardinalStud=1.-smoothstep(.006,.018,abs(r-.565)+.014*abs(sin(4.*a)));
 c=mix(c,gold,ring1+ring2*.78+ring3+ring4*.84);
 c=mix(c,amber,outerStitch*.86+ropeA*.78);
 c=mix(c,ivory,ropeB*.72+ticks*.76+diamond*.92+cardinalStud*.86);
 // A moving glint travels around the braided bezel.
 float sweep=pow(max(0.,cos(a-uTime*.20)),34.);
 float glint=(1.-smoothstep(.006,.024,abs(r-.835)))*sweep;
 c+=amber*glint*.68;
 // A stable north/south needle drifts by only a few degrees over the full cycle.
 float theta=.026*sin(uTime*.14)+.006*sin(uTime*.29);vec2 q=rot(theta)*p;float ny=q.y;
 float northW=.008+.052*clamp((.43-ny)/.35,0.,1.);
 float north=(1.-smoothstep(.001,.006,abs(q.x)-northW))*smoothstep(.045,.075,ny)*(1.-smoothstep(.40,.445,ny));
 float southW=.006+.040*clamp((.34+ny)/.28,0.,1.);
 float south=(1.-smoothstep(.001,.006,abs(q.x)-southW))*smoothstep(.035,.065,-ny)*(1.-smoothstep(.29,.335,-ny));
 float weltN=(1.-smoothstep(.002,.009,abs(q.x)-(northW+.007)))*smoothstep(.035,.07,ny)*(1.-smoothstep(.405,.45,ny));
 float weltS=(1.-smoothstep(.002,.009,abs(q.x)-(southW+.006)))*smoothstep(.03,.06,-ny)*(1.-smoothstep(.295,.34,-ny));
 c=mix(c,gold,weltN*.82+weltS*.72);c=mix(c,rust*(.94+.10*sweep),north);c=mix(c,ivory*.90,south);
 float hub=1.-smoothstep(.075,.098,r);c=mix(c,vec3(.018,.067,.079),hub);
 c=mix(c,gold,ecRing(r,.092,.006,aa));c=mix(c,ivory,ecRing(r,.078,.003,aa));
 float miniR=.031+.009*cos(4.*a)+.006*cos(8.*a);float mini=1.-smoothstep(.003,.008,abs(r-miniR));
 c=mix(c,ivory,mini);c=mix(c,amber,1.-smoothstep(.011,.019,r));
 c*=.945+.055*exp(-dot(p,p)*.72);
 color=vec4(clamp(c,0.,1.),1.);
}
