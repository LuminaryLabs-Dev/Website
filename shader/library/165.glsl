vec3 polarSky(vec3 rd){
    vec3 zenith=vec3(.035,.070,.12);
    vec3 horizon=vec3(.31,.45,.50);
    float skyMix=smoothstep(-.095,.60,rd.y);
    vec3 c=mix(horizon,zenith,skyMix);
    vec2 glowUV=vec2((rd.x+.36)*2.0,(rd.y-.012)*8.0);
    float glow=exp(-dot(glowUV,glowUV));
    c+=vec3(.095,.085,.064)*glow;
    float haze=exp(-abs(rd.y)*24.);
    return mix(c,vec3(.39,.52,.55),haze*.10);
}
float polarSmokeDensity(vec3 q,float t){
    float h=max(q.y,0.);
    float warp=sin(q.z*.70+q.y*1.25-t*.13)*.18;
    vec3 p=vec3(q.x*1.42+warp,q.y*2.55,q.z*1.05-t*.26);
    float n=noise3(p);
    float curl=sin(q.x*2.15+q.z*1.55+q.y*2.35+t*.12);
    float field=n+.13*curl;
    float cloud=smoothstep(.49,.78,field);
    float wisps=smoothstep(.67,.90,field);
    float center=.30+.20*sin(q.z*.55+q.x*.32+t*.025);
    float lower=1.-smoothstep(.12,.70,abs(h-center));
    float upper=1.-smoothstep(.16,.78,abs(h-center-.78));
    return (cloud*lower*.95+wisps*upper*.32)*1.08;
}
void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=uvp(pixel);
    vec3 rd=normalize(vec3(p.x*.94,p.y*.62-.105,1.));
    vec3 ro=vec3(0.,.78,-2.);
    float t=uTime;
    vec3 bg=polarSky(rd);
    vec3 lightDir=normalize(vec3(-.28,.11,.95));
    float seaT=min(38.,-ro.y/min(rd.y,-.018));
    vec3 seaPoint=ro+rd*seaT;
    float seaHaze=1.-exp(-seaT*.060);
    float swell=sin(seaPoint.z*1.02+sin(seaPoint.x*.68+t*.075)*1.12-t*.25);
    float ripple=sin(seaPoint.z*2.85+seaPoint.x*.92+t*.34);
    float waterNoise=noise2(seaPoint.xz*vec2(.38,1.62)+vec2(t*.06,-t*.13));
    float wave=swell*.62+ripple*.13+(waterNoise-.5)*.10;
    float crest=smoothstep(.48,.88,wave);
    vec3 sea=mix(vec3(.004,.020,.035),vec3(.15,.27,.31),seaHaze);
    sea+=wave*vec3(.008,.014,.018);
    sea+=crest*vec3(.045,.070,.075)*exp(-seaT*.04);
    float glint=pow(max(0.,dot(reflect(-lightDir,vec3(0.,1.,0.)),-rd)),46.);
    sea+=glint*vec3(.13,.18,.18)*exp(-seaT*.045);
    float seaMask=1.-smoothstep(-.040,.030,rd.y);
    bg=mix(bg,sea,seaMask);
    vec3 acc=vec3(0.);
    float trans=1.;
    int count=uQuality>.5?26:18;
    float ds=9.0/float(count);
    float g=.32;
    float mu=dot(rd,lightDir);
    float phase=(1.-g*g)/(4.*PI*pow(max(.08,1.+g*g-2.*g*mu),1.5));
    for(int i=0;i<32;i++){
        if(i>=count)break;
        float l=.24+(float(i)+.5)*ds;
        vec3 q=ro+rd*l;
        if(q.y<-.04)break;
        float density=polarSmokeDensity(q,t*.55);
        float extinction=density*1.08;
        float a=1.-exp(-extinction*ds);
        float heightTint=sat(q.y*.58);
        vec3 ambient=mix(vec3(.045,.085,.12),vec3(.13,.21,.25),heightTint);
        vec3 key=vec3(.76,.87,.90)*(phase*3.35);
        vec3 scatter=ambient+key;
        acc+=trans*a*scatter;
        trans*=1.-a;
        if(trans<.01)break;
    }
    vec3 result=acc+trans*bg;
    color=vec4(tone(result*1.12),1.);
}
