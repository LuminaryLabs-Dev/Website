float sdRoundBox2(vec2 p,vec2 b,float r){vec2 q=abs(p)-b+vec2(r);return length(max(q,0.))+min(max(q.x,q.y),0.)-r;}

void mainImage(out vec4 color,in vec2 pixel){
    float aspect=uResolution.x/max(1.,uResolution.y);
    float wide=smoothstep(1.0,1.7,aspect);
    float spacing=mix(.31,.43,wide);
    float frameHalf=mix(.88,1.14,wide);
    float verticalScale=mix(.56,1.0,smoothstep(.56,1.0,aspect));
    float aa=2.0/min(uResolution.x,uResolution.y);
    float detail=mix(.62,1.0,uQuality);
    vec2 p=uvp(pixel);
    vec2 w=vec2(p.x,p.y*verticalScale);
    float t=uTime*uBpm/60.0;

    float radius=length(w*vec2(.66,.82));
    float halo=1.0-smoothstep(.25,1.75,radius);
    float grain=sin(w.x*73.0+w.y*41.0)*sin(w.y*59.0-w.x*29.0);
    vec3 c=mix(vec3(.004,.011,.020),vec3(.018,.049,.060),smoothstep(-.9,.95,w.y));
    c+=halo*vec3(.012,.047,.055);
    c+=grain*.0015;
    float orbit=1.0-smoothstep(.004,.018,abs(length(w*vec2(.84,1.0))-.98));
    float orbitBreak=.5+.5*cos(atan(w.y,w.x)*28.0);
    c+=orbit*orbitBreak*vec3(.010,.030,.034);

    float railTopD=sdRoundBox2(vec2(w.x,w.y-.72),vec2(frameHalf,.026),.012);
    float railBottomD=sdRoundBox2(vec2(w.x,w.y+.72),vec2(frameHalf,.026),.012);
    float postD=sdRoundBox2(vec2(abs(w.x)-frameHalf,w.y),vec2(.018,.72),.012);
    float railD=min(min(railTopD,railBottomD),postD);
    float rail=1.0-smoothstep(0.0,aa,railD);
    float railFace=1.0-smoothstep(0.0,aa*1.8,railD+.009);
    c+=rail*vec3(.26,.15,.061);
    c+=railFace*vec3(.060,.041,.020);
    float railTopLight=(1.0-smoothstep(.001,.010,abs(w.y-.743)) + 1.0-smoothstep(.001,.010,abs(w.y+.697)));
    railTopLight*=step(abs(w.x),frameHalf-.014);
    c+=railTopLight*vec3(.43,.29,.14);
    float railBottomShade=(1.0-smoothstep(.001,.012,abs(w.y-.692)) + 1.0-smoothstep(.001,.012,abs(w.y+.748)));
    railBottomShade*=step(abs(w.x),frameHalf);
    c+=railBottomShade*vec3(.028,.018,.009);

    for(int i=0;i<5;i++){
        float x=(float(i)-2.0)*spacing;
        float phase=fract(t*.5+float(i)*.18);
        float fill=.5-.5*cos(phase*2.0*PI);
        vec2 q=w-vec2(x,0.0);
        float flare=smoothstep(.22,.56,abs(q.y));
        float vesselWidth=.084+.012*flare;
        vec2 halfSize=vec2(vesselWidth,.548);
        float vesselD=sdRoundBox2(q,halfSize,.026);
        float innerD=sdRoundBox2(q,halfSize-vec2(.010,.010),.021);
        float inside=1.0-smoothstep(-aa,aa,innerD);
        float glass=1.0-smoothstep(-aa,aa,vesselD);

        float level=mix(-.475,.465,fill);
        float wave=sin(q.x*42.0+t*1.8+phase*6.28318);
        float surface=level+.0055*wave+.0020*sin(q.x*107.0-t*1.3);
        float liquid=inside*(1.0-smoothstep(surface-aa,surface+aa,q.y));
        float depth=sat((surface-q.y)/1.02);
        float caustic=.5+.5*sin(q.y*15.0+q.x*24.0+t*1.05+phase*2.0);
        vec3 water=mix(vec3(.026,.15,.18),vec3(.065,.48,.52),depth);
        water+=detail*caustic*.018*vec3(.70,1.0,.95);
        c=mix(c,vec3(.014,.041,.050),glass*.66);
        c=mix(c,water,liquid*.98);

        float edge=1.0-smoothstep(.001,.014,abs(vesselD));
        float innerEdge=1.0-smoothstep(.001,.012,abs(innerD));
        float leftShift=.064+.005*sin(q.y*7.0+t*.28);
        float leftReflection=(1.0-smoothstep(.004,.018,abs(q.x+leftShift)))*inside;
        float rightReflection=(1.0-smoothstep(.003,.013,abs(q.x-.066)))*inside;
        c+=edge*vec3(.20,.48,.51)*.52;
        c+=innerEdge*vec3(.035,.10,.12)*.22;
        c+=leftReflection*vec3(.27,.66,.67)*.27;
        c+=rightReflection*vec3(.48,.73,.68)*.19;

        float rim=(1.0-smoothstep(.001,.008,abs(q.y-surface)))*inside;
        float rimShade=(1.0-smoothstep(.002,.016,abs(q.y-surface-.014)))*liquid;
        float waterSheen=(1.0-smoothstep(.002,.018,abs(q.y-surface-.026)))*liquid;
        c+=rim*vec3(.34,.91,.90)*.72;
        c-=rimShade*vec3(.009,.022,.023);
        c+=waterSheen*vec3(.05,.18,.19)*.35;

        float tickCoord=(q.y+.45)/.1125;
        float tickIndex=floor(tickCoord+.5);
        float tickDistance=abs(fract(tickCoord+.5)-.5)*.1125;
        float major=1.0-step(.5,mod(tickIndex,4.0));
        float tickLength=mix(.022,.045,major);
        float tick=(1.0-smoothstep(aa,aa*2.0,tickDistance))*step(-.46,q.y)*step(q.y,.46);
        tick*=smoothstep(vesselWidth+.002,vesselWidth+.009,q.x);
        tick*=1.0-smoothstep(vesselWidth+.002+tickLength,vesselWidth+.010+tickLength,q.x);
        c+=tick*vec3(.68,.49,.23)*.74;

        float collarTop=1.0-smoothstep(aa,aa*2.0,sdRoundBox2(q-vec2(0.,.548),vec2(.105,.020),.008));
        float collarBottom=1.0-smoothstep(aa,aa*2.0,sdRoundBox2(q-vec2(0.,-.548),vec2(.105,.020),.008));
        float collar=max(collarTop,collarBottom);
        c+=collar*vec3(.39,.23,.092);
        c+=collar*(1.0-smoothstep(.001,.008,abs(q.y-(q.y>.0?.560:-.536))))*vec3(.35,.24,.11);

        float dropPhase=fract(t*1.05+float(i)*.18);
        float fall=smoothstep(.06,.88,dropPhase);
        float dropY=mix(.475,surface+.024,fall);
        float dropFade=smoothstep(.02,.13,dropPhase)*(1.0-smoothstep(.82,.98,dropPhase));
        vec2 dp=q-vec2(0.,dropY);
        float dropBody=length(vec2(dp.x,dp.y*1.55-.004))-.0125;
        float dropTail=length(vec2(dp.x*.70,(dp.y-.014)*.78))-.006;
        float droplet=max(1.0-smoothstep(-aa,aa,dropBody),.55*(1.0-smoothstep(-aa,aa,dropTail)))*dropFade;
        c+=droplet*vec3(.34,.84,.95);
        float stream=(1.0-smoothstep(.003,.012,abs(q.x)))*step(dropY+.018,q.y)*step(q.y,.48)*dropFade*.065;
        c+=stream*vec3(.18,.48,.54);

        float impactAge=clamp((dropPhase-.78)/.22,0.0,1.0);
        float impactGate=smoothstep(.78,.84,dropPhase)*(1.0-smoothstep(.95,.995,dropPhase));
        float rippleRadius=.008+impactAge*.066;
        float rippleBand=1.0-smoothstep(aa,aa*2.0,abs(abs(q.x)-rippleRadius));
        float ripple=rippleBand*(1.0-smoothstep(.002,.016,abs(q.y-surface)))*impactGate*inside;
        c+=ripple*vec3(.09,.32,.33)*.8;

        float pulse=1.0-smoothstep(.0,.42,phase);
        vec2 node=q-vec2(0.,.635);
        float nodeR=length(node);
        float nodeRing=1.0-smoothstep(aa,aa*2.0,abs(nodeR-.027));
        float nodeCore=1.0-smoothstep(.010,.016,nodeR);
        c+=nodeRing*vec3(.53,.32,.13)*.95;
        c+=nodeCore*mix(vec3(.20,.11,.05),vec3(.20,.76,.79),pulse*.82);
        c+=nodeCore*pulse*vec3(.12,.44,.50);
    }

    vec2 dial=w-vec2(0.,.865);
    float dialR=length(dial);
    float dialOuter=1.0-smoothstep(aa,aa*2.0,abs(dialR-.064));
    float dialInner=1.0-smoothstep(aa,aa*2.0,abs(dialR-.052));
    float dialAngle=atan(dial.y,dial.x);
    float dialTickPhase=abs(fract(dialAngle/(2.0*PI)*12.0+.5)-.5);
    float dialTicks=(1.0-smoothstep(.035,.15,dialTickPhase))*step(.044,dialR)*step(dialR,.053);
    float needle=1.0-smoothstep(aa,aa*2.0,seg(dial,vec2(0.),vec2(cos(t*PI*.5),sin(t*PI*.5))*.043));
    c+=dialOuter*vec3(.53,.32,.13);
    c+=dialInner*vec3(.12,.19,.19)*.55;
    c+=dialTicks*vec3(.77,.53,.24)*.9;
    c+=needle*vec3(.26,.86,.86);
    c+=(1.0-smoothstep(.007,.013,dialR))*vec3(.72,.48,.20);

    float baseGlow=(1.0-smoothstep(.005,.08,abs(w.y+.79)))*(1.0-smoothstep(.2,1.4,abs(w.x)));
    c+=baseGlow*vec3(.07,.17,.17);
    c=c/(1.0+c*.34);
    color=vec4(clamp(c,0.0,1.0),1.0);
}