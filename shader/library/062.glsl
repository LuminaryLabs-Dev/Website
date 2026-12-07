// Copperplate Tide — P04: qualification refinement of the accepted P03 plate.
// Preserve the same engraving language while reducing repeated per-band work.
float ctWave(float x,float band,float t){
    float swell=sin(x*2.05+band*.62-t*.28);
    float crossSwell=sin(x*4.65-band*.82+t*.22);
    float fineSwell=sin(x*9.7+band*1.6-t*.12);
    float envelope=.76+.24*cos(x*1.35+band*.31);
    return -.91+.112*band+.074*swell*envelope+.026*crossSwell+.008*fineSwell;
}
float ctLine(float x,float aa){return 1.-smoothstep(aa,aa*2.2,abs(x));}
void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=uvp(pixel);
    float t=uTime;
    float aa=1.35/max(1.,min(uResolution.x,uResolution.y));
    float aspect=uResolution.x/uResolution.y;
    float sunX=mix(.20,.38,smoothstep(.65,1.2,aspect));
    float grain=noise2(pixel*.68);
    vec3 paper=vec3(.925,.815,.665);
    vec3 ink=vec3(.075,.145,.165);
    vec3 copper=vec3(.76,.245,.115);
    vec3 brightCopper=vec3(.91,.49,.245);
    vec3 c=paper;

    // Sun: vermilion disc, concentric cuts and a restrained radial plate grain.
    vec2 sunP=p-vec2(sunX,.49);
    float sunD=length(sunP);
    float sunAngle=atan(sunP.y,sunP.x);
    float disk=1.-smoothstep(.292-aa,.292+aa,sunD);
    vec3 sunBase=copper*(.94+.06*cos(sunAngle*2.));
    float ringPhase=sunD*38.+.13*sin(sunAngle*5.);
    float sunRings=1.-smoothstep(.15,.15+aa*42.,abs(fract(ringPhase)-.5));
    float spokePhase=sunAngle*12.+sunD*7.;
    float sunSpokes=1.-smoothstep(.14,.14+aa*14.,abs(fract(spokePhase)-.5));
    sunBase=mix(sunBase,vec3(.34,.105,.075),sunRings*.13);
    sunBase=mix(sunBase,brightCopper,sunSpokes*.045);
    float solarRim=1.-smoothstep(.002,.002+aa*1.5,abs(sunD-.286));
    c=mix(c,sunBase*(.98+.04*grain),disk);
    c=mix(c,vec3(.38,.13,.085),solarRim*.72);

    // Sky: paper grain, horizontal incisions and two wind-drawn cloud filaments.
    float skyPhase=p.y*30.+.5;
    float skyInk=1.-smoothstep(.035,.035+aa*30.,abs(fract(skyPhase)-.5));
    c=mix(c,ink,.105*skyInk*(1.-disk));
    float cloudA=p.y-(.205+.016*sin(p.x*3.2+t*.035));
    float cloudB=p.y-(.275+.012*sin(p.x*4.7-t*.025));
    float cloudMask=(1.-smoothstep(.55,1.05,abs(p.x-sunX)))*(1.-disk);
    c=mix(c,vec3(.30,.30,.25),ctLine(cloudA,aa*.62)*cloudMask*.24);
    c=mix(c,vec3(.30,.30,.25),ctLine(cloudB,aa*.50)*cloudMask*.16);

    // Seven broad, related wave fronts; their continuous field still reaches the foreground.
    float waterMask=1.-smoothstep(-aa,aa,p.y-ctWave(p.x,8.,t));
    for(int i=0;i<7;i++){
        float band=8.-float(i)*1.32;
        float d=p.y-ctWave(p.x,band,t);
        float layer=1.-smoothstep(-aa,aa,d);
        vec3 shallow=mix(vec3(.19,.34,.32),vec3(.50,.50,.39),band/8.);
        vec3 base=mix(vec3(.035,.105,.125),shallow,band/8.);

        // Parallel burin cuts follow each wave's curvature.
        float density=mix(31.,44.,1.-band/8.);
        float contour=d*density+.12*sin(p.x*10.+band*.7-t*.12);
        float contourLine=1.-smoothstep(.055,.055+aa*35.,abs(fract(contour+.5)-.5));
        base=mix(base,ink,.45*contourLine);

        // Cross-cuts shade the underside of the wave, not the air above its crest.
        float shade=1.-smoothstep(-.19,-.025,d);
        float hatchA=p.x*(14.+band*.52)+d*(23.+band)+band*.37;
        float hatchB=p.x*(10.5+band*.34)-d*(29.+band*.65)-band*.29;
        float cutA=1.-smoothstep(.10,.10+aa*16.,abs(fract(hatchA)-.5));
        float cutB=1.-smoothstep(.12,.12+aa*17.,abs(fract(hatchB)-.5));
        base=mix(base,ink,max(cutA,cutB)*shade*.13);

        // Sparse cream engraving breaks the long crest into moving foam marks.
        float crest=exp(-abs(d)*108.);
        float foamWave=.5+.5*cos(p.x*22.+band*1.7-t*.42);
        float foamDash=foamWave*foamWave;
        float dashPhase=p.x*(25.+band*.4)+band*1.9-t*.16;
        float dash=1.-smoothstep(.17,.17+aa*22.,abs(fract(dashPhase)-.5));
        base=mix(base,paper,crest*(.15+.28*foamDash+.16*dash));
        c=mix(c,base,layer);
    }

    // Reflection follows the sea as a widening chain of short copper dashes.
    float depth=clamp((-p.y-.015)/.94,0.,1.);
    float reflectionX=sunX+.035*sin(p.y*15.+t*.32)+.012*sin(p.y*34.-t*.18);
    float reflectionWidth=mix(.045,.155,depth);
    float reflectionCore=exp(-pow((p.x-reflectionX)/reflectionWidth,2.));
    float glintPhase=p.y*(19.+7.*depth)+.7*sin(p.x*18.+t*.2);
    float glints=1.-smoothstep(.10,.23,abs(fract(glintPhase+.5)-.5));
    float reflectionFade=(1.-smoothstep(.74,1.,depth))*(.82+.18*cos(p.x*12.+p.y*8.));
    float reflection=reflectionCore*glints*reflectionFade*waterMask;
    c=mix(c,mix(copper,brightCopper,.42),reflection*.58);

    float horizon=exp(-abs(p.y)*95.);
    c=mix(c,ink,horizon*.22);
    c*=.965+.065*grain;
    float vignette=1.-.11*smoothstep(1.05,1.85,length(p*vec2(.72,1.)));
    c*=vignette;
    color=vec4(clamp(c,0.,1.),1.);
}
