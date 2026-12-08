// Tidal Lighthouse — a cinematic coastal beacon above a living tidal field.
// Four-direction wave spectrum, Fresnel reflections and a scattering rotating beam.
float edge(float d){float w=max(fwidth(d),.00065);return 1.-smoothstep(-w,w,d);}
float band(float y,float a,float b){float w=max(fwidth(y),.0008);return smoothstep(a-w,a+w,y)*(1.-smoothstep(b-w,b+w,y));}
float hash21(vec2 p){vec3 q=fract(vec3(p.xyx)*vec3(.1031,.1030,.0973));q+=dot(q,q.yxz+33.33);return fract((q.x+q.y)*q.z);}
float noise21(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(hash21(i),hash21(i+vec2(1,0)),f.x),mix(hash21(i+vec2(0,1)),hash21(i+1.),f.x),f.y);}
float fbm21(vec2 p){float v=.62*noise21(p);if(uQuality>.5){p=rot(.57)*p*2.02+7.1;v+=.2666*noise21(p);}return v;}
float rectD(vec2 p,vec2 b){vec2 d=abs(p)-b;return length(max(d,0.))+min(max(d.x,d.y),0.);}
float waveHeight(vec2 w,float t,out vec2 grad,out float crest){
 vec2 d1=normalize(vec2(.82,.57)),d2=normalize(vec2(-.72,.69)),d3=normalize(vec2(.97,-.23)),d4=normalize(vec2(.12,.99));
 float a1=dot(w,d1)*12.8-t*1.04+.34*sin(w.x*2.7+w.y*3.6);
 float a2=dot(w,d2)*22.0-t*1.48+.26*sin(w.x*3.2-w.y*2.7);
 float a3=dot(w,d3)*39.0-t*1.91+.13*sin(w.y*7.1+w.x*3.5);
 float a4=dot(w,d4)*61.0-t*2.54;
 float s1=sin(a1),s2=sin(a2),s3=sin(a3),s4=sin(a4);
 float h=.011*s1+.0050*s2+.0024*s3+.0010*s4;
 grad=.011*12.8*cos(a1)*d1+.0050*22.0*cos(a2)*d2+.0024*39.0*cos(a3)*d3+.0010*61.0*cos(a4)*d4;
 crest=sat(.48+.27*s1+.17*s2+.08*s3);
 return h;
}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float t=uTime;float detail=mix(.58,1.,uQuality);
 float aspect=uResolution.x/max(1.,uResolution.y);float portrait=1.-smoothstep(.72,1.10,aspect);p.x/=mix(1.,.70,portrait);
 float horizon=mix(-.18,-.145,portrait)+.006*sin(p.x*1.8)+.0025*sin(p.x*5.1+t*.035);
 float skyV=sat((p.y-horizon)/1.24);
 vec3 c=mix(vec3(.94,.34,.22),vec3(.42,.20,.30),smoothstep(.06,.58,skyV));
 c=mix(c,vec3(.025,.047,.105),smoothstep(.56,1.04,skyV));
 c+=vec3(.045,.022,.035)*exp(-pow((p.y-.08)*3.0,2.));
 vec2 sunP=vec2(-.44,.27);float sunR=length(p-sunP);
 c+=vec3(.42,.16,.065)*exp(-sunR*3.2);
 c+=vec3(.16,.075,.035)*exp(-sunR*12.0);
 float sun=1.-smoothstep(.143,.151,sunR);c=mix(c,vec3(1.,.79,.53),sun);
 float cloudWarp=noise21(vec2(p.x*1.8+t*.012,p.y*5.5+2.4));
 float cloudA=fbm21(vec2(p.x*2.5+t*.016,p.y*11.0+cloudWarp*.8));
 float cloudB=noise21(vec2(p.x*4.3-t*.009,p.y*18.0+cloudWarp*.45+5.));
 float cloudBand=exp(-pow((p.y-(.40+.05*sin(p.x*2.1)+.016*sin(p.x*6.2)))*5.1,2.));
 float clouds=smoothstep(.43,.69,cloudA*.68+cloudB*.32)*cloudBand;
 float lowCloud=noise21(vec2(p.x*3.6-t*.008,p.y*22.+1.7));
 float lowBand=exp(-pow((p.y-(.15+.024*sin(p.x*3.2)))*8.2,2.));
 float cloud2=smoothstep(.48,.73,lowCloud)*lowBand;
 c=mix(c,vec3(.53,.29,.31),clouds*.55);
 c=mix(c,vec3(.94,.50,.34),cloud2*.32);
 float cirrus=pow(max(0.,sin(p.x*7.1+noise21(vec2(p.x*1.2+t*.008,p.y*21.))*2.5+t*.018)),16.)*exp(-pow((p.y-.70-.025*sin(p.x*2.))*12.,2.));
 c=mix(c,vec3(.60,.49,.53),cirrus*.20);
 float horizonHaze=exp(-abs(p.y-horizon)*16.);c=mix(c,vec3(.98,.54,.35),horizonHaze*.19);
 float cloudRim=exp(-abs(cloudA-.63)*38.)*cloudBand;c+=vec3(.16,.055,.025)*cloudRim*.12;
 float farY=horizon+.017*sin(p.x*3.0)+.010*sin(p.x*8.1+1.);
 float leftLand=(1.-smoothstep(-.25,.12,abs(p.x+.98)))*(1.-smoothstep(farY-.01,farY+.012,p.y));
 float rightLand=(1.-smoothstep(-.10,.25,abs(p.x-1.35)))*(1.-smoothstep(farY-.015,farY+.01,p.y));
 c=mix(c,vec3(.17,.20,.26),leftLand*.72);c=mix(c,vec3(.12,.17,.23),rightLand*.60);
 // A broad rotating beacon with a luminous core and a softer atmospheric envelope.
 vec2 lamp=vec2(.34,.43),ld=p-lamp;float angle=t*.285+.28;vec2 dir=vec2(cos(angle),sin(angle));
 float along=dot(ld,dir),side=abs(ld.x*dir.y-ld.y*dir.x);
 float beamWidth=.014+max(along,0.)*.074;
 float beamGate=smoothstep(.012,.12,along);
 float beamCore=beamGate*(1.-smoothstep(beamWidth*.28,beamWidth*.76,side))*exp(-max(along,0.)*.38);
 float beamBody=beamGate*(1.-smoothstep(beamWidth*.62,beamWidth*1.55,side))*exp(-max(along,0.)*.31);
 float beamMist=beamGate*(1.-smoothstep(beamWidth*1.2,beamWidth*3.8,side))*exp(-max(along,0.)*.24);
 float beamTexture=.88+.12*sin(along*7.0+side*5.0+t*.06);
 float cloudScatter=.70+.30*smoothstep(.35,.78,cloudA*.6+cloudB*.4);
 c+=vec3(1.,.73,.47)*beamMist*.10*beamTexture*cloudScatter;
 c+=vec3(1.,.68,.37)*beamBody*.20*beamTexture;
 c+=vec3(1.,.82,.55)*beamCore*.36*beamTexture;
 // Directional tidal swells: four wave bands share one height field and analytic normal.
 float depth=max(horizon-p.y,0.);vec2 waterPos=vec2(p.x,depth);
 vec2 waveGrad;float crest;float wave=waveHeight(waterPos,t,waveGrad,crest);
 float farFade=sat(depth*1.35);float nearFade=smoothstep(.0,.12,depth);
 vec3 water=mix(vec3(.105,.245,.27),vec3(.012,.042,.080),sat(depth*1.18));
 water+=vec3(.029,.066,.071)*wave*10.5;
 float swellShade=.5+.5*sin(depth*4.1+p.x*1.7-t*.28);
 water*=.94+.06*swellShade;
 vec3 n=normalize(vec3(-waveGrad.x*5.0,1.,-waveGrad.y*5.0));
 vec3 v=normalize(vec3(0.,.50,1.));vec3 l=normalize(vec3(-.30,.78,.55));
 float ndv=sat(dot(n,v));float fres=.025+.52*pow(1.-ndv,5.);
 vec3 reflected=mix(vec3(.025,.06,.095),vec3(.58,.31,.25),sat(.46-depth*.30));
 water=mix(water,reflected,fres*.55);
 float spec=pow(max(dot(reflect(-l,n),v),0.),mix(28.,62.,detail));
 water+=vec3(.28,.43,.44)*spec*mix(.18,.30,detail);
 float sunTrack=exp(-abs(p.x-sunP.x-.025*sin(depth*3.7-t*.22))*4.7);
 float sunGlint=pow(max(0.,cos(depth*29.-t*1.34+p.x*3.7)),20.);
 water+=vec3(1.,.52,.28)*sunTrack*sunGlint*exp(-depth*.90)*.28;
 float beaconTrack=exp(-abs(p.x-(.34+.025*sin(depth*4.3-t*.28)))*7.2)*exp(-depth*1.18);
 float beaconGlint=pow(max(0.,cos(depth*26.-t*1.55+p.x*2.7)),22.);
 water+=vec3(1.,.72,.43)*beaconTrack*beaconGlint*.27;
 float reflectedRay=beamGate*(1.-smoothstep(.018+depth*.028,.044+depth*.065,side))*exp(-max(along,0.)*.68);
 water+=vec3(1.,.63,.35)*reflectedRay*.15*(.35+.65*crest);
 float downward=smoothstep(.04,.52,-dir.y);float hitDist=(horizon-lamp.y)/min(dir.y,-.08);
 float hitX=lamp.x+dir.x*hitDist;float reflectionCenter=hitX+dir.x*depth*.32+.018*sin(depth*4.-t*.4);
 float beamReflection=exp(-abs(p.x-reflectionCenter)*(7.0+depth*2.4))*exp(-depth*.72)*downward;
 float reflectionGlint=.42+.58*pow(max(0.,cos(depth*24.-t*1.55+p.x*2.7)),18.);
 water+=vec3(1.,.69,.42)*beamReflection*reflectionGlint*.22;
 float foamNoise=noise21(vec2(p.x*10.5+t*.045,depth*13.5-t*.065));
 float whitecap=smoothstep(.70,.90,crest)*smoothstep(.43,.76,foamNoise)*exp(-depth*.38);
 water+=vec3(.40,.54,.51)*whitecap*.19*farFade;
 float brokenCrest=pow(max(0.,cos(dot(waterPos,normalize(vec2(-.72,.69)))*22.-t*1.48+.7)),24.)*smoothstep(.55,.82,foamNoise);
 water+=vec3(.22,.35,.34)*brokenCrest*.09*exp(-depth*.55);
 float ripple=sin(depth*72.+p.x*16.-t*2.35+.22*sin(p.x*4.));water+=vec3(.018,.040,.045)*pow(max(0.,ripple),22.)*nearFade*.32*detail;
 float grain=noise21(vec2(p.x*43.+t*.09,depth*51.))-.5;water+=vec3(.012,.025,.028)*grain*detail;
 float surfaceLine=exp(-abs(p.y-horizon)*100.);water+=vec3(.40,.56,.53)*surfaceLine*.20;
 float sea=1.-smoothstep(horizon-.0015,horizon+.0015,p.y);c=mix(c,water,sea);
 // Foam wraps the rock and breaks into moving, nonuniform fragments.
 float rockX=p.x-.34;
 float rockTop=-.205+.018*sin(rockX*8.8)+.009*sin(rockX*21.)+.004*(noise21(vec2(rockX*27.,2.))-.5);
 float foamDist=abs(p.y-rockTop);float foamN=noise21(vec2(p.x*32.+t*.12,t*.55+depth*20.));
 float foam=exp(-foamDist*135.)*(1.-smoothstep(.29,.48,abs(rockX)))*smoothstep(.29,.65,foamN);
 c=mix(c,vec3(.82,.88,.80),foam*.62);
 float rockBottom=-.49+.018*sin(rockX*7.7+1.)+.009*sin(rockX*18.);
 float rockV=sat((p.y-rockBottom)/max(.05,rockTop-rockBottom));
 float rockWidth=(.465-.112*abs(2.*rockV-1.)+.020*sin(rockX*13.+p.y*9.)+.012*sin(rockX*27.-p.y*15.)+.006*sin(rockX*48.+p.y*31.))*mix(1.,.80,portrait);
 float rockEdge=abs(rockX)-rockWidth+.008*sin(p.y*34.+p.x*21.)+.004*sin(p.y*67.-p.x*18.);
 float rockMask=edge(rockEdge)*smoothstep(rockBottom-.012,rockBottom+.012,p.y)*(1.-smoothstep(rockTop-.012,rockTop+.012,p.y));
 float stone=fbm21(vec2(p.x*18.+p.y*2.,p.y*27.));
 vec3 rock=mix(vec3(.012,.025,.037),vec3(.17,.17,.16),sat(stone*.95+(.28-p.y)*.5));
 float strata=sin(p.x*24.+p.y*11.+noise21(p*15.)*2.6);
 rock+=vec3(.078,.062,.047)*pow(max(0.,strata),13.)*.48;
 float fissure=pow(max(0.,sin(p.x*37.+p.y*7.+stone*2.8)),22.);
 rock-=vec3(.036,.038,.038)*fissure;
 float rockFace=sat(.52+.34*sin(p.x*5.4+p.y*2.8)+.18*sin(p.x*8.1+p.y*12.3));rock*=mix(.70,1.16,rockFace);
 float shelf=exp(-abs(p.y-(rockTop-.075+.018*sin(rockX*8.)))*34.)*rockMask;rock+=vec3(.035,.040,.037)*shelf;
 float lichen=uQuality>.5?pow(noise21(p*vec2(53.,41.)),8.)*rockMask:0.;
 rock+=vec3(.13,.14,.10)*lichen*.20*detail;
 float wetRim=exp(-abs(p.y-rockTop)*75.);rock+=vec3(.25,.28,.24)*wetRim;
 c=mix(c,rock,rockMask);
 float outerFoam=exp(-abs(p.y-rockTop)*110.)*(1.-smoothstep(.26,.48,abs(rockX)))*(1.-rockMask)*smoothstep(.25,.68,foamNoise);
 c=mix(c,vec3(.78,.86,.80),outerFoam*.52);
 // The striped tower retains its original taper and hand-built silhouette.
 vec2 q=p-vec2(.34,-.285);float ty=sat((q.y-.015)/.66);float towerHalf=mix(.092,.057,ty);
 float towerD=max(abs(q.x)-towerHalf,max(.015-q.y,q.y-.675));float tower=edge(towerD);
 float wallShade=1.-sat(q.x*2.8+.52);vec3 wall=mix(vec3(.27,.29,.30),vec3(.96,.86,.72),wallShade);
 wall*=.91+.09*smoothstep(-.32,.32,q.y);
 wall*=.91+.09*noise21(q*vec2(28.,42.));
 float redBand=max(band(q.y,.14,.235),max(band(q.y,.36,.455),band(q.y,.57,.635)));
 wall=mix(wall,vec3(.32,.072,.062),redBand);
 wall+=vec3(.045,.018,.012)*band(q.y,.137,.143);
 float mortar=band(q.y,.08,.086)+band(q.y,.29,.296)+band(q.y,.51,.516)+band(q.y,.405,.409);
 wall=mix(wall,vec3(.22,.21,.19),mortar*.42);
 float seam=band(q.x,-.002,.002)*(band(q.y,.09,.18)+band(q.y,.31,.40)+band(q.y,.53,.62));
 wall=mix(wall,vec3(.33,.29,.25),seam*.34);
 float edgeLight=exp(-abs(q.x+towerHalf*.72)*90.)*tower;wall+=vec3(.24,.18,.11)*edgeLight;
 float coolEdge=exp(-abs(q.x-towerHalf*.82)*85.)*tower;wall-=vec3(.055,.060,.062)*coolEdge;
 c=mix(c,wall,tower);
 float footing=edge(rectD(q-vec2(0,.028),vec2(.108,.025)));c=mix(c,vec3(.20,.21,.20),footing);
 for(int i=0;i<3;i++){float wy=.18+float(i)*.17;float win=edge(rectD(q-vec2(-.012,wy),vec2(.012,.025)));c=mix(c,vec3(.045,.064,.079),win);c+=vec3(.90,.48,.19)*win*.16;}
 // Lantern room: warm glazing, brass framing, gallery and roof.
 float deck=edge(abs(q.y-.672)-.012)*edge(abs(q.x)-.125);c=mix(c,vec3(.19,.16,.14),deck);
 float rail=band(q.y,.655,.661)*edge(abs(q.x)-.122);c=mix(c,vec3(.58,.42,.25),rail);
 for(int j=0;j<7;j++){float rx=-.105+float(j)*.035;float post=edge(rectD(q-vec2(rx,.637),vec2(.0028,.019)));c=mix(c,vec3(.43,.32,.22),post);}
 float lowerRail=band(q.y,.622,.627)*edge(abs(q.x)-.112);c=mix(c,vec3(.42,.31,.22),lowerRail);
 float lantern=edge(max(abs(q.x)-.091,max(.685-q.y,q.y-.795)));
 vec3 glass=mix(vec3(.12,.18,.22),vec3(1.,.74,.39),.78);float paneGlow=exp(-abs(q.x)*18.)*.48;
 glass+=vec3(1.,.52,.19)*paneGlow;c=mix(c,glass,lantern);
 float mullion=band(q.x,-.073,-.067)+band(q.x,-.025,-.019)+band(q.x,.023,.029)+band(q.x,.071,.077);
 c=mix(c,vec3(.15,.12,.095),mullion*lantern);
 float lanternBase=edge(rectD(q-vec2(0,.688),vec2(.105,.014)));c=mix(c,vec3(.24,.17,.11),lanternBase);
 float roofD=max(abs(q.x)-(.13-(q.y-.795)*1.12),max(.795-q.y,q.y-.89));float roof=edge(roofD);c=mix(c,vec3(.045,.065,.083),roof);
 float roofRim=band(q.y,.795,.803)*edge(abs(q.x)-.132);c=mix(c,vec3(.46,.31,.19),roofRim);
 float finial=edge(length(q-vec2(0,.91))-.012);c=mix(c,vec3(.10,.12,.14),finial);
 float lensR=length(q-vec2(0,.744));float lensA=atan(q.y-.744,q.x);
 float fresnelRings=exp(-abs(fract(lensR*62.)-.5)*24.)*lantern;
 float opticFlare=pow(max(0.,cos(lensA*10.-t*.38)),12.)*exp(-lensR*8.)*lantern;
 c+=vec3(1.,.69,.35)*fresnelRings*.12+vec3(1.,.76,.43)*opticFlare*.16;
 float lens=exp(-length(p-lamp)*48.);c+=vec3(1.,.68,.31)*lens*1.05;
 float lanternHalo=exp(-length(p-lamp)*8.5);c+=vec3(.42,.19,.075)*lanternHalo*.16;
 float towerSpill=exp(-length(vec2((p.x-.34)*1.3,(p.y-.40)*.75))*5.2);c+=vec3(.16,.075,.035)*towerSpill*.10;
 for(int b=0;b<2;b++){vec2 bp=vec2(-.12-float(b)*.16,.12+float(b)*.045);float bd=min(seg(p,bp+vec2(-.022,.007),bp),seg(p,bp,bp+vec2(.022,.007)));float gull=1.-smoothstep(.0015,.0045,bd);c=mix(c,vec3(.16,.13,.15),gull*.82);}
 float vignette=1.-.11*smoothstep(.62,1.5,length(p*vec2(.48,.78)));
 float paper=uQuality>.5?noise21(p*vec2(300.,300.)+vec2(t*.025,11.))-.5:0.;
 c=c*vignette+vec3(.010,.008,.006)*paper*detail;
 color=vec4(clamp(c,0.,1.),1.);
}
