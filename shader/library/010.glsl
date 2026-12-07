// Porcelain Bloom — Pass 3: cobalt botanical enamel, kiln crazing and a slow glaze sweep.
float pbMask(float d,float aa){return 1.-smoothstep(-aa,aa,d);}
float pbCrackle(vec2 uv,float aa){
    vec2 st=vec2(uv.x*48.,uv.y*26.),id=floor(st),f=fract(st);
    float d1=10.,d2=10.;
    for(int y=-1;y<=1;y++)for(int x=-1;x<=1;x++){
        vec2 o=vec2(float(x),float(y)),k=id+o;k.x=mod(k.x,48.);
        vec2 seed=.22+.56*vec2(h2(k),h2(k+vec2(13.,7.)));
        vec2 r=o+seed-f;float d=dot(r,r);
        if(d<d1){d2=d1;d1=d;}else d2=min(d2,d);
    }
    float gap=sqrt(d2)-sqrt(d1);
    float width=.0085+.0035*h2(id+vec2(7.,19.));
    return 1.-smoothstep(width,width+.011+aa,gap);
}
vec3 material(vec3 p,vec3 n,vec3 v){
    float lon=dot(p.xz,p.xz)<1e-10?0.:atan(p.z,p.x),lat=asin(clamp(p.y,-1.,1.));
    float aa=clamp(2.0/max(1.,min(uResolution.x,uResolution.y)),.0014,.016);
    float row=floor((lat+1.5)/.8);
    float angle=lon+row*PI/6.;
    vec2 cell=vec2((fract(angle*3./PI+.5)-.5)*PI/3.,lat-(row*.8-1.1));
    cell.x*=max(.4,cos(lat));
    float r=length(cell),a=atan(cell.y,cell.x+.000001);
    float bloom=.5+.5*sin(uTime*.55+row*1.23+.62*sin(lon*1.7));
    float opening=.93+.14*bloom;
    float petal=(.178+.072*cos(5.*a+.2*sin(row*2.)+.035*sin(uTime*.37)))*opening;
    float flower=pbMask(r-petal,aa);
    float outer=pbMask(abs(r-petal-.011)-.005,aa);
    float inner=pbMask(abs(r-petal+.024)-.0035,aa);
    float petalTone=.5+.5*cos(5.*a+.28);
    float vein=exp(-abs(sin(5.*a+.12))*78.)*smoothstep(.071,.105,r)*(1.-smoothstep(.155,.195,r));
    float veinFine=exp(-abs(sin(10.*a+.38))*130.)*smoothstep(.10,.13,r)*(1.-smoothstep(.15,.18,r));
    float center=pbMask(r-.033,aa);
    float ring=pbMask(abs(r-.051)-.004,aa);
    float innerRing=pbMask(abs(r-.020)-.0025,aa);
    float brush=.5+.5*sin(11.*a+r*34.+1.35*noise3(p*29.));
    float ink=flower*(.92+.08*brush);
    ink=max(ink,outer*.98);
    ink=max(ink,inner*.82);
    ink=max(ink,vein*flower*.72);
    ink=max(ink,veinFine*flower*.35);
    ink=max(ink,center*.995);
    ink=max(ink,ring*.96);
    ink=max(ink,innerRing*.82);
    float seedDots=0.;
    for(int i=0;i<8;i++){
        float ang=float(i)*.78539816+.12;
        vec2 d=cell-vec2(cos(ang),sin(ang))*.021;
        seedDots=max(seedDots,pbMask(length(d)-.0028,aa)*center);
    }
    float core=pbMask(r-.008,aa);
    ink=max(ink,seedDots*.92);
    ink=max(ink,core*.9);
    float wave=sin(lon*6.+row*PI+uTime*.09),vineY=.30+.048*wave;
    float stem=pbMask(abs(cell.y-vineY)-.0065,aa);
    vec2 leaf=vec2(cell.x,cell.y-vineY);
    leaf=rot(.65*sign(cell.x))*vec2(abs(leaf.x)-.14,leaf.y-.036);
    float leafR=length(leaf/vec2(.094,.035));
    float leafShape=pbMask(leafR-(1.-.22*abs(leaf.x)/.094),aa*12.);
    float leafVein=exp(-abs(leaf.y)*170.)*pbMask(abs(leaf.x)-.080,aa)*leafShape;
    float twig=pbMask(seg(cell,vec2(0.,.18),vec2(.09,vineY))-.0045,aa);
    float budPulse=.5+.5*sin(uTime*.48+lon*3.+row);
    float bud=pbMask(length(cell-vec2(.205,vineY+.04))-(.014+.006*budPulse),aa);
    ink=max(ink,.94*stem);
    ink=max(ink,leafShape*.88);
    ink=max(ink,leafVein*.68);
    ink=max(ink,twig*.92);
    ink=max(ink,bud*.74);
    float poles=smoothstep(.08,.28,cos(lat));
    ink*=poles;
    vec2 uv=vec2(lon/(2.*PI)+.5,lat/PI+.5);
    float crack=pbCrackle(uv,aa*1.6)*poles;
    float pigment=clamp(ink,0.,1.);
    float detail=mix(.58,1.,clamp(uQuality,0.,1.));
    float grain=(noise3(p*38.)-.5)*.018*detail;
    vec3 ivory=vec3(.963,.906,.805)*(1.+grain);
    vec3 cobaltDeep=vec3(.0025,.012,.052);
    vec3 cobaltBlue=vec3(.014,.083,.34);
    vec3 cobaltLight=vec3(.075,.205,.43);
    vec3 cobalt=mix(cobaltDeep,cobaltBlue,sat(.40+.32*brush+.18*petalTone));
    cobalt=mix(cobalt,cobaltLight,.12*vein);
    vec3 base=mix(ivory,cobalt,pigment);
    base*=1.-.115*crack;
    base-=vec3(.013,.010,.007)*crack;
    float relief=.0045*crack+.001*pigment;
    vec3 tx=normalize(dFdx(p)+vec3(1e-6)),ty=normalize(dFdy(p)+vec3(1e-6));
    vec3 bumpN=normalize(n-5.5*(dFdx(relief)*tx+dFdy(relief)*ty));
    float rough=.16+.105*crack+.03*pigment;
    vec3 lit=studio(base,0.,rough,bumpN,v);
    vec3 refl=reflect(-v,bumpN);
    vec3 key=normalize(vec3(-.55,.70,.85));
    vec3 axis=normalize(vec3(.84,0.,.54));
    vec3 crossAxis=normalize(cross(key,axis));
    float sx=dot(refl,axis),sy=dot(refl,crossAxis);
    float box=exp(-9.5*sx*sx-4.2*sy*sy)*smoothstep(.10,.78,dot(refl,key));
    float sharp=pow(sat(dot(refl,key)),58.);
    vec3 F=fresnel(sat(dot(bumpN,v)),vec3(.04));
    lit+=F*box*vec3(1.52,1.43,1.30);
    lit+=F*sharp*vec3(.30,.38,.52);
    float sweepPhase=lon*.72+lat*1.18-uTime*.22;
    float sweep=pow(max(0.,cos(sweepPhase)),16.)*(1.-smoothstep(.12,.92,abs(lat)));
    lit+=F*sweep*vec3(.11,.16,.24);
    float rim=pow(1.-sat(dot(bumpN,v)),2.35);
    float backLight=pow(max(0.,dot(-bumpN,key)),1.8);
    lit+=vec3(1.,.60,.37)*rim*backLight*.36;
    lit+=vec3(.16,.28,.48)*pow(1.-sat(dot(bumpN,v)),4.)*(1.-pigment)*.028;
    return lit;
}
void mainImage(out vec4 color,in vec2 px){
    vec2 q=uvp(px);
    vec3 ro=vec3(0,0,3.5),rd=normalize(vec3(q*.92,-2.6));
    float b=dot(ro,rd),disc=b*b-dot(ro,ro)+1.;
    float edge=max(.0001,fwidth(disc));
    float radius=length(q);
    vec3 bg=vec3(.0035,.0065,.015)+vec3(.021,.027,.045)*exp(-radius*radius*1.35);
    bg+=vec3(.016,.011,.008)*exp(-radius*radius*5.5);
    float halo=exp(-pow(radius-.92,2.)*18.);
    bg+=vec3(.009,.015,.028)*halo;
    vec3 c=bg;
    if(disc>-edge){
        float t=-b-sqrt(max(0.,disc));
        vec3 p=normalize(ro+rd*t),n=p,obj=p;
        obj.xz=rot(uTime*.137)*obj.xz;
        c=mix(c,material(obj,n,-rd),smoothstep(-edge,edge,disc));
    }
    color=vec4(tone(c),1.);
}
