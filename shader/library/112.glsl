// Knotwork Ledger — Super Shader: interlaced lemniscate knots, three-ply silk and a closed folio cycle.
vec3 ledgerYarn(float h,float cell){
    float band=mod(cell,4.);
    vec3 a=vec3(.67,.245,.088);   // fired copper
    vec3 b=vec3(.075,.405,.355);  // deep jade
    vec3 c=vec3(.47,.445,.292);   // sage silk
    vec3 d=vec3(.73,.485,.215);   // antique gold
    vec3 base=band<1.?a:(band<2.?b:(band<3.?c:d));
    return mix(base,base*vec3(1.08,1.03,.92),.12*h);
}
float ledgerLine(float d,float r,float aa){return 1.-smoothstep(r,r+aa,d);}
float figureEightDistance(vec2 k){
    float f=k.y*k.y-.72*k.x*k.x*(1.-k.x*k.x);
    vec2 g=vec2(-1.44*k.x*(1.-2.*k.x*k.x),2.*k.y);
    return abs(f)/max(length(g),.12);
}
void mainImage(out vec4 color,in vec2 pixel){
    vec2 uv=pixel/uResolution;
    float aspect=uResolution.x/uResolution.y;
    vec2 p=vec2((uv.x-.5)*2.*aspect,uv.y*2.-1.);
    float aa=1.5/min(uResolution.x,uResolution.y);
    float cycle=6.2831853*fract(uTime/48.);

    // Warm, low-contrast bookcloth keeps the cords as the unmistakable subject.
    float quality=clamp(uQuality,0.,1.);
    float baseGrain=noise2(p*4.2);
    float fineGrain=noise2(pixel*.11);
    float grain=mix(baseGrain,.5*baseGrain+.5*fineGrain,quality);
    float vignette=1.-.19*smoothstep(.30,1.42,length(vec2(p.x/aspect,p.y*.82)));
    vec3 bg=vec3(.041,.029,.021)*( .88+.25*grain );
    bg+=vec3(.024,.014,.008)*smoothstep(-.62,.92,p.y);
    bg+=vec3(.009,.007,.004)*sin(p.y*42.+grain*2.)*.18;
    bg*=vignette;
    // Very faint ruled lines make the field read as a working ledger without competing with the cords.
    float rowPhase=fract((.625-p.y)/.355);
    float rowRule=1.-smoothstep(.008,.018,min(rowPhase,1.-rowPhase));
    bg+=vec3(.006,.0038,.0018)*rowRule*vignette;
    float paperWarp=sin(p.x*112.+2.1*sin(p.y*5.4))*sin(p.y*38.+p.x*2.7);
    bg+=vec3(.0030,.0020,.0010)*paperWarp*vignette;
    vec3 c=bg;

    // Correctly inset page frame, with a subtle inner rule and corner pins.
    float frameX=ledgerLine(abs(abs(p.x)-aspect*.94),.0021,aa);
    float frameTop=ledgerLine(abs(p.y-.895),.0021,aa);
    float frameBottom=ledgerLine(abs(p.y+.895),.0021,aa);
    float innerTop=ledgerLine(abs(p.y-.858),.0010,aa);
    float innerBottom=ledgerLine(abs(p.y+.858),.0010,aa);
    c=mix(c,vec3(.38,.255,.135),max(frameX,max(frameTop,frameBottom))*.62);
    c=mix(c,vec3(.22,.145,.078),max(innerTop,innerBottom)*.48);
    float corner=ledgerLine(length(vec2(abs(p.x)-aspect*.94,abs(p.y)-.895)),.008,aa);
    c=mix(c,vec3(.76,.54,.29),corner*.78);

    // The original loom rail remains, refined as a dark walnut-and-brass header.
    float rail=ledgerLine(abs(p.y-.758),.055,aa);
    float railEdge=max(ledgerLine(abs(p.y-.813),.0028,aa),ledgerLine(abs(p.y-.703),.0022,aa));
    float railGrain=.82+.18*sin(p.x*88.+grain*2.4);
    vec3 railColor=vec3(.235,.128,.061)*railGrain+vec3(.052,.028,.011);
    c=mix(c,railColor,rail);
    c=mix(c,vec3(.78,.535,.265),railEdge*.82);
    float railInlay=ledgerLine(abs(p.y-.758),.0013,aa)*(.55+.45*sin(p.x*64.));
    c=mix(c,vec3(.095,.064,.036),railInlay*.55);

    // Keep the original repeating strand field while fitting its count to the viewport.
    float count=floor(mix(7.,15.,smoothstep(.62,1.78,aspect))+.5);
    float cell=floor(uv.x*count);
    float h=h2(vec2(cell,4.17));
    float phase=6.2831853*h;
    float spacing=2.*aspect*.84/count;
    float radius=min(.020,spacing*.10);
    float sway=.024*sin(p.y*2.55+cycle+phase)+.008*sin(p.y*6.4-2.*cycle+phase*1.65);
    float qx=(uv.x-(cell+.5)/count)*2.*aspect*.84-sway;
    float end=-.53-.29*h;
    float ropeRange=smoothstep(end-.016,end+.009,p.y)*(1.-smoothstep(.685,.704,p.y));
    float body=ledgerLine(abs(qx),radius,aa)*ropeRange;
    // Keep expensive shadow and fiber detail inside the narrow cord envelope.
    if(ropeRange>0. && abs(qx)<radius*4.8){
        float castX=(qx+radius*1.55)/(radius*2.5);
        float castShadow=exp(-castX*castX);
        float contactShadow=ledgerLine(abs(qx-radius*1.28),radius*1.42,aa*2.);
        c*=1.-castShadow*.24-contactShadow*.48;
    }
    vec3 yarn=ledgerYarn(h,cell);
    float twist=p.y*58.+phase+cycle*2.;

    // Rounded fiber substrate and three helical plies share one strand-local branch.
    if(body>0.){
        float nx=clamp(qx/radius,-1.,1.);
        float nz=sqrt(max(0.,1.-nx*nx));
        float diffuse=.40+.36*nz+.14*max(0.,-nx);
        float coreHighlight=pow(max(0.,1.-abs(nx+.34)),16.)*.28;
        float fiberWave=.5+.5*sin(p.y*184.+qx*34.+1.8*sin(p.y*17.+phase));
        float fiberSpec=0.;
        if(quality>.5){
            vec3 fiberNormal=normalize(vec3(nx*.72,.14*sin(twist),nz));
            vec3 fiberLight=normalize(vec3(-.42,.58,.70));
            vec3 fiberHalf=normalize(fiberLight+vec3(0.,0.,1.));
            fiberSpec=pow(max(0.,dot(fiberNormal,fiberHalf)),22.)*.18;
        }
        float fiberSheen=quality>.5?pow(max(0.,1.-abs(nx+.28)),12.)*.08:0.;
        vec3 substrate=yarn*diffuse*(.94+.06*fiberWave)+(coreHighlight+fiberSpec+fiberSheen)*vec3(.92,.68,.39);
        c=mix(c,substrate,body);
        int plyCount=uQuality<.5?2:3;
        for(int i=0;i<3;i++){
            if(i>=plyCount)break;
            float fi=float(i);
            float ph=twist+fi*2.0943951;
            float center=sin(ph)*radius*.31;
            float d=abs(qx-center);
            float strand=ledgerLine(d,radius*.34,aa*.72)*body;
            float side=clamp((qx-center)/(radius*.34),-1.,1.);
            float strandLight=.60+.27*sqrt(max(0.,1.-side*side))+.18*max(0.,-side);
            float filament=.96+.04*quality*sin(p.y*156.+qx*92.+ph*1.2);
            float plyGlint=quality>.5?pow(max(0.,1.-abs(side+.34)),14.)*.11:0.;
            vec3 strandColor=yarn*strandLight*filament+vec3(.15,.095,.041)*pow(max(0.,1.-abs(side+.35)),10.)+vec3(.62,.40,.19)*plyGlint;
            c=mix(c,strandColor,strand);
            float groove=ledgerLine(abs(qx-center-radius*.39),.0013,aa*.55)*body;
            c*=1.-groove*.20;
        }
    }

    if(ropeRange>0. && abs(qx)<radius*4.8){
        // A softly swollen core gives the crossing a real raised knot body beneath its loops.
        float coreIndex=floor((.625-p.y)/.355);
        float coreY=.625-coreIndex*.355+.020*sin(phase*1.3+coreIndex*1.7+cycle)+.005*sin(coreIndex*2.3+phase*.7);
        float coreKy=p.y-coreY;
        float coreInfluence=exp(-pow(coreKy/.052,2.));
        float coreRadius=radius*(1.+.62*coreInfluence);
        float coreMask=ledgerLine(abs(qx),coreRadius,aa)*ropeRange;
        float coreSide=clamp(qx/coreRadius,-1.,1.);
        float coreDepth=sqrt(max(0.,1.-coreSide*coreSide));
        float coreLight=.48+.37*coreDepth+.12*max(0.,-coreSide);
        float coreRidge=exp(-pow((abs(coreKy)-.026)/.007,2.));
        float coreGroove=exp(-pow(coreKy/.007,2.));
        vec3 coreColor=yarn*(coreLight+.10*coreRidge-.08*coreGroove);
        coreColor+=vec3(.11,.072,.030)*pow(max(0.,1.-abs(coreSide+.3)),12.);
        c=mix(c,coreColor,coreMask);

        // A true lemniscate-like figure-eight is drawn outside the core cord silhouette.
        // Evaluate the full knot envelope independently of the narrower core cord silhouette.
        float knotIndex=floor((.625-p.y)/.355);
        float knotY=.625-knotIndex*.355+.020*sin(phase*1.3+knotIndex*1.7+cycle)+.005*sin(knotIndex*2.3+phase*.7);
        float knotScale=1.+.07*sin(phase+knotIndex*1.1);
        float knotWidth=radius*3.9*knotScale;
        float knotHeight=.105*knotScale;
        vec2 k=vec2(qx/knotWidth,(p.y-knotY)/knotHeight);
        float kd=figureEightDistance(k);
        float aaK=aa/min(knotWidth,knotHeight);
        float knotMask=ledgerLine(kd,.102,aaK*.68)*ropeRange;
        vec2 shiftedK=k-vec2(-.12,.11);
        float shadowD=figureEightDistance(shiftedK);
        float knotShadow=ledgerLine(shadowD,.12,aaK*1.4)*ropeRange;
        c*=1.-knotShadow*.48;

        // Estimate the local ribbon normal from the implicit curve for a raised, satin-lit surface.
        float gx=-1.44*k.x*(1.-2.*k.x*k.x);
        float gy=2.*k.y;
        vec2 n=normalize(vec2(gx,gy)+vec2(.0001));
        vec2 lightDir=normalize(vec2(-.62,.78));
        float facing=max(0.,dot(n,lightDir));
        float edgeFacing=pow(max(0.,dot(n,normalize(vec2(-.9,.25)))),10.);
        float satin=.55+.34*facing+.19*pow(facing,8.)+edgeFacing*.14;
        float ridgeD=(kd-.074)/.022;
        float knotRidge=exp(-ridgeD*ridgeD);
        float knotFiber=.5+.5*sin(k.x*86.+k.y*19.+twist*.65);
        float hand=mod(cell,2.)*2.-1.;
        // The two diagonal branches are classified independently at the crossing.
        float branch= k.x*k.y*hand;
        float overUnder=smoothstep(-.012,.012,branch);
        vec3 knotColor=yarn*satin*(1.10+.10*sin(twist+2.))*(.97+.03*knotFiber);
        knotColor+=vec3(.12,.078,.032)*edgeFacing+vec3(.13,.082,.036)*knotRidge;
        // Darken the underpass, then lay a narrow bright bridge over the crossing.
        float crossing=exp(-dot(k,k)*12.);
        float underpass=crossing*(1.-overUnder);
        knotMask*=1.-underpass*.94;
        knotColor*=.96+.07*sin(k.x*34.+k.y*13.+twist);
        c*=1.-underpass*.34;
        c=mix(c,knotColor,knotMask);
        float overSlope=hand*.85;
        float bridgeD=abs(k.y-overSlope*k.x)*inversesqrt(1.+overSlope*overSlope);
        float bridge=ledgerLine(bridgeD,.020,aaK*.72)*crossing*ropeRange;
        c=mix(c,yarn*1.52+vec3(.18,.115,.050),bridge*(.66+.12*quality));
        float cinch=ledgerLine(abs(k.y),.040,aaK*.66)*ledgerLine(abs(k.x),.17,.065)*ropeRange;
        c*=1.-cinch*.24;

    }

    if(abs(qx)<radius*2.8 && p.y>.64){
        // Small polished brass eyelets preserve the loom's original attachment cue.
        float anchorY=.688;
        float anchorR=length(vec2(qx*1.10,p.y-anchorY));
        float eyelet=ledgerLine(abs(anchorR-.020),.0024,aa);
        float eyeletCore=ledgerLine(anchorR,.009,aa);
        c=mix(c,vec3(.72,.49,.22),eyelet*.96);
        c=mix(c,vec3(.042,.031,.022),eyeletCore*.78);
        float anchorShine=ledgerLine(length(vec2(qx+.006,p.y-(anchorY+.006))),.0018,aa);
        c=mix(c,vec3(.98,.76,.40),anchorShine*.88);
    }
    if(abs(qx)<radius*2.8 && abs(p.y-end)<.028){
        // A short rounded end cap gives each suspended cord a finished termination.
        float tip=ledgerLine(length(vec2(qx,p.y-end)),radius*.82,aa);
        c=mix(c,yarn*1.18,tip*.82);
        float tipSpec=ledgerLine(length(vec2(qx+radius*.22,p.y-(end+.004))),radius*.18,aa);
        c=mix(c,vec3(.96,.69,.36),tipSpec*.52);
    }

    // Restrained indexing marks sit inside the rail rather than competing with the weave.
    float tickX=abs(fract(uv.x*count)-.5);
    float tick=ledgerLine(tickX,.018,.012)*ledgerLine(abs(p.y-.833),.004,aa);
    c=mix(c,vec3(.82,.59,.31),tick*.52);
    color=vec4(clamp(c,0.,1.),1.);
}
