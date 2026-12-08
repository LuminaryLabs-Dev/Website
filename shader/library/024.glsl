// Phantom Flame: a spectral plume of braided heat ribbons and rising ghostly threads.
float density(vec3 p){
    float h=(p.y+1.20)/2.40;
    if(h<=0. || h>=1.) return 0.;
    float t=uTime;
    float lift=smoothstep(.02,.47,h);
    vec2 axis=lift*vec2(.22*sin(5.6*h-1.30*t)+.095*sin(12.2*h-.78*t),.13*cos(6.7*h-1.12*t));
    vec2 q=p.xz-axis;
    float baseRadius=.036+.535*pow(1.-h,.78);
    float radial=length(q);
    if(radial/baseRadius>1.68) return 0.;
    float safeX=abs(q.x)<1.e-5?(q.x<0.?-1.e-5:1.e-5):q.x;
    float a=atan(q.y,safeX);
    vec3 flow=vec3(q.x*5.65+.15*sin(7.8*h-1.45*t),p.y*3.25-1.62*t,q.y*5.65);
    float n=fb3(flow);
    float phase=3.12*a+12.1*h-1.96*t+4.55*n;
    float ridge=.5+.5*cos(phase);
    float radius=baseRadius*(1.0+.15*(ridge-.5)+.06*(n-.5));
    float r=radial/radius;
    float sheetRadius=.445+.18*(ridge-.5)+.10*(n-.43);
    float shell=exp(-22.*(r-sheetRadius)*(r-sheetRadius));
    float ridges=ridge*ridge*ridge*ridge;
    float core=exp(-10.8*r*r)*(.34+.66*n);
    float skirt=1.-smoothstep(.61,1.24,r+.30*(n-.42));
    float veilDistance=r-(.82+.08*(ridge-.5)+.06*(n-.5));
    float veil=exp(-22.*veilDistance*veilDistance);
    float filaments=pow(.5+.5*cos(phase*2.08+6.9*n),5.);
    float envelope=smoothstep(0.,.105,h)*(1.-smoothstep(.89,1.,h));
    return envelope*skirt*(4.65*shell*(.14+.86*ridges)+2.45*core+.65*smoothstep(.25,.68,n)+1.40*veil*filaments);
}
vec3 emission(vec3 p,float d){
    float h=sat((p.y+1.2)/2.4);
    float hot=sat(d*.39);
    vec3 blue=mix(vec3(.006,.024,.25),vec3(.12,.95,4.2),hot);
    vec3 violet=mix(vec3(.16,.008,.39),vec3(1.55,.45,2.9),hot);
    vec3 amber=mix(vec3(1.38,.078,.010),vec3(5.8,2.15,.32),hot);
    vec3 cool=mix(blue,violet,smoothstep(.20,.53,h));
    return mix(cool,amber,smoothstep(.49,.81,h));
}
void mainImage(out vec4 color,in vec2 px){
    vec2 q=uvp(px);
    float aspect=uResolution.x/max(1.,uResolution.y);
    float framing=mix(.72,1.,smoothstep(.54,1.12,aspect));
    vec2 view=q*framing;
    vec3 ro=vec3(0,0,-3.0),rd=normalize(vec3(view,1.95));
    float halo=exp(-2.25*dot(view,view));
    vec3 bg=vec3(.0025,.0045,.014)+star(q*63.)*.12;
    bg+=vec3(.008,.015,.048)*halo;
    color=vec4(tone(integrateVolume(ro,rd,bg)),1.);
}
