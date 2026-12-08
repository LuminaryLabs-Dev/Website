float genesisStarLayer(vec2 p,float scale,float t){
    vec2 cell=floor(p*scale);
    float twinkle=.72+.28*sin(t*1.35+h2(cell)*6.28318);
    return star(p*scale)*twinkle;
}
vec3 genesisStars(vec2 p,float t){
    float a=genesisStarLayer(p,58.,t);
    float b=genesisStarLayer(p+vec2(3.7,8.1),121.,t*.73)*.55;
    float c=genesisStarLayer(p-vec2(5.2,1.9),213.,t*.51)*.22;
    return vec3(a*.72+b*.7+c*.75,a*.82+b*.8+c*.8,a+b+c);
}
float genesisCloud(vec2 p,float t){
    vec2 drift=vec2(t*.012,-t*.008);
    float broad=fb(p*2.15+drift);
    float detail=fb(p*4.6-drift*1.7);
    return smoothstep(.36,.82,broad*.72+detail*.28);
}
vec3 genesisVoid(vec2 p,float t){
    float r=length(p);
    float cloud=genesisCloud(p,t);
    vec3 c=vec3(.002,.004,.012);
    c+=vec3(.025,.012,.058)*cloud*exp(-r*.62);
    c+=vec3(.008,.035,.075)*exp(-length(p-vec2(-.72,.34))*2.0)*.55;
    c+=genesisStars(p,t)*.78;
    c+=exp(-r*r*72.)*vec3(.045,.075,.16);
    return c;
}
vec3 genesisEnergy(vec2 p,float t){
    float r=length(p),a=atan(p.y,p.x);
    vec2 bend=vec2(cos(a*2.0+t*.16),sin(a*2.0-t*.13));
    vec2 flow=p+.12*bend;
    float n=fb(flow*2.55+vec2(t*.022,-t*.017));
    float d=fb(flow*5.4+vec2(-t*.015,t*.021));
    float phase=a*5.0+log(r+.12)*6.45-t*.39+(n-.5)*2.15+(d-.5)*.92;
    float arms=exp(-abs(sin(phase))*7.8)*exp(-r*.78);
    float filaments=exp(-abs(sin(phase*1.8+d*2.2))*19.)*exp(-r*1.22);
    float knots=pow(max(0.,sin(phase*1.4+n*3.1)),7.)*exp(-r*1.55)*(.25+.75*d);
    float shock=exp(-abs(r-(.16+.026*t))*61.)*(.32+.68*d);
    float core=exp(-r*r*19.);
    vec3 c=vec3(.003,.002,.015);
    c+=arms*vec3(.62,.12,1.08)*(1.0+.68*n);
    c+=filaments*vec3(.12,.42,1.18)*(.22+.9*d);
    c+=knots*vec3(.55,.2,1.15);
    c+=shock*vec3(1.25,.38,.13);
    c+=core*vec3(.92,.34,1.1);
    c+=genesisStars(p,t)*.38;
    return c;
}
vec3 genesisStar(vec2 p,float t){
    float r=length(p),a=atan(p.y,p.x);
    float gran=fb(p*8.2+vec2(t*.012,-t*.008));
    float fine=fb(p*16.5-vec2(t*.008,t*.011));
    float pulse=beat(uBpm,.5);
    float core=exp(-r*r*48.)*(1.0+.085*pulse);
    float halo=exp(-r*3.35);
    float irregular=sin(a*5.0+t*.11)+.52*sin(a*13.0-t*.17)+(gran-.5)*2.2;
    float rays=pow(max(0.,cos(a*7.0+.58*sin(a*3.0+t*.13)+irregular*.25)),20.)*exp(-r*2.25);
    float prominences=exp(-abs(sin(a*6.0+r*15.0-t*.34+gran*2.1))*20.)*exp(-r*1.62);
    float loopRadius=.245+.031*sin(a*5.0+t*.21)+.016*sin(a*11.0-t*.14)+(gran-.5)*.022;
    float loops=exp(-abs(r-loopRadius)*88.)*(.22+.78*gran);
    float fineArc=exp(-abs(sin(a*19.0-r*10.0-t*.52+fine*1.8))*30.)*exp(-r*1.95);
    float shell=exp(-abs(r-(.18+.018*t))*68.)*(.3+.7*gran);
    vec3 c=genesisStars(p,t)*.46;
    c+=halo*vec3(.38,.075,.018)*(1.0+.42*gran);
    c+=core*vec3(2.35,.92,.18);
    c+=rays*vec3(.82,.19,.028)*(.35+.85*gran);
    c+=prominences*vec3(.42,.18,.035)*(.25+.75*fine);
    c+=loops*vec3(.9,.28,.055);
    c+=fineArc*vec3(.16,.32,.86)*(.2+.8*gran);
    c+=shell*vec3(.9,.28,.045);
    return c;
}
vec3 genesisPlanet(vec2 p,float t){
    vec2 q=p-vec2(.29,.12);
    float rr=length(q),R=.405;
    vec3 c=genesisVoid(p,t)*.62;
    vec2 qr=rot(-.42)*q;
    float ringRadius=length(vec2(qr.x,qr.y*1.72));
    float ringAngle=atan(qr.y*1.72,qr.x);
    vec2 ringCoord=vec2(cos(ringAngle),sin(ringAngle));
    float ringNoise=noise2(ringCoord*5.0+vec2(ringRadius*34.0,ringRadius*19.0));
    float ringGaps=smoothstep(.16,.86,ringNoise);
    float ringOuter=exp(-abs(ringRadius-.648)*178.)*.58;
    float ringInner=exp(-abs(ringRadius-.574)*142.)*.34;
    float ringBand=(ringOuter+ringInner)*(.34+.66*ringGaps);
    float inside=1.-smoothstep(R-.008,R+.008,rr);
    c+=ringBand*vec3(.31,.44,.62)*(1.-inside);
    if(rr<R+.025){
        float z=sqrt(max(0.,1.-dot(q,q)/(R*R)));
        vec3 n=normalize(vec3(q/R,z));
        float continentField=fb3(n*2.75);
        float relief=fb3(n*6.8);
        float ridgeField=noise3(n*13.0);
        float micro=noise3(n*28.0);
        float coast=continentField+(ridgeField-.5)*.15;
        float land=smoothstep(.455,.575,coast);
        float coastRidge=exp(-abs(coast-.515)*23.)*land;
        float ice=smoothstep(.73,.97,abs(n.y))*.72;
        float cloudField=fb3(n*4.7+vec3(t*.004,0.,0.));
        float cloud=smoothstep(.67,.84,cloudField);
        vec3 ocean=mix(vec3(.003,.018,.045),vec3(.012,.085,.14),ridgeField);
        vec3 continent=mix(vec3(.045,.105,.075),vec3(.43,.3,.17),relief);
        continent+=vec3(.045,.07,.055)*smoothstep(.58,.78,relief);
        vec3 surface=mix(ocean,continent,land);
        surface=mix(surface,vec3(.6,.7,.75),ice*.52);
        surface=mix(surface,vec3(.65,.77,.82),cloud*.15);
        surface*=.9+.18*micro;
        vec3 lightDir=normalize(vec3(-.82,.34,.42));
        float ndl=max(dot(n,lightDir),0.);
        float nl=dot(n,lightDir);
        float day=smoothstep(-.12,.34,nl);
        float spec=pow(max(dot(reflect(-lightDir,n),vec3(0.,0.,1.)),0.),42.);
        float limb=pow(1.-max(n.z,0.),3.0);
        float dusk=exp(-abs(nl)*13.)*smoothstep(-.25,.08,nl);
        vec3 lit=surface*(.045+1.08*ndl)+vec3(.035,.07,.12)*limb+vec3(.42,.7,1.)*spec*.2;
        lit*=.62+.38*day;
        lit+=coastRidge*vec3(.11,.18,.13)*(.25+.5*ndl);
        lit+=dusk*vec3(.16,.065,.028);
        float ringShadow=exp(-abs(qr.y)*86.)*smoothstep(.08,.36,abs(qr.x));
        lit*=1.-ringShadow*.22;
        c=mix(c,lit,inside);
        c+=cloud*inside*vec3(.1,.22,.3)*(.14+.28*ndl);
    }
    float limbGlow=exp(-abs(rr-R)*58.);
    float outerAir=exp(-max(rr-R,0.)*20.)*(1.-smoothstep(R,R+.13,rr));
    c+=limbGlow*vec3(.04,.32,.74)*.58+outerAir*vec3(.012,.09,.23)*.62;
    float frontRing=ringBand*(1.-inside)*smoothstep(-.16,.2,qr.y);
    c+=frontRing*vec3(.4,.55,.74)*.27;
    c+=genesisStars(p,t)*.18;
    return c;
}
void mainImage(out vec4 color,in vec2 px){
    vec2 p=uvp(px);
    float t=uTime;
    float phase=fract(t/max(uDuration,1.))*4.;
    vec3 c;
    if(phase<1.){
        c=genesisVoid(p,t);
        if(phase>.72)c=mix(c,genesisEnergy(p,t),smoothstep(.72,1.,phase));
    }else if(phase<2.){
        c=genesisEnergy(p,t);
        if(phase>1.72)c=mix(c,genesisStar(p,t),smoothstep(1.72,2.,phase));
    }else if(phase<3.){
        c=genesisStar(p,t);
        if(phase>2.72)c=mix(c,genesisPlanet(p,t),smoothstep(2.72,3.,phase));
    }else{
        c=genesisPlanet(p,t);
        if(phase>3.72)c=mix(c,genesisVoid(p,t),smoothstep(3.72,4.,phase));
    }
    color=vec4(tone(c),1.);
}
