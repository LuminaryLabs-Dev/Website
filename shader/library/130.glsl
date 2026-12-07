// A warm express train moves across a richly coursed stone viaduct at blue hour.
float mvGlow(float d,float width){return exp(-d*d/max(.00001,width*width));}
void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=uvp(pixel);
    float aspect=uResolution.x/uResolution.y;
    float tall=1.-smoothstep(.60,.92,aspect);
    float yScale=mix(1.,.64,tall);
    p.y*=yScale;
    float aa=1.35/min(uResolution.x,uResolution.y);
    float t=uTime;

    // Layered blue-hour sky, moonlight and sparse stars.
    float skyMix=smoothstep(-.18,.92,p.y);
    vec3 c=mix(vec3(.24,.105,.12),vec3(.012,.024,.065),skyMix);
    c+=vec3(.20,.075,.045)*exp(-pow((p.y+.02)*4.6,2.));
    float cloud=fb(p*vec2(1.35,2.1)+vec2(t*.009,4.7));
    float cloudVeil=smoothstep(.44,.70,cloud)*smoothstep(-.10,.62,p.y)*(1.-smoothstep(.68,.94,p.y));
    c+=vec3(.060,.047,.070)*cloudVeil;
    c+=vec3(.022,.035,.066)*smoothstep(.56,.78,cloud)*smoothstep(.05,.70,p.y);
    float stars=star(p*vec2(43.,35.)+vec2(4.1,1.7))+.34*star(p*vec2(91.,74.)+vec2(18.2,8.4));
    float twinkle=.78+.22*sin(t*1.7+p.x*5.3+p.y*8.1);
    c+=vec3(.48,.59,.82)*stars*twinkle*smoothstep(.02,.42,p.y);
    vec2 moonP=vec2(-.57,.48);
    float moonD=length(vec2(p.x-moonP.x,(p.y-moonP.y)/yScale));
    float moon=1.-smoothstep(.058,.058+aa,moonD);
    float moonGlow=mvGlow(moonD,.23)*.19;
    vec3 moonCol=mix(vec3(.78,.71,.57),vec3(1.0,.91,.72),sat(.62+(p.x-moonP.x)*.55));
    float moonGrain=noise2((p-moonP)*83.);
    moonCol*=.94+.06*moonGrain;
    c+=vec3(.72,.55,.35)*moonGlow;
    c=mix(c,moonCol,moon);

    // Distant ridgelines and the valley beyond the bridge.
    float ridgeA=-.025+.032*sin(p.x*1.45+.4)+.016*sin(p.x*4.2+1.3);
    float ridgeB=-.105+.024*sin(p.x*2.8+1.2)+.010*sin(p.x*7.1+.7);
    c=mix(c,vec3(.145,.145,.22),1.-smoothstep(ridgeA-aa,ridgeA+aa,p.y));
    c=mix(c,vec3(.075,.105,.16),1.-smoothstep(ridgeB-aa,ridgeB+aa,p.y));
    c+=vec3(.035,.045,.065)*exp(-abs(p.y+.34)*8.);

    // Repeated semicircular arches cut into the heavy stone deck.
    const float period=.43;
    float lx=mod(p.x+period*.5,period)-period*.5;
    float archD=length(vec2(lx,max(0.,p.y+.485)))-.163;
    float body=smoothstep(-.825-aa,-.825+aa,p.y)*(1.-smoothstep(-.205-aa,-.205+aa,p.y));
    float stoneMask=body*smoothstep(-aa,aa,archD);
    float grain=noise2(p*vec2(31.,22.)+vec2(2.7,11.));
    float blocksX=abs(fract((p.x+.215)*10.8)-.5);
    float blocksY=abs(fract((p.y+.825)*6.2+floor((p.x+.215)*10.8)*.5)-.5);
    float mortar=1.-smoothstep(.018,.035,min(blocksX,blocksY));
    vec3 stone=mix(vec3(.105,.112,.145),vec3(.205,.17,.16),grain*.75);
    stone+=vec3(.018,.016,.017)*sin(p.y*48.+p.x*9.);
    stone*=.86+.14*smoothstep(-.7,.15,p.x);
    stone-=vec3(.055,.047,.04)*mortar;
    float pier=1.-smoothstep(.035,.065,period*.5-abs(lx));
    stone+=vec3(.055,.044,.035)*pier;
    stone+=vec3(.075,.052,.032)*exp(-abs(archD)*95.)*body;
    c=mix(c,stone,stoneMask);
    float keystone=mvGlow(lx,.024)*mvGlow(p.y+.646,.018)*body;
    c+=vec3(.075,.054,.035)*keystone;
    float archBounce=exp(-abs(lx)*5.5-abs(p.y+.64)*3.2)*body*(1.-smoothstep(0.,.025,archD));
    c+=vec3(.018,.028,.045)*archBounce;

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

    // The moving consist: separate coaches, locomotive, wheels and lit windows.
    float trainScale=clamp(aspect/1.5,.44,1.);
    float span=aspect*.70+.78;
    float travel=t*span/16.+.018*sin(t*.31);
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
    float head=length(vec2(q.x-1.065,q.y+.006));
    c+=vec3(1.0,.66,.30)*mvGlow(head,.045)*consist*.85;
    float headBeam=exp(-pow((q.y+.012)/.032,2.)-max(0.,1.2-q.x)*1.8)*step(.95,q.x);
    c+=vec3(.19,.105,.04)*headBeam*consist;
    float lampX=abs(mod(p.x+.215,.43)-.215);
    float lamps=(1.-smoothstep(.009,.014,lampX))*(1.-smoothstep(0.,aa,abs(p.y+.232)-.013));
    c=mix(c,vec3(.98,.55,.22),lamps);
    c+=vec3(.32,.13,.035)*mvGlow(lampX,.075)*mvGlow(p.y+.232,.045);

    // A dark river and distant bank anchor the underside of the arches.
    float waterLine=-.742+.010*sin(p.x*5.7+t*.23)+.003*sin(p.x*11.+t*.17);
    float water=1.-smoothstep(waterLine-aa,waterLine+aa,p.y);
    vec3 waterCol=mix(vec3(.009,.022,.047),vec3(.025,.058,.085),sat((waterLine-p.y)*4.5));
    // The bridge and its warm lamps stretch into the moving river surface.
    vec2 reflectP=vec2(p.x+.006*sin(p.y*46.+t*1.2),2.*waterLine-p.y+.008*sin(p.x*15.+t));
    float rLx=mod(reflectP.x+period*.5,period)-period*.5;
    float rArch=length(vec2(rLx,max(0.,reflectP.y+.485)))-.163;
    float rBody=smoothstep(-.825,-.79,reflectP.y)*(1.-smoothstep(-.24,-.205,reflectP.y));
    float rStone=rBody*smoothstep(-.015,.015,rArch);
    float rPier=1.-smoothstep(.035,.07,period*.5-abs(rLx));
    waterCol=mix(waterCol,vec3(.020,.031,.054),rStone*.76);
    waterCol+=vec3(.046,.033,.022)*rPier*rBody*.42;
    float reflectedTrain=exp(-abs(p.x-tx)*3.7)*exp(-abs(p.y-waterLine+.12)*7.5);
    waterCol+=vec3(.22,.095,.027)*reflectedTrain*.18;
    float lampCell=abs(mod(p.x+.215,.43)-.215);
    float lampReflection=exp(-lampCell*22.-abs(p.y-waterLine+.12)*8.);
    waterCol+=vec3(.16,.075,.028)*lampReflection*.42;
    float wavePhase=p.y*78.+sin(p.x*6.2+t*.42)*2.4+t*1.35;
    float ripple=sin(wavePhase);
    float rippleLines=smoothstep(.90,.995,ripple)*(.45+.55*sat(sin(p.x*11.+t*.32)));
    float broadWave=.5+.5*sin(p.x*13.+sin(p.y*17.+t*.5)*.65+t*.7);
    waterCol+=vec3(.040,.060,.082)*rippleLines;
    waterCol+=vec3(.012,.024,.037)*pow(broadWave,7.)*water;
    waterCol*=.90+.10*sin(p.x*3.2+t*.16);
    c=mix(c,waterCol,water);
    float bank=-.986+.009*sin(p.x*4.2+1.1);
    c=mix(c,vec3(.007,.014,.026),1.-smoothstep(bank-aa,bank+aa,p.y));
    color=vec4(clamp(c,0.,1.),1.);
}
