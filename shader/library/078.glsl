// Lantern Estuary — pass 3: final atmospheric polish, perspective-safe procession and analytic water lighting.
float estuaryRidge(float x,float layer){
    float l=layer;
    float base=.355-l*.112;
    float broad=.064*sin(x*(1.02+l*.18)+l*2.2)+.033*sin(x*(3.0+l*.29)-l*1.65);
    float crag=.017*sin(x*(7.8+l*.65)+l*4.1)*sin(x*1.9-l*.7);
    float shoulder=.026*sin(x*1.45+l*2.8)*cos(x*2.25-l*1.2);
    return base+broad+crag+shoulder;
}
vec3 estuarySky(vec2 p,float t){
    float h=sat(p.y*.5+.5);
    vec3 c=mix(vec3(.008,.026,.071),vec3(.265,.175,.235),pow(h,.88));
    float horizon=exp(-abs(p.y-.055)*4.1);
    c=mix(c,vec3(.74,.335,.185),horizon*.88);
    c+=vec3(.24,.085,.030)*(1./(1.+dot((p-vec2(.28,.24))*vec2(.82,1.7),(p-vec2(.28,.24))*vec2(.82,1.7))*9.));
    vec2 sunP=vec2(.35,.57);float sd=length(p-sunP);
    c+=vec3(1.,.43,.13)*(1./(1.+sd*sd*24.))*.34;
    c+=vec3(.62,.22,.075)*(1./(1.+sd*sd*169.))*.16;
    float disc=1.-smoothstep(.142,.149,sd);
    vec3 sun=mix(vec3(1.,.72,.41),vec3(1.,.93,.73),sat(.5+.5*(p.y-sunP.y)/.15));
    sun*=.985+.015*sin(p.x*19.+p.y*13.);
    c=mix(c,sun,disc);
    // Soft wind-sheared cloud banks with a fine, restrained edge texture.
    float cloudNoise=.5+.5*sin(p.x*4.6+sin(p.x*2.4+t*.008)*1.6+p.y*5.2+2.4);
    float cloudWarp=.018*sin(p.x*2.8+t*.012)+.020*(cloudNoise-.5);
    float cloudA=(1.-smoothstep(.020,.082,abs(p.y-(.405+cloudWarp))))*smoothstep(.43,.62,cloudNoise);
    float cloudB=(1.-smoothstep(.014,.060,abs(p.y-(.285-cloudWarp*.7))))*smoothstep(.47,.66,cloudNoise);
    float cloudC=(1.-smoothstep(.012,.044,abs(p.y-(.485+cloudWarp*1.4))))*smoothstep(.54,.70,cloudNoise);
    c=mix(c,vec3(.57,.285,.225),cloudA*.48);
    c=mix(c,vec3(.48,.225,.195),cloudB*.38);
    c=mix(c,vec3(.62,.345,.255),cloudC*.28);
    // Four ridgelines move from violet distance into deep estuary silhouettes.
    for(int j=0;j<4;j++){
        float l=float(j);float ridge=estuaryRidge(p.x,l);
        vec3 col=mix(vec3(.255,.205,.27),vec3(.012,.050,.068),l/3.);
        float mask=1.-smoothstep(ridge-.003,ridge+.003,p.y);
        c=mix(c,col,mask);
        float rim=(1.-smoothstep(0.,.009,abs(p.y-ridge)));
        c+=vec3(.19,.078,.033)*rim*(1.-l*.21);
        float stratum=sin((p.y-ridge)*178.+p.x*4.3+l*1.8);
        c+=vec3(.030,.021,.024)*mask*max(0.,stratum)*.13;
    }
    // Dispersed harbor lamps follow the far bank's irregular contour.
    float shore=estuaryRidge(p.x,3.);
    float lampField=.5+.5*sin(p.x*61.+sin(p.x*8.1)*2.7);
    float lampBand=exp(-abs(p.y-(shore+.019))*205.);
    float lamps=smoothstep(.94,.999,lampField)*lampBand;
    c+=vec3(1.,.43,.16)*lamps*.82;
    return c;
}
float estuaryHull(vec2 q){
    float taper=max(0.,1.-abs(q.x)/.072);
    return max(abs(q.x)-.072,abs(q.y+.002)-(.004+.014*taper));
}
void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=uvp(pixel);float t=uTime;float aspect=uResolution.x/max(1.,uResolution.y);
    vec3 c=estuarySky(p,t);
    float waterline=-.102+.009*sin(p.x*1.45+t*.065);
    if(p.y<waterline){
        float depth=sat((waterline-p.y)/.92);
        float warp=.009*sin(p.y*16.+p.x*2.2+t*.62)+.004*sin(p.y*37.-p.x*4.5-t*.75);
        float phaseA=p.y*73.+sin(p.x*4.1+t*.20)*2.2+t*.78;
        float phaseB=p.y*127.-p.x*7.6+sin(p.x*2.0-t*.13)*1.35-t*1.08;
        float waveA=.5+.5*sin(phaseA),waveB=.5+.5*sin(phaseB);
        float micro=.5+.5*sin(p.x*14.+p.y*23.+sin(p.x*3.1-p.y*5.2+t*.015)*2.);
        vec3 water=mix(vec3(.045,.078,.096),vec3(.007,.026,.049),pow(depth,.82));
        water+=vec3(.027,.047,.054)*(waveA-.48)*(.30+depth*.52);
        water+=vec3(.013,.025,.032)*(waveB-.5)*(.18+depth*.62);
        water+=vec3(.010,.019,.023)*(micro-.5)*(.32+depth*.42);
        float crest=pow(max(0.,waveA),14.)*(.42+.58*pow(max(0.,waveB),5.));
        water+=vec3(.10,.18,.19)*crest*(.10+.16*depth);
        // Analytic height-field normal gives the ripples directional, view-facing glints.
        float dhdx=cos(phaseA)*cos(p.x*4.1+t*.20)*.9-cos(phaseB)*.010;
        float dhdy=cos(phaseA)*.073+cos(phaseB)*.127;
        vec3 n=normalize(vec3(-dhdx*.040,-dhdy*.72,1.));
        vec3 l=normalize(vec3(-.34,.72,.61));
        float spec=pow(max(0.,dot(reflect(-l,n),vec3(0.,0.,1.))),22.);
        float fresnel=pow(1.-max(0.,n.z),5.);
        water+=vec3(.38,.58,.65)*spec*.11+vec3(.055,.12,.15)*fresnel*.32;
        // Broken golden reflection follows the sun's azimuth and narrows into the distance.
        float pathX=.35+.022*sin(p.y*7.1+t*.25)+warp*.7;
        float dx=abs(p.x-pathX);
        float path=exp(-dx*(11.+depth*8.))*(1./(1.+depth*1.45));
        float glint=exp(-dx*(40.+depth*16.))*pow(max(0.,waveA),9.)*(1./(1.+depth*1.9));
        float spark=exp(-dx*88.)*pow(max(0.,waveB),16.)*(1./(1.+depth*2.5));
        water+=vec3(.73,.32,.105)*path*.23+vec3(1.,.61,.27)*glint*.42+vec3(1.,.82,.49)*spark*.24;
        // Reflected sky bands add a cool counterpoint to the amber track.
        float skyLine=pow(max(0.,waveB),13.)*(1./(1.+depth));
        water+=vec3(.034,.092,.12)*skyLine*.20;
        float shoreBlend=smoothstep(waterline-.024,waterline,p.y);
        c=mix(water,c,shoreBlend*.55);
    }
    // Seven skiffs travel in an evenly spaced procession; the span adapts to portrait and square viewports.
    float span=max(.30,aspect*.78);
    for(int i=0;i<7;i++){
        float fi=float(i);
        float seed=.5+.5*sin(fi*12.9898+2.47);
        float phase=fract(fi/7.+t*.0062);
        float x=(phase*2.-1.)*span;
        float y=-.142-.112*(.5+.5*sin(fi*8.31+1.4));
        float scale=.94+.62*seed;
        vec2 q=(p-vec2(x,y))/scale;
        q=rot(.045*sin(t*.55+fi*2.0))*q;
        float hullD=estuaryHull(q);
        float hull=1.-smoothstep(-.0018,.002,hullD);
        c=mix(c,vec3(.010,.024,.033),hull);
        float gunwale=exp(-abs(hullD-.0012)*270.);
        c+=vec3(.47,.25,.12)*gunwale*.72;
        float deck=(1.-smoothstep(.0035,.0065,abs(q.y-.006)))*step(abs(q.x),.050);
        c=mix(c,vec3(.15,.091,.048),deck*.72);
        float cabinD=max(abs(q.x)-.019,abs(q.y-.014)-.009);
        float cabin=(1.-smoothstep(-.001,.002,cabinD))*step(.53,seed);
        c=mix(c,vec3(.025,.042,.047),cabin);
        float mast=seg(q,vec2(0.,.008),vec2(.002,.072));
        c=mix(c,vec3(.022,.036,.043),1.-smoothstep(.00055,.0018,mast));
        float rig=seg(q,vec2(-.027,.004),vec2(.002,.052));
        c=mix(c,vec3(.045,.052,.052),1.-smoothstep(.0007,.002,rig));
        float lanternD=length(q-vec2(.002,.070));
        float pulse=.84+.16*sin(t*2.0+fi*1.7);
        float glow=(1./(1.+lanternD*43.))*pulse;
        float core=1.-smoothstep(.0038,.0075,lanternD);
        c+=vec3(1.,.32,.065)*glow*.76+vec3(1.,.88,.58)*core;
        // Lantern reflections taper into broken vertical filaments; wakes spread from each bow.
        if(q.y<-.018){
            float rx=abs(q.x+.009*sin(q.y*70.+t*1.5+fi));
            float ripple=.5+.5*sin(q.y*116.+t*1.8+fi*1.1);
            float reflection=(1.-smoothstep(0.,.038,rx))*(1./(1.+abs(q.y)*10.))*(1.-smoothstep(-.052,-.018,q.y));
            float wakeArm=(1.-smoothstep(0.,.055,abs(q.x-.052*sin(q.y*17.-t*.35+fi))))*(1./(1.+abs(q.y)*12.5));
            c+=vec3(.82,.36,.13)*reflection*(.20+.28*ripple)+vec3(.20,.34,.37)*wakeArm*.16;
        }
    }
    // Foreground marsh grasses frame the lower corners and respond subtly to the breeze.
    if(p.y<-.56&&abs(p.x)>aspect*.53){
        for(int i=0;i<3;i++){
            float fi=float(i);float side=sign(p.x);float x=side*(aspect*.92-fi*.050-.018);
            float base=-.91+.026*sin(fi*2.2+side);
            float height=.15+.09*(.5+.5*sin(fi*7.7+side*2.));
            float bend=.024*sin(t*.48+fi*1.55+side);
            vec2 a=vec2(x,base),b=vec2(x+bend,base+height);
            float stem=seg(p,a,b);
            c=mix(c,vec3(.008,.022,.029),1.-smoothstep(.0016,.0034,stem));
            float leaf1=seg(p,b,b+vec2(side*.032,.014));
            float leaf2=seg(p,b+vec2(0.,-.035),b+vec2(-side*.027,-.006));
            c=mix(c,vec3(.020,.047,.046),1.-smoothstep(.001,.0028,min(leaf1,leaf2)));
            float seedHead=length(p-(b+vec2(side*.005,.009)));
            c+=vec3(.18,.105,.045)*(1.-smoothstep(0.,.075,seedHead))*.35;
        }
    }
    color=vec4(clamp(c,0.,1.),1.);
}
