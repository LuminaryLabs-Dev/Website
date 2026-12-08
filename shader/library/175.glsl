// Paper Boat Passage — a folded paper vessel carried through a looping tide.
float boatCross(vec2 a,vec2 b){return a.x*b.y-a.y*b.x;}
float boatTri(vec2 p,vec2 a,vec2 b,vec2 c){float s=sign(boatCross(b-a,c-a));float d0=s*boatCross(b-a,p-a)/max(length(b-a),.0001);float d1=s*boatCross(c-b,p-b)/max(length(c-b),.0001);float d2=s*boatCross(a-c,p-c)/max(length(a-c),.0001);float d=min(d0,min(d1,d2));float aa=max(fwidth(d),.001);return smoothstep(-aa,aa,d);}
float boatLine(vec2 p,vec2 a,vec2 b,float width){float d=seg(p,a,b);float aa=max(fwidth(d),.0008);return 1.-smoothstep(width-aa,width+aa,d);}
float boatDisk(vec2 p,vec2 c,float r){float d=length(p-c)-r;float aa=max(fwidth(d),.0008);return 1.-smoothstep(-aa,aa,d);}
void mainImage(out vec4 color,in vec2 px){
 vec2 p=uvp(px);float phase=6.2831853*fract(uTime/max(uDuration,1.));float sunUp=cos(phase);float day=.5+.5*cos(phase);float dusk=exp(-pow(sunUp/.31,2.));float h=-.105;
 vec2 sunPos=vec2(.88*cos(phase),.02+.30*sin(phase));
 vec3 celestialTint=mix(vec3(.55,.74,1.05),vec3(1.25,.67,.30),day);
 float skyH=smoothstep(h-.06,1.08,p.y);
 vec3 nightSky=mix(vec3(.008,.018,.060),vec3(.028,.090,.215),skyH);
 vec3 daySky=mix(vec3(1.12,.34,.13),vec3(.075,.34,.63),skyH);
 vec3 duskSky=mix(vec3(1.15,.22,.12),vec3(.22,.15,.37),skyH);
 vec3 c=mix(nightSky,daySky,smoothstep(-.10,.78,sunUp));
 c=mix(c,duskSky,dusk*.88);
 c+=mix(vec3(.05,.12,.25),vec3(.46,.16,.045),day)*exp(-abs(p.y-h)*3.2)*(.12+.28*dusk);
 float atmosphericGlow=exp(-length(p-sunPos)*3.0);c+=celestialTint*atmosphericGlow*(.07+.12*dusk);
 vec2 cloudP=vec2(p.x*2.25+.16*sin(phase),p.y*4.35+.35);
 float cloudA=noise2(cloudP);float cloudB=noise2(cloudP*4.0+vec2(3.7,6.2));
 float cloudField=cloudA*.77+cloudB*.23;
 float cloudMask=smoothstep(.525,.705,cloudField)*smoothstep(h+.07,.82,p.y);
 float cloudVolume=smoothstep(.55,.77,cloudField);
 vec3 cloudShadow=mix(vec3(.065,.12,.25),vec3(.34,.19,.21),day);
 vec3 cloudLight=mix(vec3(.30,.43,.67),vec3(1.18,.66,.37),day);
 vec3 cloudColor=mix(cloudShadow,cloudLight,cloudVolume);
 cloudColor=mix(cloudColor,vec3(.53,.30,.40),dusk*.62);
 c=mix(c,cloudColor,cloudMask*.82);
 float farNoise=noise2(vec2(p.x*2.0+4.3,2.0));
 float nearNoise=noise2(vec2(p.x*3.65-2.4,1.7));
 float farRidge=h+.135+(farNoise-.5)*.31+.018*sin(p.x*1.25+phase*.06)-.085*exp(-pow(p.x/.30,2.));
 float nearRidge=h+.035+(nearNoise-.5)*.205+.012*sin(p.x*2.15-phase*.05)-.035*exp(-pow(p.x/.34,2.));
 float farMask=step(h,p.y)*(1.-step(farRidge,p.y));
 float nearMask=step(h,p.y)*(1.-step(nearRidge,p.y));
 vec3 farColor=mix(vec3(.065,.105,.20),vec3(.28,.18,.19),day);
 vec3 nearColor=mix(vec3(.028,.065,.13),vec3(.16,.105,.11),day);
 c=mix(c,farColor,farMask*.97);c=mix(c,nearColor,nearMask*.94);
 vec2 boatPos=vec2(.22*sin(phase),h+.034+.018*sin(2.*phase+.3));
 float boatAngle=.027*sin(2.*phase+.2)+.011*cos(phase);
 float depth=max(0.,h-p.y);vec3 water=vec3(0.);
 if(p.y<h){
  vec2 domain=vec2(p.x*2.0+depth*.52,depth*3.8);
  float warp=noise2(domain+vec2(phase*.045,2.6));
  float warpFine=noise2(domain*2.7+vec2(1.8,phase*.12));
  float swell=sin(p.x*4.4+depth*10.4+(warp-.5)*3.0+.68*sin(p.x*2.25-phase*.65)-phase*.78);
  float crossWave=sin(p.x*11.7-depth*18.5+(warpFine-.5)*4.4+phase*1.05);
  float micro=.5;if(uQuality>.5)micro=noise2(vec2(p.x*19.+phase*.12,depth*27.-phase*.09));
  float wave=swell*.48+crossWave*.25+(warp-.5)*.34+(micro-.5)*.28;
  float depthFade=1.-exp(-depth*2.0);
  vec3 shallow=mix(vec3(.055,.25,.32),vec3(.075,.21,.27),day);
  vec3 deep=mix(vec3(.009,.038,.095),vec3(.012,.078,.12),day);
  water=mix(shallow,deep,depthFade);
  water+=vec3(.028,.074,.092)*wave;
  float crestA=smoothstep(.86,.995,.5+.5*sin(p.x*6.3+depth*14.+warp*3.2-phase))*exp(-depth*1.65);
  float crestB=smoothstep(.94,.999,.5+.5*sin(p.x*15.5-depth*27.+warpFine*4.+phase*1.4))*exp(-depth*2.45);
  water+=mix(vec3(.05,.16,.22),vec3(.19,.23,.21),day)*(crestA*.09+crestB*.045);
  vec2 radial=vec2((p.x-boatPos.x)*1.1,depth*1.8);
  float ring=sin(length(radial)*34.-phase*2.6+warp*1.4);
  float ringMask=exp(-depth*3.4)*smoothstep(.025,.10,depth)*exp(-abs(p.x-boatPos.x)*1.5);
  float ringCrest=smoothstep(.90,.995,.5+.5*ring)*ringMask;
  water+=mix(vec3(.10,.24,.31),vec3(.22,.24,.20),day)*ringCrest*.12;
  float rippleX=.035*sin(depth*15.+phase*1.7)+.014*(warp-.5);
  float path=exp(-abs(p.x-sunPos.x-rippleX)*(10.5+depth*3.8));
  float broken=smoothstep(.94,.999,.5+.5*sin(depth*32.+p.x*7.2+phase*2.+warp*2.4));
  water+=celestialTint*path*broken*exp(-depth*1.72)*(.25+.64*day);
  float boatGlaze=exp(-abs(p.x-boatPos.x)*8.5)*exp(-depth*5.8);
  water+=mix(vec3(.10,.20,.28),vec3(.34,.25,.16),day)*boatGlaze*(.025+.035*warpFine);
  float trailDir=-sign(cos(phase));float speed=smoothstep(.06,.48,abs(cos(phase)));
  float trail=(p.x-boatPos.x)*trailDir;
  float lateralA=p.y-(h-.145-trail*.15+.021*sin(trail*10.+phase));
  float lateralB=p.y-(h-.155-trail*.29+.024*sin(trail*8.2+phase+1.1));
  float envelope=smoothstep(.015,.12,trail)*(1.-smoothstep(.62,1.02,trail))*speed;
  float wakeA=exp(-abs(lateralA)*72.)*envelope;
  float wakeB=exp(-abs(lateralB)*58.)*envelope;
  float wakeSoft=exp(-abs(p.y-(h-.20)-trail*.21)*18.)*exp(-max(trail,0.)*1.9)*smoothstep(0.,.14,trail)*speed;
  float foamNoise=.55+.45*sin(p.x*31.+depth*17.+phase*2.);
  water+=vec3(.18,.39,.46)*wakeSoft*.26;
  water+=vec3(.47,.72,.75)*(wakeA*.48+wakeB*.38)*foamNoise;
 }
 vec2 q=rot(-boatAngle)*(p-boatPos);
 float hullL=0.,hullR=0.,sailL=0.,sailR=0.;
 float boatRegion=step(abs(q.x),.34)*step(-.16,q.y)*step(q.y,.31);
 if(boatRegion>.0){
  hullL=boatTri(q,vec2(-.30,.02),vec2(-.14,-.13),vec2(.14,-.13));
  hullR=boatTri(q,vec2(-.30,.02),vec2(.14,-.13),vec2(.30,.02));
  sailL=boatTri(q,vec2(-.075,.025),vec2(.02,.29),vec2(.02,.025));
  sailR=boatTri(q,vec2(.02,.29),vec2(.17,.025),vec2(.02,.025));
 }
 if(p.y<h)c=water;
 float boatShadow=exp(-pow((p.x-boatPos.x)*4.6,2.)-pow((p.y-(h-.022))*29.,2.));
 c=mix(c,c*vec3(.28,.43,.54),boatShadow*.34);
 float paperGrain=.5;if(max(sailL,sailR)+max(hullL,hullR)>.0)paperGrain=noise2(q*142.+vec2(2.1,5.4));
 float paperWash=.5+.5*sin(q.x*34.+q.y*11.)*sin(q.y*27.-q.x*5.);
 vec3 paperBase=mix(vec3(.98,.86,.66),vec3(.83,.61,.40),paperGrain*.18+paperWash*.07);
 vec3 sailLeft=mix(vec3(1.12,.93,.69),vec3(.94,.72,.46),paperGrain*.18);
 vec3 sailRight=mix(vec3(.72,.48,.29),vec3(.90,.64,.39),paperWash*.18);
 vec3 hullLeft=mix(vec3(.91,.65,.39),vec3(1.06,.81,.50),paperGrain*.16);
 vec3 hullRight=mix(vec3(.48,.27,.16),vec3(.69,.42,.23),paperWash*.18);
 c=mix(c,sailLeft,sailL);
 c=mix(c,sailRight,sailR);
 c=mix(c,hullLeft,hullL);
 c=mix(c,hullRight,hullR);
 float sailInset=0.,sailFoldFacet=0.,sailFoldLine=0.,sailBaseFold=0.,sailEdgeL=0.,sailEdgeR=0.,hullCrease=0.,hullFold=0.,hullFold2=0.,boatOutline=0.,bowTip=0.;
 if(boatRegion>.0){
  sailInset=boatTri(q,vec2(.02,.275),vec2(.02,.055),vec2(.145,.055));
  sailFoldFacet=boatTri(q,vec2(-.072,.026),vec2(.02,.145),vec2(.02,.026));
  sailFoldLine=boatLine(q,vec2(.02,.29),vec2(.02,.025),.0030);
  sailBaseFold=boatLine(q,vec2(-.075,.025),vec2(.17,.025),.0025);
  sailEdgeL=boatLine(q,vec2(-.075,.025),vec2(.02,.29),.0030);
  sailEdgeR=boatLine(q,vec2(.02,.29),vec2(.17,.025),.0030);
  hullCrease=boatLine(q,vec2(-.14,-.13),vec2(.14,-.13),.0028);
  hullFold=boatLine(q,vec2(-.30,.02),vec2(.02,-.085),.0022);
  hullFold2=boatLine(q,vec2(.30,.02),vec2(.02,-.085),.0022);
  boatOutline=boatLine(q,vec2(-.30,.02),vec2(.30,.02),.005);
  bowTip=boatDisk(q,vec2(-.285,.018),.004)+boatDisk(q,vec2(.285,.018),.004);
 }
 c=mix(c,vec3(.55,.34,.20),sailInset*.46);
 c=mix(c,vec3(.79,.58,.36),sailFoldFacet*.52);
 c=mix(c,vec3(.26,.15,.09),boatOutline*.96);
 c=mix(c,vec3(.31,.18,.11),sailFoldLine*.92);
 c=mix(c,vec3(.45,.26,.14),sailBaseFold*.84);
 c=mix(c,vec3(.39,.23,.14),max(sailEdgeL,sailEdgeR)*.72);
 c=mix(c,vec3(.48,.29,.17),hullCrease*.78);
 c=mix(c,vec3(.55,.34,.21),max(hullFold,hullFold2)*.62);
 c=mix(c,vec3(.42,.26,.16),bowTip*.5);
 float night=1.-smoothstep(.08,.38,day);
 float sunDisk=0.,moonDisk=0.;
 if(p.y>h&&length(p-sunPos)<.13){sunDisk=boatDisk(p,sunPos,.115);moonDisk=max(0.,boatDisk(p,sunPos,.105)-boatDisk(p,sunPos+vec2(.048,.018),.094));}
 float celestial=mix(sunDisk,moonDisk,night);
 vec3 diskColor=mix(vec3(1.0,.76,.43),vec3(.74,.85,1.0),night);
 c=mix(c,diskColor,celestial);
 float halo=exp(-length(p-sunPos)*13.)*(.045+.075*day);
 c+=diskColor*halo;
 float stars=0.;if(day<.52&&p.y>h+.11)stars=star(p*54.+vec2(12.4,7.2))*(1.-smoothstep(.14,.52,day))*smoothstep(h+.11,.52,p.y);
 float twinkle=.78+.22*sin(phase*2.+h2(floor(p*54.))*6.28318);
 c+=vec3(.56,.72,1.0)*stars*twinkle;
 color=vec4(tone(c),1.);
}