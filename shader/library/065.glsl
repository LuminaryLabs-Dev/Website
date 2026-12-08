// Diatom Atlas — a darkfield study of translucent frustules, striae and living silica light.
float daBoundary(float a,float kind,float phase){
    if(kind<.5)return .300+.020*cos(12.*a+phase)+.009*cos(24.*a-1.7*phase)+.004*cos(36.*a+phase)+.0015*cos(48.*a-2.*phase);
    if(kind<1.5)return .300+.032*cos(2.*a+phase)+.011*cos(6.*a+2.*phase)+.004*cos(10.*a-phase);
    if(kind<2.5)return .287+.032*cos(3.*a+phase)+.010*cos(9.*a-1.2*phase)+.004*cos(15.*a+phase);
    return .296+.026*cos(5.*a+phase)+.010*cos(10.*a-1.4*phase)+.004*cos(20.*a+phase);
}
vec3 daPigment(float k){
    if(k<.5)return vec3(.18,.68,.79);
    if(k<1.5)return vec3(.34,.65,.88);
    if(k<2.5)return vec3(.19,.74,.67);
    if(k<3.5)return vec3(.39,.69,.84);
    if(k<4.5)return vec3(.86,.70,.48);
    if(k<5.5)return vec3(.20,.72,.63);
    if(k<6.5)return vec3(.34,.64,.88);
    if(k<7.5)return vec3(.40,.67,.83);
    return vec3(.27,.76,.70);
}
vec3 daCell(vec2 p,float k,float time){
    float kind=mod(k,4.),phase=h2(vec2(k,2.))*6.28318;
    float elongated=step(.5,kind)*step(kind,1.5)+step(2.5,kind);
    if(kind>.5&&kind<1.5)p.x*=.64;
    if(kind>2.5)p.y*=.76;
    float a=atan(p.y,p.x+.00001),r=length(p);
    float boundary=daBoundary(a,kind,phase),edge=boundary-r;
    float body=smoothstep(-.006,.018,edge);
    float wall=exp(-abs(edge)*210.);
    float bevel=exp(-abs(edge-.022)*128.);
    float girdle=exp(-abs(edge-.052)*72.);
    float outerLip=exp(-abs(edge+.020)*30.);
    float poreMask=body*(1.-smoothstep(boundary-.068,boundary-.025,r));
    float rib=0.,pores=0.,poreLip=0.,striae=0.,central=0.,raphe=0.,rapheLip=0.,crossRib=0.;
    if(elongated>.5){
        rib=pow(.5+.5*cos(p.y*118.+.95*sin(p.x*8.+time*.16)+phase),10.);
        vec2 lattice=p*vec2(40.,25.);
        lattice.y+=.5*mod(floor(lattice.x),2.);
        vec2 poreCell=fract(lattice)-.5;
        float poreDist=length(poreCell*vec2(1.,.82));
        pores=(1.-smoothstep(.105,.235,poreDist))*poreMask;
        poreLip=exp(-abs(poreDist-.175)*31.)*poreMask;
        striae=pow(.5+.5*cos(p.y*96.+.55*sin(p.x*9.+phase)),11.);
        crossRib=pow(.5+.5*cos(p.x*28.+phase),8.);
        raphe=exp(-abs(p.y)*194.)*(1.-smoothstep(.105,.24,abs(p.x)))*body;
        rapheLip=exp(-abs(abs(p.y)-.017)*108.)*(1.-smoothstep(.12,.27,abs(p.x)))*body;
        central=exp(-abs(p.y)*19.)*exp(-abs(p.x)*5.2)*body;
    }else{
        float ribCount=kind<.5?18.:kind<2.5?15.:20.;
        rib=pow(.5+.5*cos(ribCount*a+1.15*r+phase+.12*sin(time*.12+k)),11.);
        float density=mix(34.,47.,uQuality);
        float ringCoord=r*density+.055*sin(a*7.+k);
        float ringIndex=floor(ringCoord);
        float sectors=max(8.,floor(6.28318*ringCoord));
        float angleCoord=a/6.28318*sectors+.5*mod(ringIndex,2.)+.018*sin(ringIndex+k);
        vec2 poreCell=fract(vec2(angleCoord,ringCoord))-.5;
        float poreDist=length(poreCell*vec2(1.,.82));
        pores=(1.-smoothstep(.11,.235,poreDist))*poreMask;
        poreLip=exp(-abs(poreDist-.175)*31.)*poreMask;
        striae=pow(.5+.5*cos(r*138.+.42*sin(a*6.+time*.14)),11.);
        crossRib=pow(.5+.5*cos(a*72.+phase),8.);
        central=exp(-abs(r-.078)*110.)*.38+exp(-abs(r-.139)*86.)*.22;
    }
    vec3 base=daPigment(k);
    float interference=.5+.5*cos(2.1*a+25.*r+phase+time*.16);
    vec3 spectral=mix(vec3(.68,.84,.94),vec3(.95,.78,.57),.5+.5*sin(a*1.7+phase));
    vec3 silica=mix(base,spectral,.15*interference);
    float grain=noise2(p*126.+vec2(phase,time*.07));
    float face=body*(.17+.25*rib+.13*striae+.045*crossRib+.035*grain);
    vec3 color=silica*face*(1.-.84*pores);
    color+=silica*(1.12*wall+.56*bevel+.30*girdle+.12*outerLip);
    color+=silica*(.58*poreLip*pores);
    color+=silica*(.26*central*body*(1.-elongated));
    color+=silica*(.34*rapheLip-.20*raphe+.12*central*elongated);
    vec2 normal=normalize(p+vec2(.00001));
    float keyLight=pow(max(0.,dot(normal,normalize(vec2(-.54,.84)))),10.);
    float fillLight=pow(max(0.,dot(normal,normalize(vec2(.86,-.50)))),7.);
    float sweep=exp(-pow(sin(a-time*.34-phase)*7.,2.));
    float caustic=pow(.5+.5*cos(r*54.-a*3.+time*.22+phase),16.)*body;
    float edgeFresnel=pow(1.-smoothstep(.0,.11,abs(edge)),2.);
    color+=silica*wall*(.38*keyLight+.22*fillLight+.20*sweep);
    color+=silica*caustic*.085;
    color+=spectral*bevel*.08;
    color+=silica*edgeFresnel*wall*.12;
    return color*(.980+.020*sin(time*.30+k*1.2));
}
float daDust(vec2 p,float time){
    vec2 g=p*vec2(38.,25.);
    vec2 id=floor(g),f=fract(g)-.5;
    float h=h2(id+vec2(13.7,4.1));
    vec2 offset=vec2(h,h2(id+vec2(5.2,19.1)))-.5;
    vec2 drift=.12*vec2(sin(time*.16+h*6.28318),cos(time*.14+h*9.1));
    float d=length(f-offset*.72-drift);
    return exp(-d*d*240.)*step(.982,h);
}
void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=uvp(pixel);
    float portrait=step(uResolution.x,uResolution.y);
    float field=fb(p*2.9+vec2(uTime*.008,-uTime*.010));
    vec3 c=vec3(.0022,.006,.012)+vec3(.014,.030,.040)*field;
    c*=.70+.30*exp(-.09*dot(p,p));
    c+=vec3(.025,.064,.085)*daDust(p,uTime);
    c+=vec3(.045,.105,.14)*star(p*52.)*.20;
    for(int i=0;i<9;i++){
        float k=float(i);
        vec2 grid=vec2(mod(k,3.)-1.,floor(k/3.)-1.);
        vec2 at=grid*vec2(.96,.72);
        if(portrait>.5)at=at.yx;
        at+=.016*vec2(sin(k*1.7),cos(k*1.3));
        at+=.010*vec2(sin(uTime*.15+k),cos(uTime*.13+1.6*k));
        float kind=mod(k,4.);
        float scale=(i==4)?1.07:(i==1||i==3||i==5||i==7?.77:.75);
        scale*=1.+.009*sin(uTime*.30+k);
        vec2 q=rot(k*.31+.042*sin(uTime*.18+k))*(p-at)/scale;
        float rq=length(q);
        if(rq<.52){
            float glow=exp(-pow(rq-.335,2.)*150.);
            vec3 tint=daPigment(k);
            c+=tint*glow*.020;
            if(rq<.47)c+=daCell(q,k,uTime);
        }
    }
    float vignette=1.-.20*smoothstep(.74,2.05,length(p));
    color=vec4(clamp(c*vignette,0.,1.),1.);
}
