float p3Gauss(float x,float w){return exp(-pow(x/max(w,.0001),2.));}
float p3Fbm(vec2 p){
    float v=0.,a=.5;
    for(int i=0;i<4;i++){
        if(i==2&&uQuality<.5)break;
        if(i==3)break;
        v+=a*noise2(p);
        p=rot(.57)*p*2.03+7.;
        a*=.5;
    }
    return v;
}

void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=uvp(pixel);
    float t=uTime;
    vec2 sunPos=vec2(.085*sin(t*.055),.185+.005*sin(t*.083));
    vec2 q=p-sunPos;
    float r=length(q);
    float angle=atan(q.y,q.x+.00001);

    float skyHeight=smoothstep(-1.18,.92,p.y);
    vec3 sky=mix(vec3(.105,.205,.335),vec3(.395,.595,.735),skyHeight);
    float horizonHaze=p3Gauss(p.y+.78,.62);
    sky=mix(sky,vec3(.535,.665,.745),horizonHaze*.17);

    // Broad cirrus sheets carry finer ice-cloud filaments across the sky.
    float drift=t*.014;
    float warp=noise2(vec2(p.x*1.35+drift*.55,p.y*3.8+t*.002));
    float broadField=p3Fbm(vec2(p.x*1.85+drift,p.y*7.2+warp*1.45));
    float fineField=p3Fbm(vec2(p.x*3.7+drift*2.0,p.y*15.8+warp*1.9));
    float ribbon=.5+.5*sin(p.x*3.8+broadField*5.2+t*.014);
    float broadCloud=smoothstep(.455,.655,broadField+.075*(ribbon-.5));
    float fineCloud=smoothstep(.495,.695,fineField+.065*(ribbon-.5));
    float cloudCoverage=clamp(broadCloud*.45+fineCloud*.27+broadCloud*fineCloud*.22,0.,.76);
    cloudCoverage*=.62+.38*smoothstep(-.95,.42,p.y);
    float cloudShadow=smoothstep(.48,.68,broadField)*(.55+.45*fineField);
    float silverEdge=smoothstep(.60,.77,fineField)*cloudCoverage;
    vec3 cloudBase=mix(vec3(.43,.55,.65),vec3(.80,.88,.93),smoothstep(.40,.73,fineField));
    sky=mix(sky,cloudBase,cloudCoverage*.52);
    sky-=vec3(.075,.12,.16)*cloudShadow*cloudCoverage*.18;
    sky+=vec3(.30,.41,.49)*silverEdge*.15;
    sky+=vec3(.12,.13,.13)*exp(-r*3.0)*cloudCoverage*.30;

    // Circumsolar aureole and the red-inward, blue-outward 22-degree halo.
    float haloWidth=mix(.023,.018,uQuality);
    float haloBody=p3Gauss(r-.600,haloWidth);
    float haloInner=p3Gauss(r-.585,.0068);
    float haloOuter=p3Gauss(r-.617,.0095);
    float crystalAnisotropy=.80+.20*pow(abs(cos(angle)),1.5);
    float haloTransmission=1.-cloudCoverage*.22;
    sky+=vec3(.67,.79,.92)*haloBody*.18*crystalAnisotropy*haloTransmission;
    sky+=vec3(1.0,.445,.225)*haloInner*.43*crystalAnisotropy*haloTransmission;
    sky+=vec3(.405,.685,.96)*haloOuter*.25*crystalAnisotropy*haloTransmission;
    sky+=vec3(.74,.85,.95)*p3Gauss(r-.600,.086)*.052*haloTransmission;
    float outerHalo=p3Gauss(r-1.015,.052);
    sky+=vec3(.48,.68,.84)*outerHalo*.018;

    // The upper tangent arc gathers near the apex instead of reading as a second ring.
    float arcRadius=length(q*vec2(.99,1.045));
    float tangentArc=p3Gauss(arcRadius-.790,.0145)*pow(sat(q.y/.790),5.3);
    sky+=vec3(.56,.73,.89)*tangentArc*.33;

    // The parhelic circle is faint except where it meets each sundog.
    float parhelic=p3Gauss(q.y,.008)*smoothstep(.07,.28,abs(q.x))*(1.-smoothstep(1.12,1.40,abs(q.x)));
    sky+=vec3(.61,.78,.92)*parhelic*(.085+.055*cloudCoverage);

    // Paired sundogs have compact white centers and restrained spectral wings.
    for(int i=0;i<2;i++){
        float side=i==0?-1.0:1.0;
        vec2 d=q-vec2(side*.600,.004);
        float core=exp(-dot(d*vec2(10.,18.),d*vec2(10.,18.)));
        float wing=exp(-dot(d*vec2(3.2,12.),d*vec2(3.2,12.)));
        float innerWing=p3Gauss(d.x*side+.038,.043)*exp(-pow(d.y*12.,2.));
        float outerWing=p3Gauss(d.x*side-.052,.078)*exp(-pow(d.y*9.5,2.));
        sky+=vec3(1.0,.925,.79)*core*.62;
        sky+=vec3(1.0,.475,.275)*innerWing*.16;
        sky+=vec3(.44,.72,.98)*outerWing*.12;
        sky+=vec3(.75,.85,.93)*wing*.040;
    }

    // Warm solar aureole and a gently shaded, legible disk.
    sky+=vec3(1.0,.75,.45)*exp(-r*4.8)*.20;
    sky+=vec3(1.0,.88,.67)*p3Gauss(r-.064,.010)*.26;
    float disk=1.-smoothstep(.054,.061,r);
    float limb=sat(1.-.12*pow(sat(r/.061),2.));
    sky=mix(sky,vec3(1.0,.978,.875)*limb,disk);
    color=vec4(clamp(sky,0.,1.),1.);
}
