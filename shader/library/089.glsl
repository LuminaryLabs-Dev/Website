float p3Gauss(float x,float w){return exp(-pow(x/max(w,.0001),2.));}
float p3Fbm(vec2 p){
    float v=0.,a=.5;
    for(int i=0;i<4;i++){
        if(i==3&&uQuality<.5)break;
        v+=a*noise2(p);
        p=rot(.57)*p*2.03+vec2(7.,11.);
        a*=.5;
    }
    return v;
}

void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=uvp(pixel);
    float t=uTime;
    vec2 sunPos=vec2(.060*sin(t*.042),.176+.006*sin(t*.061));
    vec2 q=p-sunPos;
    float r=length(q);
    float angle=atan(q.y,q.x+.00001);

    // Zenith-to-horizon extinction keeps the solar region luminous and the crown deep.
    float zenith=smoothstep(-.72,.94,p.y);
    vec3 sky=mix(vec3(.625,.735,.785),vec3(.185,.345,.535),zenith);
    float horizonHaze=p3Gauss(p.y+.84,.57);
    sky=mix(sky,vec3(.72,.785,.79),horizonHaze*.20);
    float solarScattering=exp(-r*2.65);
    sky+=vec3(.12,.105,.072)*solarScattering*.26;

    // Domain-warped cloud banks resolve into thin, wind-aligned ice filaments.
    float drift=t*.016;
    float warp=noise2(vec2(p.x*.82+drift*.42,p.y*2.55+t*.001));
    vec2 cloudBase=vec2(p.x*1.24+drift,p.y*4.15+(warp-.5)*1.38);
    float broadField=p3Fbm(cloudBase);
    vec2 detailUV=vec2(p.x*3.05+drift*1.85,p.y*15.7+(warp-.5)*2.35);
    float fineField=p3Fbm(detailUV);
    float ridge=1.-abs(2.*fineField-1.);
    float filamentWave=.5+.5*sin(p.x*3.25+broadField*5.8+warp*1.8+t*.008);
    float cloudMass=smoothstep(.445,.665,broadField+.055*(warp-.5));
    float filaments=smoothstep(.66,.91,ridge+.075*(filamentWave-.5))*smoothstep(.42,.69,broadField);
    float upperVeil=smoothstep(-.92,.60,p.y);
    float horizonBank=1.-smoothstep(-.32,.84,p.y);
    float cloudLayer=mix(.68,.88,upperVeil)+.10*horizonBank;
    float cloudCoverage=clamp((cloudMass*.46+filaments*.27+cloudMass*filaments*.24)*cloudLayer,0.,.76);
    cloudCoverage*=.78+.22*smoothstep(.13,.50,r);
    float cloudShadow=smoothstep(.48,.67,broadField)*(.48+.52*(1.-ridge));
    float silverEdge=smoothstep(.74,.93,ridge)*smoothstep(.42,.70,broadField);
    float sunlitEdge=silverEdge*(.55+.45*exp(-r*1.35));
    vec3 cloudShadowColor=vec3(.285,.405,.525);
    vec3 cloudLightColor=mix(vec3(.56,.68,.77),vec3(.90,.95,.98),smoothstep(.43,.76,fineField));
    vec3 cloudBaseColor=mix(cloudShadowColor,cloudLightColor,smoothstep(.40,.73,fineField));
    sky=mix(sky,cloudBaseColor,cloudCoverage*.53);
    sky-=vec3(.085,.13,.17)*cloudShadow*cloudCoverage*.21;
    sky+=vec3(.30,.43,.55)*sunlitEdge*cloudCoverage*.20;
    sky+=vec3(.16,.18,.19)*exp(-r*2.7)*cloudCoverage*.16;
    sky=mix(sky,vec3(.69,.77,.79),horizonHaze*.055);

    // The 22-degree halo has a warm inward edge and a cool refracted outer edge.
    float crystalAnisotropy=.76+.24*pow(abs(cos(angle)),1.7);
    float haloTransmission=1.-cloudCoverage*.30;
    float haloBody=p3Gauss(r-.600,.021);
    float haloRed=p3Gauss(r-.5855,.0075);
    float haloBlue=p3Gauss(r-.619,.010);
    float haloViolet=p3Gauss(r-.630,.016);
    sky+=vec3(.70,.82,.95)*haloBody*.132*crystalAnisotropy*haloTransmission;
    sky+=vec3(1.0,.405,.205)*haloRed*.39*crystalAnisotropy*haloTransmission;
    sky+=vec3(.30,.58,.99)*haloBlue*.22*crystalAnisotropy*haloTransmission;
    sky+=vec3(.55,.57,.94)*haloViolet*.052*haloTransmission;
    sky+=vec3(.75,.86,.96)*p3Gauss(r-.600,.092)*.044*haloTransmission;

    // A faint 46-degree halo adds a second atmospheric scale without competing.
    float outerRadius=1.245;
    float outerBody=p3Gauss(r-outerRadius,.050);
    float outerRed=p3Gauss(r-(outerRadius-.013),.015);
    float outerBlue=p3Gauss(r-(outerRadius+.019),.021);
    sky+=vec3(.54,.70,.84)*outerBody*.013;
    sky+=vec3(.90,.53,.39)*outerRed*.018;
    sky+=vec3(.40,.63,.94)*outerBlue*.013;

    // The upper tangent arc crowns the main halo with restrained spectral separation.
    float upperMask=pow(sat(q.y/max(r,.0001)),5.0);
    float tangentArc=p3Gauss(r-.790,.0165)*upperMask;
    float tangentInner=p3Gauss(r-.778,.009)*upperMask;
    float tangentOuter=p3Gauss(r-.806,.011)*upperMask;
    sky+=vec3(.61,.76,.91)*tangentArc*.31;
    sky+=vec3(.97,.63,.47)*tangentInner*.13;
    sky+=vec3(.39,.66,.99)*tangentOuter*.16;

    // The parhelic circle follows the sun and fades into the atmospheric distance.
    float parhelic=p3Gauss(q.y,.0085)*smoothstep(.055,.22,abs(q.x))*(1.-smoothstep(1.12,1.48,abs(q.x)));
    sky+=vec3(.62,.79,.94)*parhelic*(.078+.058*cloudCoverage);

    // Paired sundogs carry compact white cores and subtle warm-to-blue wings.
    for(int i=0;i<2;i++){
        float side=i==0?-1.0:1.0;
        vec2 d=q-vec2(side*.600,.003);
        float core=exp(-dot(d*vec2(11.5,19.),d*vec2(11.5,19.)));
        float glow=exp(-length(d*vec2(3.0,5.5)));
        float redWing=p3Gauss(d.x*side+.038,.030)*exp(-pow(d.y*15.,2.));
        float blueWing=p3Gauss(d.x*side-.055,.053)*exp(-pow(d.y*11.,2.));
        sky+=vec3(1.0,.945,.835)*core*.55;
        sky+=vec3(1.0,.43,.24)*redWing*.18;
        sky+=vec3(.38,.67,1.0)*blueWing*.145;
        sky+=vec3(.77,.88,.97)*glow*.034;
    }

    // A warm aureole surrounds the small, softly shaded solar disk.
    sky+=vec3(1.0,.77,.50)*exp(-r*4.8)*.19;
    sky+=vec3(1.0,.89,.70)*p3Gauss(r-.064,.011)*.24;
    float disk=1.-smoothstep(.054,.061,r);
    float limb=sat(1.-.12*pow(sat(r/.061),2.));
    sky=mix(sky,vec3(1.0,.982,.895)*limb,disk);
    color=vec4(clamp(sky,0.,1.),1.);
}
