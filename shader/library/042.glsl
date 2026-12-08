// 042 — The Last Seed. A single-pass botanical cutaway.
float lsTaper(vec2 p,vec2 a,vec2 b,float r0,float r1){
    vec2 v=b-a;float h=clamp(dot(p-a,v)/max(dot(v,v),1e-6),0.,1.);
    return length(p-a-h*v)-mix(r0,r1,h);
}
float lsGrow(vec2 p,vec2 a,vec2 b,vec2 c,float g,float r){
    if(g<=.0001)return 10.;
    float h=clamp(g*2.,0.,1.);vec2 m=mix(a,b,h);
    float d=lsTaper(p,a,m,r,r*mix(1.,.55,h));
    if(g>.5)d=min(d,lsTaper(p,b,mix(b,c,(g-.5)*2.),r*.55,r*.12));
    return d;
}
float lsInk(float d,float aa){return 1.-smoothstep(-aa,aa,d);}
float lsEllipse(vec2 p,vec2 c,vec2 r){return (length((p-c)/r)-1.)*min(r.x,r.y);}
void mainImage(out vec4 color,in vec2 px){
    vec2 p=uvp(px);float aa=1.45/min(uResolution.x,uResolution.y);
    float t=mod(max(uTime,0.),max(uDuration,1.))/max(uDuration,1.);
    float reset=smoothstep(.93,1.,t),live=1.-reset;
    float phase=t*2.*PI;
    float life=smoothstep(.055,.78,t)*live,rg=smoothstep(.055,.47,t),tg=smoothstep(.13,.56,t),lg=smoothstep(.48,.82,t);
    float horizon=-.32+.012*sin(p.x*2.8)+.008*sin(p.x*6.4);
    float soil=lsInk(p.y-horizon,aa),depth=max(0.,horizon-p.y);

    vec2 sunPos=vec2(-.52,.31);float sunD=length((p-sunPos)*vec2(.92,1.08));
    float halo=exp(-sunD*sunD*2.4),sunDisk=1.-smoothstep(.068,.108,sunD);
    float sunTexture=sunD<.15?noise2((p-sunPos)*vec2(76.,94.)):.5;
    vec3 c=mix(vec3(.010,.027,.043),vec3(.105,.17,.20),sat((p.y+.30)*.72));
    c=mix(c,vec3(.46,.27,.14),halo*.39*life);
    c+=sunDisk*(vec3(.40,.22,.10)+vec3(.075,.048,.020)*(sunTexture-.45))*(.12+.27*life);
    float farHill=-.105+.070*sin(p.x*2.2+1.9)+.034*sin(p.x*5.4+1.1);
    float nearHill=-.235+.047*sin(p.x*2.9+1.1)+.026*sin(p.x*7.1);
    c=mix(c,vec3(.030,.064,.073)+life*vec3(.045,.030,.015),lsInk(p.y-farHill,aa)*.60);
    c=mix(c,vec3(.016,.040,.043)+life*vec3(.026,.045,.021),lsInk(p.y-nearHill,aa)*.76);
    float haze=exp(-abs(p.y-horizon)*5.5);
    c+=haze*vec3(.022,.030,.021)*(.35+.65*life);
    float rays=0.;
    if(p.y>-.02&&p.x<.35){
        for(int i=0;i<4;i++){float k=float(i);float slope=-.30+.22*k;float beam=exp(-abs((p.x-sunPos.x)-(p.y-sunPos.y)*slope)*(.85+k*.22));rays+=beam*(.18+.12*sin(p.y*9.+k*2.));}
    }
    c+=rays*vec3(.014,.012,.006)*life*sat(p.y+.18);

    if(soil>.001){
        float n=fb(vec2(p.x*8.5,p.y*12.));
        vec3 earth=mix(vec3(.075,.038,.022),vec3(.012,.014,.017),sat(depth*1.22));
        earth*=.63+1.05*n;
        float soilWarp=depth+.012*sin(p.x*3.8)+.008*(noise2(p*vec2(4.,11.))-.5);
        float stratumA=sin(soilWarp*31.+2.0*noise2(p*5.2)+.35*sin(p.x*3.));
        float stratumB=sin(soilWarp*13.5+noise2(p*vec2(3.,8.))*2.);
        earth+=vec3(.024,.014,.008)*smoothstep(.66,.96,stratumA);
        earth+=vec3(.014,.010,.008)*smoothstep(.72,.98,stratumB);
        float grains=noise2(p*vec2(94.,127.));
        earth+=vec3(.052,.030,.014)*smoothstep(.91,.985,grains)*(.45+.55*sat(depth*2.));
        float seam=exp(-abs(stratumA-.78)*18.)*smoothstep(.02,.12,depth);
        earth+=vec3(.018,.010,.004)*seam;
        c=mix(c,earth,soil);
    }

    vec2 base=vec2(0.,-.32),mid=vec2(-.058,.06),top=vec2(.045,.60);
    vec2 wp=p;float height=max(0.,p.y-base.y);
    float wind=sin(phase*2.)+.34*sin(phase*3.+1.2);
    wp.x-=height*height*(.031*wind)*smoothstep(.24,.76,t);
    bool upper=p.y>-.40&&p.y<1.03&&abs(wp.x)<.90;
    bool lower=p.y<-.27&&p.y>-.97&&abs(p.x)<.96;
    float wood=10.,roots=10.,canopy=0.,canopyField=10.,leafField=.45;
    if(upper)wood=lsGrow(wp,base,mid,top,tg,.056*max(.24,tg));
    if(lower)roots=lsGrow(p,base,vec2(-.045,-.57),vec2(.018,-.86),rg,.039*max(.2,rg));

    if(upper||lower){
    for(int i=0;i<8;i++){
        float k=float(i),side=mod(k,2.)*2.-1.,h=floor(k*.5)/3.;
        vec2 a=mix(mid,top,h*.78);a=mix(base,a,.96);
        vec2 b=a+vec2(side*(.14+.038*sin(k*2.)),.10+.05*h);
        vec2 e=b+vec2(side*(.24-.19*h),.17+.04*sin(k*2.6));
        float g=smoothstep(.27+h*.15,.64+h*.12,t)*smoothstep(.32+h*.34,.47+h*.34,tg);
        if(upper)wood=min(wood,lsGrow(wp,a,b,e,g,.022*(1.-.4*h)*max(g,.15)));
        vec2 twig=b+vec2(side*.035,.145);
        if(upper)wood=min(wood,lsGrow(wp,b,mix(b,twig,.55),twig,smoothstep(.55,1.,g),.008));
        float rootG=smoothstep(.05+h*.06,.43+h*.11,t);
        vec2 rb=base+vec2(side*(.11+.12*h),-.105-.06*sin(k*2.3));
        vec2 re=base+vec2(side*(.26+.50*h),-.22-.22*(1.-h)+.035*sin(k*4.));
        if(lower)roots=min(roots,lsGrow(p,base,rb,re,rootG,.020*(1.-.35*h)));
        vec2 fork=rb+vec2(side*(.08+.06*sin(k)),-.16+.03*cos(k));
        if(lower)roots=min(roots,lsGrow(p,rb,mix(rb,fork,.6),fork,smoothstep(.5,1.,rootG),.007));
    }
    }
    if(upper&&lg>.001&&p.y>.37&&p.y<1.05&&abs(wp.x)<.68){
        float c0=lsEllipse(wp,vec2(-.33,.68),vec2(.27,.17));
        float c1=lsEllipse(wp,vec2(-.15,.81),vec2(.25,.18));
        float c2=lsEllipse(wp,vec2(.13,.82),vec2(.25,.18));
        float c3=lsEllipse(wp,vec2(.33,.68),vec2(.27,.17));
        float c4=lsEllipse(wp,vec2(.015,.635),vec2(.29,.19));
        float c5=lsEllipse(wp,vec2(-.19,.53),vec2(.20,.13));
        float c6=lsEllipse(wp,vec2(.19,.54),vec2(.20,.13));
        canopyField=min(min(c0,c1),min(c2,c3));
        canopyField=min(canopyField,min(min(c4,c5),c6));
        float edgeNoise=(noise2(wp*vec2(27.,35.))-.5)*.032+.010*sin(wp.x*31.+wp.y*19.);
        canopy=lsInk(canopyField+edgeNoise,aa)*lg*live;
        if(p.y>.48&&canopy>.001)leafField=uQuality>.5?.64*noise2(wp*21.)+.36*noise2(wp*43.):noise2(wp*24.);
    }

    float leafMark=0.,leafVein=0.,leafShadow=0.,clusterTone=.5,leafHue=.5;
    if(canopy>.001){
        vec2 lp=wp*vec2(28.,38.),cell=floor(lp),f=fract(lp)-.5;
        float h=h2(cell);vec2 jitter=vec2(h2(cell+vec2(11.,7.)),h2(cell+vec2(3.,19.)))-.5;vec2 lf=rot((h-.5)*2.8)*(f-jitter*.22);
        float leafShape=1.-smoothstep(.18,.32,length(lf*vec2(.82,1.58)));
        leafMark=leafShape*step(.28,h);
        leafVein=exp(-abs(lf.x)*34.)*(1.-smoothstep(.014,.18,abs(lf.y)))*leafMark;
        leafShadow=(1.-leafMark)*smoothstep(.48,.84,noise2(wp*vec2(18.,25.)));
        clusterTone=noise2(wp*vec2(16.,22.));leafHue=h2(cell+vec2(31.,17.));
    }
    float lit=sat(.46-wp.x*.47+wp.y*.53+leafField*.24+(clusterTone-.5)*.28+(leafHue-.5)*.10);
    vec3 foliage=mix(vec3(.004,.026,.019),vec3(.17,.34,.060),lit);
    foliage=mix(foliage,vec3(.22,.39,.074),leafHue*.34);
    foliage*=.68+.44*leafField+.52*leafMark;
    foliage+=vec3(.24,.19,.055)*leafVein*.48;
    foliage-=vec3(.030,.043,.018)*leafShadow;
    foliage+=vec3(.18,.13,.030)*exp(-abs(canopyField)*48.)*lit;

    float rootHair=10.;
    if(lower){
        for(int i=0;i<8;i++){
            float k=float(i),side=mod(k,2.)*2.-1.;
            vec2 a=base+vec2(side*(.105+.065*mod(k,3.)),-.12-.036*floor(k*.25));
            vec2 b=a+vec2(side*(.095+.065*h2(vec2(k,4.))),-.075-.10*h2(vec2(k,7.)));
            float g=smoothstep(.12+.015*mod(k,3.),.54+.025*mod(k,4.),t);
            rootHair=min(rootHair,lsTaper(p,a,mix(a,b,g),.0028,.00045));
        }
    }
    float hairMask=lsInk(rootHair,aa)*soil*live;
    c=mix(c,vec3(.145,.067,.027),hairMask*.88);
    float rootMask=lsInk(roots,aa)*soil*live;
    float rootEdge=lsInk(roots+.006,aa);
    vec3 rootColor=mix(vec3(.105,.045,.018),vec3(.34,.17,.050),rootEdge);
    rootColor*=.78+.38*noise2(p*vec2(55.,23.));
    c=mix(c,rootColor,rootMask);
    float bark=lsInk(wood,aa)*(1.-soil)*live;
    float grain=noise2(wp*vec2(88.,17.));
    float barkLine=sin(wp.x*118.+wp.y*17.+noise2(wp*31.)*3.);
    vec3 barkColor=vec3(.044,.020,.010)+vec3(.12,.061,.022)*grain;
    barkColor+=vec3(.025,.018,.009)*smoothstep(.35,.92,barkLine);
    float barkRim=lsInk(wood-.005,aa)-lsInk(wood+.005,aa);
    barkColor+=vec3(.065,.038,.014)*barkRim;
    c=mix(c,barkColor,bark);
    c=mix(c,foliage,canopy*(1.-soil)*.97);

    float crust=exp(-abs(p.y-horizon)*62.);
    c+=crust*mix(vec3(.045,.022,.010),vec3(.085,.14,.024),life);
    if(abs(p.y-horizon)<.10){
        float cellX=floor(p.x*52.),x=fract(p.x*52.)-.5,rn=h2(vec2(cellX,17.));
        float y=p.y-horizon,bladeH=(.024+.048*rn)*life;
        float blade=1.-smoothstep(.035,.12,abs(x-.19*sin(y*22.+rn*5.+phase*1.6)));
        blade*=smoothstep(0.,aa,y)*(1.-smoothstep(bladeH-aa,bladeH+aa,y))*step(.31,rn);
        c=mix(c,vec3(.045,.12,.018)+vec3(.10,.09,.012)*rn,blade*life);
    }

    float fall=smoothstep(.86,.986,t),flight=smoothstep(.86,.885,t)*(1.-smoothstep(.986,1.,t));
    vec2 seedPos=vec2(.29*(1.-fall)+.030*sin(fall*PI*3.)*(1.-fall),mix(.56,-.305,fall));
    vec2 seedLocal=rot(-.48+sin(fall*PI*4.)*.48)*(p-seedPos);
    float seedD=(length(seedLocal/vec2(.038,.021))-1.)*.021;
    float seedBody=lsInk(seedD,aa)*flight;
    float seedLife=sat((1.-smoothstep(.10,.24,t))+smoothstep(.94,.99,t));
    vec2 rest=rot(-.48)*(p-vec2(0.,-.305));
    float restD=(length(rest/vec2(.047,.026))-1.)*.026;
    float resting=lsInk(restD,aa)*sat(seedLife);
    float seedRidge=exp(-abs(seedLocal.y+seedLocal.x*.16)*180.)*(1.-smoothstep(.012,.032,abs(seedLocal.x)));
    vec3 seedColor=vec3(.70,.34,.065)+vec3(.22,.15,.035)*sat(.5-seedLocal.x*5.);
    c=mix(c,seedColor,seedBody);
    c+=vec3(.18,.085,.018)*seedRidge*flight;
    c=mix(c,vec3(.64,.32,.055),resting);
    c+=vec3(.22,.095,.016)*exp(-dot(rest,rest)*180.)*sat(seedLife);

    float motes=0.;
    if(p.y>-.12&&p.y<.98){
        for(int i=0;i<5;i++){
            float k=float(i);vec2 q=vec2(h2(vec2(k,3.))-0.5,h2(vec2(k,9.))*.58-.05);
            q.x+=.10*sin(phase*.24+k*2.1);q.y+=.018*sin(phase*.51+k);
            float d=length(p-q);motes+=exp(-d*d*26000.)*(.18+.22*life);
        }
    }
    c+=motes*vec3(.18,.13,.055);
    c*=1.-.14*smoothstep(.65,2.4,dot(p,p));
    color=vec4(tone(c),1.);
}
