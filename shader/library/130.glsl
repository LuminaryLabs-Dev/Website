// 130 — Midnight Viaduct
// Super Shader: a warm express train crossing a monumental stone viaduct at blue hour.
// Single-pass procedural GLSL ES 3.00; no textures or external dependencies.
float mvGlow(float d,float width){return exp(-d*d/max(.00001,width*width));}
float mvCloud(vec2 p){float v=0.,a=.56;for(int i=0;i<3;i++){v+=a*noise2(p);p=rot(.57)*p*2.03+7.;a*=.5;}return v;}
void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=uvp(pixel);
    float aspect=uResolution.x/uResolution.y;
    float tall=1.-smoothstep(.60,.92,aspect);
    float yScale=mix(1.,.82,tall);
    p.y=p.y*yScale+.16*tall;
    float aa=1.35/min(uResolution.x,uResolution.y);
    // A deterministic 32-second cycle keeps train, clouds and water phase-locked.
    float t=mod(uTime,32.);
    float phase=6.28318530718*t/32.;

    // Layered blue-hour sky, moonlight and sparse stars.
    float skyMix=smoothstep(-.18,.92,p.y);
    vec3 c=mix(vec3(.24,.105,.12),vec3(.012,.024,.065),skyMix);
    c+=vec3(.20,.075,.045)*exp(-pow((p.y+.02)*4.6,2.));
    float cloud=mvCloud(p*vec2(1.35,2.1)+vec2(.12*sin(phase),.035*cos(phase)));
    float cloudVeil=smoothstep(.43,.68,cloud)*smoothstep(-.10,.62,p.y)*(1.-smoothstep(.68,.94,p.y));
    float cloudEdge=smoothstep(.58,.80,cloud)*smoothstep(.10,.82,p.y);
    c+=vec3(.068,.052,.075)*cloudVeil;
    c+=vec3(.022,.035,.066)*smoothstep(.56,.78,cloud)*smoothstep(.05,.70,p.y);
    c+=vec3(.030,.038,.062)*cloudEdge*.34;
    float horizonHaze=exp(-pow((p.y+.045)*5.2,2.))*smoothstep(-.34,.08,p.y);
    c=mix(c,vec3(.255,.145,.135),horizonHaze*.23);
    float stars=star(p*vec2(43.,35.)+vec2(4.1,1.7));
    if(uQuality>.5)stars+=.34*star(p*vec2(91.,74.)+vec2(18.2,8.4));
    float twinkle=.80+.20*sin(phase*3.+p.x*5.3+p.y*8.1);
    c+=vec3(.48,.59,.82)*stars*twinkle*smoothstep(.02,.42,p.y);
    vec2 moonP=vec2(-.57,.48);
    float moonD=length(vec2(p.x-moonP.x,(p.y-moonP.y)/yScale));
    float moon=1.-smoothstep(.058,.058+aa,moonD);
    float moonGlow=mvGlow(moonD,.23)*.22+mvGlow(moonD,.43)*.055;
    vec2 moonUv=(p-moonP)/.058;
    float moonGrain=noise2(moonUv*2.8+vec2(4.2,1.7));
    float craterA=1.-smoothstep(.10,.17,length(moonUv-vec2(-.28,.20)));
    float craterB=1.-smoothstep(.07,.12,length(moonUv-vec2(.32,-.24)));
    float craterC=1.-smoothstep(.05,.10,length(moonUv-vec2(.10,.37)));
    vec3 moonCol=mix(vec3(.66,.62,.55),vec3(1.0,.91,.72),sat(.62+(p.x-moonP.x)*.55));
    moonCol*=.91+.12*moonGrain-.08*max(craterA,max(craterB,craterC));
    c+=vec3(.76,.57,.39)*moonGlow;
    c=mix(c,moonCol,moon);

    // Distant ridgelines and the valley beyond the bridge.
    float ridgeA=-.025+.032*sin(p.x*1.45+.4)+.016*sin(p.x*4.2+1.3);
    float ridgeB=-.105+.024*sin(p.x*2.8+1.2)+.010*sin(p.x*7.1+.7);
    c=mix(c,vec3(.145,.145,.22),1.-smoothstep(ridgeA-aa,ridgeA+aa,p.y));
    c=mix(c,vec3(.075,.105,.16),1.-smoothstep(ridgeB-aa,ridgeB+aa,p.y));
    c+=vec3(.035,.045,.065)*exp(-abs(p.y+.34)*8.);
    float valleyFog=cloud;
    float mistBand=exp(-pow((p.y+.30+.018*sin(p.x*2.3))*9.,2.))*smoothstep(.25,.72,valleyFog);
    c+=vec3(.040,.052,.075)*mistBand*.58;
    vec2 cityCell=floor(vec2(p.x*19.,p.y*34.));
    vec2 cityLocal=fract(vec2(p.x*19.,p.y*34.))-.5;
    float citySeed=h2(cityCell+vec2(2.1,7.4));
    float cityWindow=step(.965,citySeed)*(1.-smoothstep(.035,.085,length(cityLocal)))*smoothstep(-.42,-.12,p.y)*(1.-smoothstep(-.08,.02,p.y));
    c+=vec3(1.0,.48,.20)*cityWindow*.48;

    // Repeated semicircular arches cut into the heavy stone deck.
    const float period=.43;
    float lx=mod(p.x+period*.5,period)-period*.5;
    float archD=length(vec2(lx,max(0.,p.y+.485)))-.163;
    float body=smoothstep(-.825-aa,-.825+aa,p.y)*(1.-smoothstep(-.205-aa,-.205+aa,p.y));
    float stoneMask=body*smoothstep(-aa,aa,archD);
    float grain=noise2(p*vec2(31.,22.)+vec2(2.7,11.));
    float blockU=(p.x+.215)*10.8;
    float blockV=(p.y+.825)*6.2+floor(blockU)*.5;
    float cellX=fract(blockU),cellY=fract(blockV);
    float edgeX=min(cellX,1.-cellX),edgeY=min(cellY,1.-cellY);
    float mortar=1.-smoothstep(.010,.027,min(edgeX,edgeY));
    float bevel=smoothstep(.0,.035,min(edgeX,edgeY));
    float stoneCloud=.5*(grain+cloud);
    vec3 stone=mix(vec3(.095,.105,.135),vec3(.225,.184,.158),grain*.58+stoneCloud*.24);
    stone+=vec3(.022,.018,.015)*sin(p.y*48.+p.x*9.);
    stone+=vec3(.014,.012,.010)*bevel;
    float stoneLight=.78+.16*smoothstep(-.7,.15,p.x)+.08*smoothstep(-.8,-.25,p.y);
    stone*=stoneLight;
    stone+=vec3(.022,.017,.012)*exp(-abs(p.y+.205)*105.);
    stone-=vec3(.070,.060,.050)*mortar;
    float pier=1.-smoothstep(.035,.065,period*.5-abs(lx));
    stone+=vec3(.055,.044,.035)*pier;
    stone+=vec3(.075,.052,.032)*exp(-abs(archD)*95.)*body;
    float pierShade=1.-smoothstep(.035,.070,period*.5-abs(lx));
    stone*=1.-.12*pierShade;
    c=mix(c,stone,stoneMask);

    // Cut-stone voussoirs give each arch a readable inner ring.
    float archInnerD=length(vec2(lx,max(0.,p.y+.485)))-.137;
    float archOuterInside=1.-smoothstep(-aa,aa,archD);
    float archInnerInside=1.-smoothstep(-aa,aa,archInnerD);
    float voussoirMask=clamp(archOuterInside-archInnerInside,0.,1.)*body;
    float archAngle=atan(max(0.,p.y+.485)+.00001,lx);
    float jointU=(archAngle+1.5707963)/3.14159265*12.;
    float jointF=fract(jointU);
    float jointEdge=min(jointF,1.-jointF);
    float voussoirJoint=1.-smoothstep(.012,.045,jointEdge);
    vec3 voussoir=mix(vec3(.145,.112,.098),vec3(.255,.196,.155),sat(.55+.25*grain+.2*stoneCloud));
    voussoir-=vec3(.075,.060,.046)*voussoirJoint;
    voussoir+=vec3(.018,.014,.010)*smoothstep(.04,.11,archInnerD);
    c=mix(c,voussoir,voussoirMask);
    float archReveal=exp(-abs(archInnerD)*75.)*body;
    c+=vec3(.075,.055,.040)*archReveal;
    float keystone=mvGlow(lx,.024)*mvGlow(p.y+.646,.018)*body;
    c+=vec3(.075,.054,.035)*keystone;
    float archBounce=exp(-abs(lx)*5.5-abs(p.y+.64)*3.2)*body*(1.-smoothstep(0.,.025,archD));
    c+=vec3(.018,.028,.045)*archBounce;
    float archAmbient=exp(-abs(lx)*3.8-abs(p.y+.53)*1.8)*body*(1.-smoothstep(0.,.02,archD));
    c+=vec3(.022,.035,.050)*archAmbient;

    // Projecting cornice, parapet and iron guardrail.
    float fascia=1.-smoothstep(0.,aa,abs(p.y+.205)-.025);
    c=mix(c,vec3(.075,.083,.108),fascia);
    float cap=1.-smoothstep(0.,aa,abs(p.y+.176)-.012);
    c=mix(c,vec3(.245,.205,.175),cap);
    float rail=1.-smoothstep(0.,aa,abs(p.y+.128)-.004);
    c=mix(c,vec3(.038,.052,.074),rail);
    float postX=abs(mod(p.x+.215,.215)-.1075);
    float posts=(1.-smoothstep(.006,.012,postX))*(1.-smoothstep(0.,aa,abs(p.y+.151)-.021));
    c=mix(c,vec3(.055,.067,.084),posts);

    // Rails and sleepers catch the last warm light.
    float sleeperX=abs(mod(p.x+.215,.105)-.0525);
    float sleepers=(1.-smoothstep(.012,.019,sleeperX))*(1.-smoothstep(0.,aa,abs(p.y+.191)-.004));
    c=mix(c,vec3(.105,.082,.067),sleepers);
    float railA=1.-smoothstep(0.,aa,abs(p.y+.184)-.0025);
    float railB=1.-smoothstep(0.,aa,abs(p.y+.169)-.0025);
    c=mix(c,vec3(.40,.29,.18),max(railA,railB));
    float bridgeLampX=abs(mod(p.x+.215,.43)-.215);
    float bridgeLampY=abs(p.y+.232);
    float bridgeLampPool=exp(-bridgeLampX*13.-bridgeLampY*12.)*body;
    c+=vec3(.090,.045,.018)*bridgeLampPool;

    // The moving consist: separate coaches, locomotive, wheels and lit windows.
    float trainScale=clamp(aspect/1.3,.56,1.);
    float span=aspect*.70+.78;
    float travel=t*span/16.+.018*sin(phase*5.);
    float tx=mod(travel,2.*span)-span;
    vec2 q=vec2((p.x-tx)/trainScale,p.y+.083);
    float consist=(1.-smoothstep(1.12,1.16,q.x))*(smoothstep(-1.20,-1.16,q.x));
    float coachCell=mod(q.x+.14,.42)-.21;
    float coachD=sdBox(vec3(coachCell,q.y,0.),vec3(.178,.055,.1));
    float coachMask=(1.-smoothstep(0.,aa,coachD))*consist*(1.-smoothstep(.48,.56,q.x));
    c=mix(c,vec3(.035,.048,.074),coachMask);
    float coachRoof=(1.-smoothstep(0.,aa,sdBox(vec3(coachCell,q.y-.053,0.),vec3(.18,.009,.1))))*consist*(1.-smoothstep(.48,.56,q.x));
    c=mix(c,vec3(.16,.18,.22),coachRoof);
    float winCell=mod(q.x+.14,.42)-.21;
    float winD=sdBox(vec3(winCell,q.y-.006,0.),vec3(.047,.024,.1));
    float windows=(1.-smoothstep(0.,aa,winD))*consist*(1.-smoothstep(.48,.56,q.x));
    c=mix(c,vec3(1.0,.61,.26),windows);
    c+=vec3(.36,.16,.045)*mvGlow(winD,.045)*windows;
    float wheelCell=mod(q.x+.14,.42)-.21;
    float underframe=1.-smoothstep(0.,aa,sdBox(vec3(coachCell,q.y+.050,0.),vec3(.171,.012,.1)));
    c=mix(c,vec3(.018,.026,.041),underframe*coachMask);
    float belt=1.-smoothstep(0.,aa,abs(q.y+.032)-.003);
    c=mix(c,vec3(.115,.132,.155),belt*coachMask);
    float wheelD=length(vec2(wheelCell,q.y+.058))-.021;
    float wheels=(1.-smoothstep(0.,aa,wheelD))*consist*(1.-smoothstep(.48,.56,q.x));
    c=mix(c,vec3(.012,.018,.031),wheels);
    float hub=1.-smoothstep(.002,.006,abs(length(vec2(wheelCell,q.y+.058))-.009));
    c=mix(c,vec3(.37,.25,.13),hub*wheels);

    float engineD=sdBox(vec3(q.x-.78,q.y-.004,0.),vec3(.245,.066,.1));
    float engine=(1.-smoothstep(0.,aa,engineD))*consist;
    c=mix(c,vec3(.075,.105,.135),engine);
    float cab=1.-smoothstep(0.,aa,sdBox(vec3(q.x-.66,q.y-.045,0.),vec3(.072,.034,.1)));
    c=mix(c,vec3(.12,.15,.18),cab*consist);
    float cabGlass=1.-smoothstep(0.,aa,sdBox(vec3(q.x-.66,q.y-.035,0.),vec3(.045,.021,.1)));
    c=mix(c,vec3(.94,.62,.30),cabGlass*consist);
    float nose=1.-smoothstep(0.,aa,sdBox(vec3(q.x-1.015,q.y+.025,0.),vec3(.045,.036,.1)));
    c=mix(c,vec3(.18,.19,.20),nose*consist);
    float grill=1.-smoothstep(.002,.006,abs(fract((q.y+.04)*95.)-.5));
    c=mix(c,vec3(.26,.23,.19),grill*nose*consist*.35);
    float door=1.-smoothstep(.003,.007,abs(coachCell+.13));
    c=mix(c,vec3(.12,.14,.17),door*coachMask*.65);
    float chimney=1.-smoothstep(0.,aa,sdBox(vec3(q.x-.86,q.y-.083,0.),vec3(.022,.025,.1)));
    c=mix(c,vec3(.045,.055,.072),chimney*consist);
    float smokeWind=.035*sin(phase*2.+q.x*2.);
    vec2 smokeA=vec2(q.x-.86-smokeWind,q.y-.205-.025*sin(phase*2.));
    vec2 smokeB=vec2(q.x-.98-smokeWind*.7,q.y-.285-.020*sin(phase*2.+1.));
    vec2 smokeC=vec2(q.x-1.09-smokeWind*.45,q.y-.365-.015*sin(phase*2.+2.));
    float puffA=1.-smoothstep(.055,.105,length(smokeA*vec2(.78,1.0)));
    float puffB=1.-smoothstep(.060,.115,length(smokeB*vec2(.86,1.0)));
    float puffC=1.-smoothstep(.052,.100,length(smokeC*vec2(.92,1.0)));
    float steam=(puffA*.46+puffB*.35+puffC*.24)*consist;
    c=mix(c,vec3(.19,.22,.27),steam*.48);
    c+=vec3(.035,.045,.060)*steam;
    float head=length(vec2(q.x-1.065,q.y+.006));
    c+=vec3(1.0,.66,.30)*mvGlow(head,.045)*consist*.85;
    float headBeam=exp(-pow((q.y+.012)/.032,2.)-max(0.,1.2-q.x)*1.8)*step(.95,q.x);
    c+=vec3(.19,.105,.04)*headBeam*consist;
    float lampX=abs(mod(p.x+.215,.43)-.215);
    float lamps=(1.-smoothstep(.009,.014,lampX))*(1.-smoothstep(0.,aa,abs(p.y+.232)-.013));
    c=mix(c,vec3(.98,.55,.22),lamps);
    c+=vec3(.32,.13,.035)*mvGlow(lampX,.075)*mvGlow(p.y+.232,.045);

    // A dark river and distant bank anchor the underside of the arches.
    float waterLine=-.742+.010*sin(p.x*5.7+phase*1.0)+.003*sin(p.x*11.+phase*2.0);
    float water=1.-smoothstep(waterLine-aa,waterLine+aa,p.y);
    vec3 waterCol=mix(vec3(.010,.026,.049),vec3(.030,.070,.096),sat((waterLine-p.y)*4.5));
    float waterDepth=sat((waterLine-p.y)*2.7);
    waterCol+=vec3(.008,.018,.025)*waterDepth;
    // The bridge and its warm lamps stretch into the moving river surface.
    vec2 reflectP=vec2(p.x+.006*sin(p.y*46.+phase*3.0),2.*waterLine-p.y+.008*sin(p.x*15.+phase*2.0));
    float rLx=mod(reflectP.x+period*.5,period)-period*.5;
    float rArch=length(vec2(rLx,max(0.,reflectP.y+.485)))-.163;
    float rBody=smoothstep(-.825,-.79,reflectP.y)*(1.-smoothstep(-.24,-.205,reflectP.y));
    float rStone=rBody*smoothstep(-.015,.015,rArch);
    float rPier=1.-smoothstep(.035,.07,period*.5-abs(rLx));
    waterCol=mix(waterCol,vec3(.024,.040,.065),rStone*.84);
    waterCol+=vec3(.060,.045,.030)*rPier*rBody*.56;
    float reflectedTrain=exp(-abs(p.x-tx)*3.2)*exp(-abs(p.y-waterLine+.105)*8.8);
    float reflectedHeadlamp=exp(-abs(p.x-(tx+1.065*trainScale))*22.)*exp(-abs(p.y-waterLine+.12)*7.0);
    waterCol+=vec3(.34,.145,.050)*reflectedTrain*.32;
    waterCol+=vec3(.36,.17,.065)*reflectedHeadlamp*.42;
    float lampCell=abs(mod(p.x+.215,.43)-.215);
    float lampReflection=exp(-lampCell*19.-abs(p.y-waterLine+.12)*7.2);
    float lampStreak=exp(-lampCell*9.-abs(p.y-waterLine+.19)*4.2);
    waterCol+=vec3(.28,.125,.045)*lampReflection*.62;
    waterCol+=vec3(.075,.055,.040)*lampStreak*.48;
    float moonPath=exp(-pow((p.x-moonP.x)/.105,2.))*exp(-abs(p.y-waterLine+.14)*5.2);
    float moonFlicker=.48+.52*sat(sin(p.x*31.+p.y*17.+phase*4.0));
    waterCol+=vec3(.25,.22,.16)*moonPath*moonFlicker*.31;
    float wavePhase=p.y*78.+sin(p.x*6.2+phase)*2.4+phase*7.0;
    float ripple=sin(wavePhase);
    float rippleLines=smoothstep(.78,.99,ripple)*(.35+.65*sat(sin(p.x*11.+phase*2.0)));
    float broadWave=.5+.5*sin(p.x*13.+sin(p.y*17.+phase*2.0)*.65+phase*3.0);
    float fineWave=.5+.5*sin(p.x*29.-p.y*8.+phase*5.0);
    waterCol+=vec3(.052,.078,.102)*rippleLines;
    waterCol+=vec3(.016,.030,.045)*pow(broadWave,6.)*water;
    if(uQuality>.5)waterCol+=vec3(.010,.018,.026)*pow(fineWave,12.)*water;
    waterCol*=.91+.09*sin(p.x*3.2+phase);
    // Thin specular glints break the long reflection into moving water facets.
    float glintPhase=p.y*96.+sin(p.x*8.0+phase*2.0)*3.0+phase*5.0;
    float glints=smoothstep(.965,.998,sin(glintPhase))*exp(-abs(p.y-waterLine+.18)*3.6);
    waterCol+=vec3(.085,.112,.135)*glints;
    c=mix(c,waterCol,water);
    float bank=-.986+.009*sin(p.x*4.2+1.1);
    c=mix(c,vec3(.007,.014,.026),1.-smoothstep(bank-aa,bank+aa,p.y));
    float vignette=1.-.10*smoothstep(.55,1.75,length(vec2(p.x*.52,p.y*.42)));
    c*=vignette;
    c+=vec3(1.0,.78,.58)*(noise2(pixel*.37+vec2(19.1,7.3))-.5)*.006;
    color=vec4(clamp(c,0.,1.),1.);
}
