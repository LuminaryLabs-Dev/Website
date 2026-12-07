// Diatom Atlas — a living darkfield plate of distinct silica valve architectures.
float daBoundary(float a,float kind,float phase){
    if(kind<.5)return .306+.015*cos(12.*a+phase)+.006*cos(24.*a-1.7*phase)+.0025*cos(36.*a+phase);
    if(kind<1.5)return .304+.026*cos(2.*a+phase)+.008*cos(6.*a+2.*phase)+.003*cos(10.*a-phase);
    if(kind<2.5)return .291+.033*cos(3.*a+phase)+.009*cos(9.*a-1.2*phase)+.003*cos(15.*a);
    return .301+.026*cos(5.*a+phase)+.008*cos(10.*a-1.4*phase)+.003*cos(20.*a+phase);
}
vec3 daCell(vec2 p,float k,float time){
    float kind=mod(k,4.);
    float seed=h2(vec2(k,2.));
    float phase=seed*6.28318;
    float elongated=step(.5,kind)*step(kind,1.5)+step(2.5,kind);
    if(kind>.5&&kind<1.5)p.x*=.66;
    if(kind>2.5)p.y*=.76;
    float a=atan(p.y,p.x+.00001),r=length(p);
    float boundary=daBoundary(a,kind,phase);
    float d=boundary-r;
    float fill=smoothstep(.003,.022,d);
    float rim=exp(-abs(d)*158.);
    float innerRim=exp(-abs(d-.032)*160.);
    float girdle=exp(-abs(d-.069)*82.);
    float outerHalo=exp(-abs(d+.023)*40.);
    float rib=0.,holes=0.,holeLip=0.,annular=0.,centralRings=0.,raphe=0.,rapheLip=0.;
    float poreMask=fill*(1.-smoothstep(boundary-.058,boundary-.026,r));
    if(elongated>.5){
        rib=pow(.5+.5*cos(p.y*112.+1.15*sin(p.x*7.+time*.10)+phase),10.);
        vec2 cell=fract(vec2(p.x*42.,p.y*21.+.5*mod(floor(p.x*42.),2.)))-.5;
        float dist=length(cell*vec2(1.,.88));
        holes=1.-smoothstep(.13,.255,dist);
        holeLip=exp(-abs(dist-.19)*24.);
        raphe=exp(-abs(p.y)*195.)*(1.-smoothstep(.12,.25,abs(p.x)));
        rapheLip=exp(-abs(abs(p.y)-.017)*100.)*(1.-smoothstep(.13,.27,abs(p.x)));
    }else{
        float ribCount=kind<.5?16.:15.;
        rib=pow(.5+.5*cos(ribCount*a+1.25*r+phase+.18*sin(time*.18+k)),10.);
        float density=mix(42.,50.,uQuality);
        float ringCoord=r*density+.10*sin(a*7.+time*.14+k);
        float ringIndex=floor(ringCoord);
        float sectors=max(8.,floor(6.28318*ringCoord));
        float angleCoord=a/6.28318*sectors+.5*mod(ringIndex,2.)+.035*sin(time*.16+ringIndex);
        vec2 cell=fract(vec2(angleCoord,ringCoord))-.5;
        float dist=length(cell*vec2(1.,.84));
        holes=1.-smoothstep(.13,.255,dist);
        holeLip=exp(-abs(dist-.19)*25.);
        annular=pow(.5+.5*cos(r*82.+.55*sin(a*6.+time*.07)),9.);
        centralRings=exp(-abs(r-.092)*96.)*.30+exp(-abs(r-.148)*78.)*.18;
    }
    vec3 base=vec3(.12,.70,.74);
    if(k<.5)base=vec3(.12,.72,.76);
    else if(k<1.5)base=vec3(.28,.64,.91);
    else if(k<2.5)base=vec3(.22,.78,.66);
    else if(k<3.5)base=vec3(.43,.70,.84);
    else if(k<4.5)base=vec3(.84,.69,.46);
    else if(k<5.5)base=vec3(.20,.73,.65);
    else if(k<6.5)base=vec3(.37,.68,.90);
    else if(k<7.5)base=vec3(.42,.67,.84);
    else base=vec3(.27,.78,.72);
    float spectral=.5+.5*cos(a*2.+r*23.+phase+time*.065);
    vec3 silica=mix(base,vec3(.63,.77,.83),.14*spectral);
    float pulse=.98+.02*sin(time*.25+k*1.4);
    float face=fill*(.30+.27*rib+.12*annular);
    vec3 color=silica*face*(1.-.60*holes*poreMask);
    color+=silica*(1.02*rim+.42*innerRim+.23*girdle+.15*outerHalo);
    color+=silica*(.42*holeLip*holes*poreMask);
    color+=silica*(.24*centralRings*fill*(1.-elongated));
    color+=silica*(.29*rapheLip*elongated-.16*raphe*elongated);
    vec2 n=normalize(p+vec2(.00001));
    float light=pow(max(0.,dot(n,normalize(vec2(-.56,.83)))),7.);
    float sweep=exp(-pow(sin(a-time*.13-phase)*6.,2.));
    color+=silica*rim*(.30*light+.17*sweep);
    color+=silica*exp(-r*8.)*.065;
    return color*pulse;
}
void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=uvp(pixel);
    float portrait=step(uResolution.x,uResolution.y);
    vec3 c=vec3(.0035,.009,.016);
    c+=vec3(.014,.030,.039)*fb(p*3.55);
    c*=.77+.23*exp(-.105*dot(p,p));
    for(int i=0;i<9;i++){
        float k=float(i);
        vec2 grid=vec2(mod(k,3.)-1.,floor(k/3.)-1.);
        vec2 at=grid*vec2(.96,.66);
        if(portrait>.5)at=at.yx;
        float kind=mod(k,4.);
        float scale=(i==4)?1.10:(kind>.5&&kind<1.5?.66:kind>2.5?.72:.76);
        at+=.016*vec2(sin(k*1.7),cos(k*1.3));
        at+=.014*vec2(sin(uTime*.10+k),cos(uTime*.085+1.6*k));
        vec2 q=rot(k*.31+.032*sin(uTime*.12+k))*(p-at)/scale;
        if(length(q)<.47)c+=daCell(q,k,uTime);
    }
    c+=vec3(.075,.17,.19)*star(p*48.)*.34;
    float vignette=1.-.18*smoothstep(.68,2.0,length(p));
    color=vec4(clamp(c*vignette,0.,1.),1.);
}
