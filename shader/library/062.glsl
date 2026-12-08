// Copperplate Tide — P03: final engraving pass with a slow tidal envelope and coherent reflected motion.
float ctWave(float x,float band,float t,float tide){
    float phase=x*2.06+band*.62-t*.265+.022*sin(x*1.38+band*.24-t*.052);
    float swell=sin(phase);
    float crossSwell=sin(x*4.62-band*.81+t*.205);
    float envelope=.77+.23*cos(x*1.31+band*.30);
    return -.905+.1125*band+(.070+.004*tide)*swell*envelope+.025*crossSwell;
}
float ctLine(float x,float aa){return 1.-smoothstep(aa,aa*2.2,abs(x));}
void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=uvp(pixel);
    float t=uTime;
    float aa=1.3/max(1.,min(uResolution.x,uResolution.y));
    float aspect=uResolution.x/max(1.,uResolution.y);
    float sunX=mix(.18,.38,smoothstep(.68,1.28,aspect));
    float tide=.5+.5*sin(t*.11);
    float grain=noise2(pixel*.68);
    vec3 paper=vec3(.925,.815,.665);
    vec3 ink=vec3(.068,.135,.151);
    vec3 copper=vec3(.765,.235,.112);
    vec3 brightCopper=vec3(.925,.505,.255);
    vec3 c=paper*(.975+.05*grain);

    // Vermilion sun: radial burin cuts, a fine foil rim and a restrained halo.
    vec2 sunP=p-vec2(sunX,.49);
    float sunD=length(sunP);
    float sunAngle=atan(sunP.y,sunP.x);
    float disk=1.-smoothstep(.292-aa,.292+aa,sunD);
    float halo=exp(-max(sunD-.285,0.)*17.)*(1.-disk);
    c=mix(c,vec3(.79,.54,.36),halo*.13);
    float ringPhase=sunD*46.+.16*sin(sunAngle*5.);
    float sunRings=1.-smoothstep(.15,.15+aa*39.,abs(fract(ringPhase)-.5));
    float spokePhase=sunAngle*14.+sunD*6.;
    float sunSpokes=1.-smoothstep(.14,.14+aa*14.,abs(fract(spokePhase)-.5));
    vec3 sunBase=copper*(.96+.04*cos(sunAngle*2.+t*.025));
    sunBase=mix(sunBase,vec3(.34,.105,.075),sunRings*.15);
    sunBase=mix(sunBase,brightCopper,sunSpokes*.055);
    float solarRim=1.-smoothstep(.002,.002+aa*1.6,abs(sunD-.286));
    c=mix(c,sunBase*(.985+.025*grain),disk);
    c=mix(c,vec3(.36,.115,.078),solarRim*.72);

    // Open paper sky with fine horizontal rules and wind-drawn cloud filaments.
    float skyPhase=p.y*30.+.5;
    float skyInk=1.-smoothstep(.035,.035+aa*30.,abs(fract(skyPhase)-.5));
    c=mix(c,ink,.095*skyInk*(1.-disk));
    float cloudA=p.y-(.205+.015*sin(p.x*3.2+t*.035)+.004*sin(p.x*8.2-t*.05));
    float cloudB=p.y-(.275+.012*sin(p.x*4.65-t*.027));
    float cloudMask=(1.-smoothstep(.54,1.05,abs(p.x-sunX)))*(1.-disk);
    c=mix(c,vec3(.30,.30,.25),ctLine(cloudA,aa*.62)*cloudMask*.24);
    c=mix(c,vec3(.30,.30,.25),ctLine(cloudB,aa*.50)*cloudMask*.16);

    // Seven connected wave fronts preserve the original print rhythm with a slow tidal envelope.
    float waterMask=1.-smoothstep(-aa,aa,p.y-ctWave(p.x,8.,t,tide));
    for(int i=0;i<7;i++){
        float band=8.-float(i)*1.32;
        float d=p.y-ctWave(p.x,band,t,tide);
        float layer=1.-smoothstep(-aa,aa,d);
        float far=band/8.;
        vec3 shallow=mix(vec3(.18,.335,.325),vec3(.48,.49,.385),far);
        vec3 deep=mix(vec3(.025,.079,.094),shallow,far);
        float depth=clamp(-d/.22,0.,1.);
        vec3 base=mix(deep,shallow,.18*(1.-depth));

        // Parallel contour cuts grow denser toward the foreground.
        float density=mix(30.,43.,1.-far);
        float contour=d*density+.12*sin(p.x*9.8+band*.72-t*.11);
        float contourLine=1.-smoothstep(.055,.055+aa*density*1.8,abs(fract(contour+.5)-.5));
        base=mix(base,ink,.43*contourLine);

        // Two cross-cut families shade the lee while leaving the crest readable.
        float shade=1.-smoothstep(-.19,-.025,d);
        float hatchA=p.x*(14.+band*.52)+d*(23.+band)+band*.37;
        float hatchB=p.x*(10.5+band*.34)-d*(29.+band*.65)-band*.29;
        float cutA=1.-smoothstep(.10,.10+aa*16.,abs(fract(hatchA)-.5));
        float cutB=1.-smoothstep(.12,.12+aa*17.,abs(fract(hatchB)-.5));
        base=mix(base,ink,max(cutA,cutB)*shade*.145);

        // Broken cream foam and small copper glints are phase-locked to each crest.
        float crest=exp(-abs(d)*112.);
        float foamWave=.5+.5*cos(p.x*22.+band*1.7-t*.42);
        float foamDash=foamWave*foamWave;
        float dashPhase=p.x*(25.+band*.4)+band*1.9-t*.16;
        float dash=1.-smoothstep(.17,.17+aa*22.,abs(fract(dashPhase)-.5));
        float foam=crest*(.13+.29*foamDash+.18*dash);
        base=mix(base,paper,foam);
        base=mix(base,brightCopper,crest*foamDash*.035);
        c=mix(c,base,layer);
    }

    // The sun's reflection widens, breaks and drifts with the tide rather than forming a fixed stripe.
    float depth=clamp((-p.y-.015)/.94,0.,1.);
    float reflectionX=sunX+.035*sin(p.y*15.+t*.32)+.012*sin(p.y*34.-t*.18);
    float reflectionWidth=mix(.045,.155,depth);
    float reflectionCore=exp(-pow((p.x-reflectionX)/reflectionWidth,2.));
    float glintPhase=p.y*(19.+7.*depth)+.7*sin(p.x*18.+t*.2);
    float glints=1.-smoothstep(.10,.23,abs(fract(glintPhase+.5)-.5));
    float reflectionFade=(1.-smoothstep(.74,1.,depth))*(.82+.18*cos(p.x*12.+p.y*8.));
    float reflection=reflectionCore*glints*reflectionFade*waterMask;
    c=mix(c,mix(copper,brightCopper,.42),reflection*.58);
    c=mix(c,brightCopper,reflectionCore*glints*reflectionFade*waterMask*.055);

    float horizon=exp(-abs(p.y)*95.);
    c=mix(c,ink,horizon*.22);
    c*=.965+.065*grain;
    float vignette=1.-.10*smoothstep(1.05,1.85,length(p*vec2(.72,1.)));
    c*=vignette;
    color=vec4(clamp(c,0.,1.),1.);
}
