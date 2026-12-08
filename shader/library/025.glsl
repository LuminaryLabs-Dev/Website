// Uneven coral crowns with translucent veils, luminous veins and drifting tendrils.
float mainBloomDensity(vec3 p){
    vec3 q=p-vec3(0.,.02,.40+.035*sin(uTime*.16));
    float tilt=.13*sin(uTime*.12+.35);
    q.xz=vec2(q.x+tilt*q.z,q.z-tilt*q.x);
    q.yz=vec2(q.y-.085*q.z,q.z+.085*q.y);
    float r=length(q.xy);
    float a=atan(q.y,q.x+.0001);
    float n=noise2(q.xy*2.4+vec2(.25,uTime*.035));
    float phase=uTime*.14+.35;
    float lobes=cos(5.*a+.48*sin(3.*a+phase)+.18*(n-.5))+.22*cos(8.*a-.16+uTime*.07);
    float rim=(.43+.14*lobes+.032*sin(11.*a+.14+uTime*.09))*(1.+.035*sin(uTime*.58+.35));
    float fold=.095*sin(5.*a+phase)+.038*sin(9.*a-.07-uTime*.11);
    float radial=r-rim,depth=q.z-fold;
    float membrane=exp(-radial*radial*28.-depth*depth*9.);
    float ray=abs(sin(5.*a+phase+.12*sin(2.*a)));
    float vein=exp(-ray*ray*125.-(r-.31)*(r-.31)*5.-q.z*q.z*17.)*smoothstep(.13,.25,r)*(1.-smoothstep(.47,.61,r));
    float endRadius=.84+.10*cos(5.*a+.35);
    float reach=smoothstep(.34,.52,r)*(1.-smoothstep(endRadius,endRadius+.22,r));
    float curve=q.z-.16*sin(7.*r+phase*1.5)-.05*cos(5.*a+.35);
    float tendril=exp(-ray*ray*48.-curve*curve*18.)*reach;
    float stemMask=smoothstep(-1.28,-.96,q.y)*(1.-smoothstep(-.07,.10,q.y));
    float stemX=.032*sin(q.y*2.8+phase),stemZ=.03*sin(q.y*3.8+phase*.9);
    float stem=exp(-(q.x-stemX)*(q.x-stemX)*72.-(q.z-stemZ)*(q.z-stemZ)*55.)*stemMask;
    float heart=exp(-r*r*13.-q.z*q.z*12.);
    return (1.30*membrane+.95*vein+1.60*tendril+.72*stem+.55*heart);
}
float satelliteBloom(vec3 p,vec3 center,float scale,float seed){
    vec3 q=(p-center)/scale;
    float r=length(q.xy);
    float a=atan(q.y,q.x+.0001);
    float phase=uTime*.12+seed;
    float lobes=cos(5.*a+phase)+.20*cos(8.*a-seed*.4);
    float rim=.43+.14*lobes;
    float fold=.075*sin(5.*a+phase);
    float radial=r-rim,depth=q.z-fold;
    float membrane=exp(-radial*radial*20.-depth*depth*7.5);
    float ray=abs(sin(5.*a+phase));
    float reach=smoothstep(.34,.52,r)*(1.-smoothstep(.88,1.12,r));
    float tendril=exp(-ray*ray*42.-q.z*q.z*12.)*reach;
    float core=exp(-r*r*7.-q.z*q.z*6.);
    return 1.45*membrane+1.25*tendril+.48*core;
}
float density(vec3 p){
    float left=satelliteBloom(p,vec3(-1.13,-.32,1.16+.045*sin(uTime*.13+1.)),.64,2.15);
    float right=satelliteBloom(p,vec3(1.12,.32,1.54+.04*cos(uTime*.15)),.60,4.1);
    float drift=noise2(p.xy*1.9+vec2(p.z*1.05,uTime*.022));
    float marineSnow=max(0.,drift-.70)*.20*exp(-dot(p,p)*.14);
    return mainBloomDensity(p)+left+right+marineSnow;
}
vec3 emission(vec3 p,float d){
    float hot=sat(d*.42);
    float current=.5+.5*sin(4.4*p.x+2.8*p.y-1.9*p.z+uTime*.38);
    float depth=sat(.5+.34*p.y-.07*p.z);
    vec3 abyss=vec3(.002,.012,.058),cobalt=vec3(.006,.10,.34),cyan=vec3(.012,.55,.98),jade=vec3(.045,.98,.74),orchid=vec3(.11,.07,.38);
    vec3 c=mix(abyss,cobalt,smoothstep(.035,.58,hot));
    c=mix(c,cyan,smoothstep(.24,.80,hot));
    c=mix(c,jade,.20*smoothstep(.38,.94,current));
    c=mix(c,orchid,.09*smoothstep(.72,.99,depth));
    return c*(.60+.92*hot)*(.90+.10*sin(uTime*1.08+2.4*p.x-1.8*p.y));
}
void mainImage(out vec4 color,in vec2 px){
    vec2 q=uvp(px);
    float depth=sat(.5+.5*q.y);
    float shaftA=pow(max(0.,1.-abs(q.x+.34+.12*sin(q.y*1.9-uTime*.065))),11.);
    float shaftB=pow(max(0.,1.-abs(q.x-.72+.08*sin(q.y*2.1-uTime*.05))),16.);
    float caustic=.5+.5*sin(q.x*6.1+1.8*sin(q.y*2.2-uTime*.075))*sin(q.y*7.1+uTime*.085);
    caustic=caustic*caustic*caustic;
    vec3 bg=mix(vec3(.0005,.002,.012),vec3(.0015,.010,.030),depth);
    bg+=vec3(.016,.067,.10)*shaftA*(.42+.58*depth);
    bg+=vec3(.009,.036,.058)*shaftB;
    bg+=vec3(.007,.028,.047)*caustic;
    bg+=vec3(.006,.014,.036)*exp(-dot(q,q)*.23);
    bg+=star(q*59.)*.11+star(q*103.)*.025;
    vec3 ro=vec3(0,.015,-2.65),rd=normalize(vec3(q,1.68));
    color=vec4(tone(integrateVolume(ro,rd,bg)),1.);
}
