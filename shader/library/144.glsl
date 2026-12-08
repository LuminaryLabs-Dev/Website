void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=uvp(pixel);
    float aspect=uResolution.x/max(1.0,uResolution.y);
    float wide=smoothstep(1.0,1.75,aspect);
    float xScale=mix(1.0,1.42,wide);
    float yScale=mix(1.22,1.0,wide);
    vec2 q=vec2(p.x/xScale,p.y/yScale);
    float t=uTime;

    float warpA=noise2(vec2(q.x*2.15+t*.009,q.y*2.1-t*.012));
    float warpB=noise2(vec2(q.x*6.0-q.y*.48,q.y*5.0+t*.006));
    float taper=1.0-.018*(abs(q.y)/.80)*(abs(q.y)/.80);
    float edgeWave=.006*sin(q.y*4.65+t*.016)+.0025*sin(q.y*12.8+.75);
    float x=q.x/taper+edgeWave;
    vec2 local=vec2(x,q.y);
    vec2 box=abs(local)-vec2(.372,.795)+.052;
    float sdf=length(max(box,0.0))+min(max(box.x,box.y),0.0)-.052;
    float aa=max(fwidth(sdf),1.0/min(uResolution.x,uResolution.y));
    float mask=1.0-smoothstep(-aa,aa,sdf);

    float depth=sat((q.y+.795)/1.59);
    float layerY=q.y
        +.045*sin(x*4.35+q.y*2.05+t*.012)
        +.015*sin(x*12.1-q.y*3.1+.55)
        +.006*(warpA-.5)
        +.003*(warpB-.5);
    float phase=layerY*35.5
        +.96*sin(x*4.45+layerY*3.0)
        +.34*sin(x*9.8-layerY*1.6)
        +.38*(warpB-.5);
    float band=.5+.5*sin(phase);
    float fine=.5+.5*sin(layerY*116.0+1.65*warpB);
    float darkLamina=pow(max(0.0,1.0-abs(sin(phase*.5))),18.0);
    float paleLamina=pow(max(0.0,1.0-abs(sin(phase*.5+1.23))),20.0);
    float deepVein=pow(max(0.0,1.0-abs(sin(phase*.245+.72*warpA))),14.0);

    vec3 deep=vec3(.012,.036,.061);
    vec3 mid=vec3(.045,.155,.215);
    vec3 glacial=vec3(.19,.39,.47);
    vec3 frost=vec3(.34,.58,.68);
    vec3 ice=mix(deep,mid,pow(band,1.10));
    ice=mix(ice,glacial,.14*depth+.055*fine);
    ice+=vec3(.070,.175,.225)*fine*.20;
    ice-=vec3(.023,.062,.082)*darkLamina*.68;
    ice+=vec3(.105,.225,.275)*paleLamina*.20;
    ice+=vec3(.055,.145,.185)*deepVein*.14;
    float interior=smoothstep(0.0,.145,-sdf);
    float sideShade=smoothstep(.16,.365,abs(x));
    float verticalShade=mix(.84,1.12,smoothstep(-.70,.58,q.y));
    float centralTransmission=exp(-((x+.015)*2.1)*((x+.015)*2.1));
    ice*=mix(.78,1.0,interior)*mix(1.0,.84,sideShade)*verticalShade;
    ice+=vec3(.022,.060,.085)*centralTransmission*.22;

    vec2 largeGrid=vec2(x*12.0,q.y*16.0);
    vec2 largeCell=floor(largeGrid);
    float largeSeed=h2(largeCell+19.7);
    float largeOn=step(.59,largeSeed);
    vec2 largeJitter=vec2(h2(largeCell+3.1),h2(largeCell+8.4));
    float largeOval=mix(.76,1.22,h2(largeCell+12.9));
    vec2 largeCenter=largeCell+vec2(.24+.52*largeJitter.x,.24+.52*largeJitter.y);
    vec2 largeD=(largeGrid-largeCenter)*vec2(1.0,largeOval);
    float largeR=mix(.045,.17,largeSeed*largeSeed);
    float largeDist=length(largeD);
    float largeLens=exp(-dot(largeD,largeD)/(largeR*largeR*.56))*largeOn;
    float largeRim=exp(-abs(largeDist-largeR)*30.0)*largeOn;
    vec2 largeGlintD=largeD-vec2(-largeR*.31,largeR*.29);
    float largeGlint=exp(-dot(largeGlintD,largeGlintD)/(largeR*largeR*.038))*step(.76,largeSeed);

    float bubbleLens=largeLens*.72;
    float bubbleRim=largeRim;
    float bubbleGlint=largeGlint;
    if(uQuality>.5){
        vec2 smallGrid=vec2(x*24.0,q.y*31.0);
        vec2 smallCell=floor(smallGrid);
        float smallSeed=h2(smallCell+47.3);
        float smallOn=step(.76,smallSeed);
        vec2 smallJitter=vec2(h2(smallCell+1.7),h2(smallCell+6.2));
        vec2 smallCenter=smallCell+vec2(.29+.42*smallJitter.x,.29+.42*smallJitter.y);
        vec2 smallD=(smallGrid-smallCenter)*vec2(1.0,.88);
        float smallR=mix(.025,.09,smallSeed*smallSeed);
        float smallDist=length(smallD);
        float smallLens=exp(-dot(smallD,smallD)/(smallR*smallR*.58))*smallOn;
        float smallRim=exp(-abs(smallDist-smallR)*35.0)*smallOn;
        bubbleLens+=smallLens*.30;
        bubbleRim+=smallRim*.48;
    }
    ice-=vec3(.022,.058,.078)*bubbleLens*.26;
    ice+=vec3(.105,.27,.36)*bubbleRim*.64;
    ice+=vec3(.48,.78,.92)*bubbleGlint*.82;

    if(uQuality>.5){
        vec2 grainUV=local*vec2(76.0,102.0);
        vec2 grainF=fract(grainUV)-.5;
        float grainHash=h2(floor(grainUV)+43.2);
        float dust=step(.991,grainHash)*exp(-dot(grainF,grainF)*138.0);
        ice+=vec3(.19,.38,.49)*dust*(.55+.45*depth)*.34;
    }

    float crackPath=x-(.128*sin(q.y*2.5+.38)+.023*sin(q.y*10.2+1.0));
    float mainCrack=exp(-abs(crackPath)*180.0)*smoothstep(.62,.79,warpB);
    float branch=exp(-seg(local,vec2(-.23,.31),vec2(-.115,.145))*250.0);
    float fractures=clamp(mainCrack+branch*.20,0.0,1.0);
    ice-=vec3(.028,.078,.106)*fractures*.48;
    ice+=vec3(.062,.18,.235)*fractures*.24;

    float sweepX=.34*sin(t*.205);
    float sweepD=x-sweepX+.052*q.y;
    float sweepV=sweepD*5.8;
    float sweep=exp(-sweepV*sweepV);
    float sweepEdgeV=sweepD*21.0;
    float sweepEdge=exp(-sweepEdgeV*sweepEdgeV);
    float causticY=.16*sin(x*2.95+t*.074)+.12;
    float causticV=(q.y-causticY)*26.0;
    float caustic=exp(-causticV*causticV)*smoothstep(.32,.72,warpA);
    float subsurface=exp(-abs(sweepD)*3.0)*smoothstep(.22,.72,band);
    ice+=sweep*vec3(.082,.245,.35)*(.34+.66*band);
    ice+=sweepEdge*vec3(.038,.13,.195)*(.35+.65*depth);
    ice+=caustic*vec3(.020,.068,.098);
    ice+=subsurface*vec3(.012,.040,.061)*.45;

    float capBand=exp(-abs(abs(q.y)-.775)*78.0)*mask;
    ice+=capBand*vec3(.065,.16,.205)*.32;

    vec3 bg=vec3(.0012,.0035,.009);
    float halo=exp(-dot(p*vec2(.78,.92),p*vec2(.78,.92))*1.52);
    bg+=vec3(.008,.026,.047)*halo;
    bg+=vec3(.004,.018,.032)*exp(-dot(p*vec2(1.0,.72),p*vec2(1.0,.72))*3.1);
    float vignette=1.0-.16*smoothstep(.55,1.75,length(p*vec2(.74,.84)));
    bg*=vignette;
    vec3 c=mix(bg,ice,mask);

    vec2 grad=normalize(vec2(dFdx(sdf),dFdy(sdf))+vec2(.00001));
    float rim=exp(-abs(sdf+.006)*106.0);
    float outerHalo=exp(-max(sdf,0.0)*25.0)*step(0.0,sdf);
    float bevelV=(sdf+.043)/.024;
    float bevel=exp(-bevelV*bevelV);
    float edgeLight=.40+.60*max(dot(grad,normalize(vec2(-.68,.73))),0.0);
    c+=rim*vec3(.16,.43,.56)*(.42+.46*edgeLight);
    c+=outerHalo*vec3(.014,.058,.095)*.58;
    c-=bevel*vec3(.012,.039,.057)*.44;

    float rulerX=.425;
    float scaleLine=exp(-abs(q.x-rulerX)*185.0)*step(abs(q.y),.80);
    float majorDist=abs(fract((q.y+.80)/.20+.5)-.5)*.20;
    float minorDist=abs(fract((q.y+.80)/.10+.5)-.5)*.10;
    float major=1.0-smoothstep(.0028,.0058,majorDist);
    float minor=(1.0-smoothstep(.0022,.0045,minorDist))*(1.0-major);
    float inScale=step(abs(q.y),.80);
    float majorTicks=major*step(rulerX+.006,q.x)*step(q.x,.515)*inScale;
    float minorTicks=minor*step(rulerX+.006,q.x)*step(q.x,.472)*inScale;
    float indexMark=exp(-((q.y-.42)*85.0)*((q.y-.42)*85.0))*step(rulerX+.006,q.x)*step(q.x,.48);
    c+=vec3(.105,.30,.40)*(scaleLine*.44+majorTicks*.74+minorTicks*.36);
    c+=vec3(.26,.56,.70)*indexMark*.52;

    color=vec4(clamp(c,0.0,1.0),1.0);
}