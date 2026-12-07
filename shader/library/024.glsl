// Phantom Flame: a sculpted spectral fire with twisted emissive sheets.
float density(vec3 p){
    float h=(p.y+1.20)/2.40;
    if(h<=0. || h>=1.) return 0.;
    float t=uTime;
    // A quiet base anchors progressively more mobile, upward-curling tips.
    float lift=smoothstep(.02,.48,h);
    vec2 axis=lift*vec2(.23*sin(6.*h-1.5*t)+.10*sin(12.*h-.82*t),.14*cos(7.*h-1.18*t));
    vec2 q=p.xz-axis;
    float radius=.032+.53*pow(1.-h,.80);
    float r=length(q)/radius;
    if(r>1.65) return 0.;
    vec3 flow=vec3(q.x*5.8,p.y*3.4-t*1.85,q.y*5.8);
    float n=fb3(flow);
    float ax=abs(q.x)<1.e-6 ? (q.x<0. ? -1.e-6 : 1.e-6) : q.x;
    float a=atan(q.y,ax);
    float phase=3.*a+13.*h-2.2*t+5.*n;
    float ridges=pow(.5+.5*cos(phase),3.);
    float sheetRadius=.47+.18*sin(phase)+.30*(n-.36);
    float sheetDistance=r-sheetRadius;
    float shell=exp(-23.*sheetDistance*sheetDistance);
    float core=exp(-12.*r*r)*(.30+.70*n);
    float skirt=1.-smoothstep(.61,1.22,r+.33*(n-.4));
    float envelope=smoothstep(0.,.11,h)*(1.-smoothstep(.83,1.,h));
    // A thin outer veil curls around the brighter ribbons.
    float veilDistance=r-(.81+.12*sin(phase+1.7));
    float veil=exp(-28.*veilDistance*veilDistance);
    float filaments=pow(.5+.5*cos(phase*2.+7.*n),4.);
    return envelope*skirt*(5.2*shell*(.18+.82*ridges)+2.5*core+.85*smoothstep(.25,.67,n)+1.65*veil*filaments);
}
vec3 emission(vec3 p,float d){
    float h=sat((p.y+1.2)/2.4);
    float hot=sat(d*.43);
    vec3 blue=mix(vec3(.012,.055,.65),vec3(.10,1.15,4.9),hot);
    vec3 violet=mix(vec3(.28,.025,.58),vec3(1.55,.42,2.4),hot);
    vec3 amber=mix(vec3(1.65,.16,.022),vec3(5.5,2.15,.34),hot);
    return mix(mix(blue,violet,smoothstep(.25,.54,h)),amber,smoothstep(.49,.79,h));
}
void mainImage(out vec4 color,in vec2 px){
    vec2 q=uvp(px);
    float aspect=uResolution.x/max(1.,uResolution.y);
    float framing=mix(.68,1.,smoothstep(.50,1.,aspect));
    vec2 view=q*framing;
    vec3 ro=vec3(0,0,-3.0),rd=normalize(vec3(view,1.95));
    vec3 bg=vec3(.0025,.0045,.014)+star(q*63.)*.12;
    bg+=vec3(.007,.012,.036)*exp(-2.4*dot(view,view));
    color=vec4(tone(integrateVolume(ro,rd,bg)),1.);
}
