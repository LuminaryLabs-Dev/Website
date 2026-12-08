float gsRing(float r,float center,float width){return 1.-smoothstep(width*.42,width,abs(r-center));}
void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=uvp(pixel);
    float t=uTime;
    vec2 q=rot(t*.014)*p;
    float r=length(q),a=atan(q.y,q.x),phase=t*.11;
    float detail=mix(.72,1.,clamp(uQuality,0.,1.));

    float warp=.010*sin(12.*a+phase)+.0035*sin(24.*a-phase*.5);
    float rr=r+warp*smoothstep(.10,.23,r);
    float p1=(64.+8.*detail)*rr+2.7*sin(12.*a+phase)+.85*sin(24.*a-phase*.5);
    float p2=(52.+7.*detail)*rr-2.1*sin(10.*a-phase*.7)+.65*sin(20.*a+phase*.35);
    float p3=(16.+2.*detail)*a+2.8*sin(6.*a+phase*.4)+(20.+4.*detail)*r;
    float micro=sin((128.+40.*detail)*r+1.4*sin(24.*a-phase*.4));
    float s1=sin(p1),s2=sin(p2),s3=sin(p3);

    float annular=smoothstep(.135,.195,r)*(1.-smoothstep(.66,.715,r));
    float height=(.0072*s1+.0043*s2+.0020*s3+.0011*detail*micro)*annular;
    vec2 grad=vec2(dFdx(height),dFdy(height))*(.5*min(uResolution.x,uResolution.y));
    vec3 n=normalize(vec3(-grad*1.30,1.));
    float weave=.5+.5*s3;
    vec3 base=mix(vec3(.09,.12,.16),vec3(.78,.83,.88),.38+.42*weave);
    vec3 c=tone(studio(base,.975,.235,n,vec3(0.,0.,1.)));

    float groove1=1.-smoothstep(.035,.17,abs(s1));
    float groove2=1.-smoothstep(.035,.16,abs(s2));
    float microGroove=1.-smoothstep(.04,.18,abs(micro));
    float grooves=(groove1*.46+groove2*.24+microGroove*.10*detail)*annular;
    c=mix(c,c*vec3(.30,.37,.43),grooves);
    float bevel=1.-smoothstep(.04,.22,abs(abs(s1)-.22));
    c+=vec3(.035,.043,.052)*bevel*annular;

    float sweep=pow(max(0.,cos(a-t*.17+.65)),32.)*annular;
    float sweep2=pow(max(0.,cos(a-t*.17-1.75)),52.)*annular*.42;
    c+=vec3(.15,.18,.21)*(sweep+sweep2);

    float rings=gsRing(r,.782,.0038)*.72+gsRing(r,.758,.0024)*.55+gsRing(r,.739,.0018)*.90+gsRing(r,.706,.0020)*.56+gsRing(r,.684,.0018)*.72+gsRing(r,.665,.0016)*.48;
    c+=rings*vec3(.22,.25,.28);
    float goldRim=gsRing(r,.782,.0015)+gsRing(r,.706,.0011);
    c+=goldRim*vec3(.20,.145,.075);
    float ticks=(1.-smoothstep(.035,.13,abs(sin(36.*a))))*gsRing(r,.174,.010);
    c+=ticks*vec3(.14,.12,.085);

    float center=1.-smoothstep(.137,.151,r);
    float centerPattern=.5+.5*cos(24.*a+2.5*sin(6.*a+phase*.6)+48.*r);
    vec3 core=mix(vec3(.045,.064,.083),vec3(.42,.49,.55),.26+.54*centerPattern);
    core*=.92+.08*cos(32.*r-phase*.3);
    c=mix(c,core,center);
    float centerRings=gsRing(r,.126,.0032)*.85+gsRing(r,.108,.0024)*.72+gsRing(r,.084,.0021)*.58+gsRing(r,.062,.0018)*.72;
    c+=centerRings*vec3(.27,.31,.35);
    float centerStar=pow(max(0.,cos(12.*a+phase*.5)),12.)*gsRing(r,.083,.025);
    c+=centerStar*vec3(.12,.15,.18);

    float disc=1.-smoothstep(.795,.805,r);
    vec3 bg=vec3(.009,.014,.022)+.007*exp(-r*2.4);
    c=mix(bg,c,disc);
    float outerRim=gsRing(r,.824,.0052);
    float outerGold=gsRing(r,.824,.0018);
    float outerShadow=(1.-smoothstep(.004,.030,abs(r-.805)))*smoothstep(.805,.84,r);
    c+=outerRim*vec3(.34,.28,.19)+outerGold*vec3(.19,.14,.075)-outerShadow*vec3(.012,.015,.019);
    color=vec4(clamp(c,0.,1.),1.);
}