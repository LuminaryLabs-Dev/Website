// Hyperbolic Rosette — Pass 3: qualified Poincare geodesics, jeweled enamel, and restrained kinetic light.
float hrAA(float d,float width){
    float aa=max(fwidth(d),.00055);
    return 1.-smoothstep(width-aa,width+aa,d);
}
void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=uvp(pixel)/1.035;
    float r=length(p);
    float t=uTime;
    vec3 bg=vec3(.0035,.006,.016)+vec3(.012,.022,.050)*exp(-r*1.8);

    vec2 starCell=floor(p*46.);
    vec2 starLocal=fract(p*46.)-.5;
    float starSeed=h2(starCell);
    float star=step(.990,starSeed)*exp(-dot(starLocal,starLocal)*240.);
    bg+=vec3(.22,.34,.54)*star*.66;

    vec3 col=bg;
    if(r<.978){
        vec2 z=rot(t*.038)*p;
        float circleDistance=10.;
        float radialDistance=10.;
        float conformal=1.;
        float parity=0.;
        float depth=0.;
        const float center=2.01;
        const float geoRadius=sqrt(center*center-1.);
        const float sectorAngle=PI/7.;
        float sectorSin=sin(sectorAngle);
        float sectorCos=cos(sectorAngle);

        for(int i=0;i<22;i++){
            float a=atan(z.y,z.x+1e-8);
            float sector=floor((a+sectorAngle)/(2.*sectorAngle));
            z=rot(-sector*2.*sectorAngle)*z;

            float yabs=abs(z.y);
            float wedge=min(yabs,abs(z.x*sectorSin-yabs*sectorCos));
            radialDistance=min(radialDistance,wedge/max(conformal,.00001));
            z.y=yabs;

            vec2 v=z-vec2(center,0.);
            float l=length(v);
            circleDistance=min(circleDistance,abs(l-geoRadius)/max(conformal,.00001));
            if(l>=geoRadius)break;

            float f=geoRadius*geoRadius/max(dot(v,v),.00001);
            z=vec2(center,0.)+v*f;
            conformal=min(conformal*f,100000.);
            parity=1.-parity;
            depth+=1.;
        }

        float localR=length(z);
        float localA=atan(z.y,z.x+1e-8);
        float phase=7.*localA+t*.11+depth*.035;
        float petalR=.139+.050*cos(phase)+.013*cos(2.*phase-.62);
        float innerPetalR=.054+.016*cos(phase+1.08);
        float outerPetalR=.254+.010*cos(14.*localA-t*.024);
        float petalD=abs(localR-petalR);
        float innerD=abs(localR-innerPetalR);
        float outerD=abs(localR-outerPetalR);

        vec3 teal=vec3(.030,.235,.255);
        vec3 garnet=vec3(.415,.118,.112);
        vec3 lapis=vec3(.065,.135,.255);
        float depthTone=.5+.5*cos(depth*1.28+parity*PI);
        vec3 enamel=mix(teal,garnet,parity);
        enamel=mix(enamel,lapis,.085+.055*depthTone);

        float localShade=smoothstep(.025,.43,localR);
        float dome=1.-.14*localShade;
        float directional=.93+.07*cos(localA*14.-t*.035+depth*.16);
        float grain=noise2(z*28.+vec2(depth*.13,parity*1.7));
        float enamelLuster=.94+.14*grain;
        col=enamel*dome*directional*enamelLuster;
        col+=vec3(.025,.048,.047)*exp(-localR*8.);

        float petalLine=hrAA(petalD,.00155);
        float innerLine=hrAA(innerD,.00115);
        float outerLine=hrAA(outerD,.00105);
        float petalGlow=exp(-petalD*52.);
        float innerGlow=exp(-innerD*68.);
        float circleLine=hrAA(circleDistance,.00145);
        float radialLine=hrAA(radialDistance,.00085);
        float circleGlow=exp(-circleDistance*38.);
        float radialGlow=exp(-radialDistance*28.);
        float seamPulse=.58+.42*sin(t*.56+localA*14.+depth*.29);

        float ringA=hrAA(abs(localR-.211),.0010);
        float ringB=hrAA(abs(localR-.286),.00085);
        float ringC=hrAA(abs(localR-.079),.00075);
        float coreRing=hrAA(abs(localR-.034),.00075);
        float centralRays=hrAA(abs(sin(14.*localA))*max(localR,.012),.00105)
                         *(1.-smoothstep(.105,.165,localR));
        float hRadius=log((1.+min(r,.996))/max(.004,1.-min(r,.996)));
        float orbitPhase=fract(hRadius*1.22-t*.028);
        float hyperRing=hrAA(abs(orbitPhase-.5),.024);
        float orbitPulse=.5+.5*sin(t*.50-hRadius*1.55);

        col+=vec3(.095,.225,.21)*petalGlow*.16;
        float lacquerSheen=pow(max(0.,.5+.5*cos(phase+depth*.11-t*.13)),9.)*(1.-smoothstep(.13,.32,localR));
        col+=vec3(.075,.12,.14)*lacquerSheen*.24;
        float tileSpec=pow(max(0.,.5+.5*cos(phase+depth*.2+t*.17)),12.)*exp(-abs(localR-.18)*10.);
        col+=vec3(.10,.16,.17)*tileSpec*.12;
        col+=vec3(.075,.17,.20)*innerGlow*.10;
        col=mix(col,vec3(.97,.77,.46),petalLine*.96);
        col=mix(col,vec3(.88,.59,.33),innerLine*.82);
        col=mix(col,vec3(.90,.67,.39),outerLine*.78);
        col=mix(col,vec3(.78,.55,.31),ringA*.38+ringB*.29+ringC*.22+coreRing*.30);
        col=mix(col,vec3(.92,.75,.48),centralRays*.30);
        col=mix(col,vec3(.98,.81,.53),circleLine*.92);
        col+=vec3(.13,.085,.035)*circleGlow*seamPulse*.68;
        col=mix(col,vec3(.71,.48,.27),radialLine*.22);
        col+=vec3(.055,.09,.12)*radialGlow*seamPulse*.24;
        col+=vec3(.035,.10,.15)*hyperRing*(.12+.10*orbitPulse);
        float sparkle=pow(max(0.,cos(localA*14.+t*.35+depth*.1)),18.)*exp(-abs(localR-.25)*90.);
        col+=vec3(1.0,.82,.53)*sparkle*.12;

        float beadRing=exp(-abs(localR-.294)*115.);
        float beadPattern=pow(max(0.,cos(localA*14.)),16.);
        col+=vec3(.96,.72,.40)*beadRing*beadPattern*.20;
        float jewel=exp(-localR*82.);
        float jewelPulse=.86+.14*sin(t*.58+depth*.24);
        col=mix(col,vec3(1.0,.82,.53),jewel*jewelPulse*.76);
        vec2 edgeGradient=vec2(dFdx(circleDistance),dFdy(circleDistance));
        float edgeFacing=.5+.5*dot(normalize(edgeGradient+vec2(.000001)),normalize(vec2(-.6,.8)));
        float bevelShadow=exp(-circleDistance*34.)*(1.-smoothstep(.05,.55,edgeFacing));
        float bevelHighlight=exp(-circleDistance*70.)*smoothstep(.45,.95,edgeFacing);
        col*=1.-.13*bevelShadow;
        col+=vec3(.22,.14,.065)*bevelHighlight*.24;
        float bevel=exp(-circleDistance*23.);
        col+=vec3(.032,.072,.085)*bevel*(.18+.10*seamPulse);
        col*=1.-.12*smoothstep(.70,.97,r);
        col*=.96+.04*sin(t*.24+hRadius*1.05);
    }

    float diskMask=1.-smoothstep(.958,.973,r);
    col=mix(bg,col,diskMask);
    col=pow(max(col,0.),vec3(.93));
    float angle=atan(p.y,p.x);
    float rimOuter=exp(-abs(r-.968)*170.);
    float rimInner=exp(-abs(r-.936)*90.);
    float tickBand=1.-smoothstep(.001,.005,abs(r-.944));
    float tickPattern=pow(max(cos(angle*42.),0.),20.);
    float ticks=tickBand*tickPattern;
    col+=vec3(.98,.70,.36)*rimOuter*.48;
    col+=vec3(.48,.31,.14)*rimInner*.22;
    col+=vec3(.97,.76,.47)*ticks*.46;
    float vignette=1.-.13*smoothstep(1.0,1.8,r);
    color=vec4(clamp(col*vignette,0.,1.),1.);
}
