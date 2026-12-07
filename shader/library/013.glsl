// Impossible Architecture — opposing folded flights in a periodic stone arcade.
float iaFold(float z){return 3.-abs(mod(z+3.,12.)-6.);}
float iaStairs(vec3 p,float side){
    float z=iaFold(p.z), y=p.y*side;
    float ramp=abs(y-.52*z)/1.127;
    float lateral=abs(p.x-side*1.65)-.832;
    // Far from the folded flight, a plane/slab bound avoids unnecessary box evaluations.
    if(ramp>.42 || lateral>.55) return max(ramp-.24,lateral);
    float k=clamp(floor((z+3.)/.5),0.,11.);
    float d=100.;
    for(int i=-1;i<=1;i++){
        float j=clamp(k+float(i),0.,11.), c=-2.75+.5*j;
        d=min(d,sdBox(vec3(p.x-side*1.65,y-.52*c,z-c),vec3(.81,.105,.247))-.022);
    }
    return d*.8;
}
// A cross-flight links the opposing stair runs at one end of the folded period.
float iaBridge(vec3 p){
    float z=mod(p.z+3.,12.)-6.;
    float ramp=abs(p.y-.86*p.x)/1.319;
    float bound=max(abs(z)-.47,max(abs(p.x)-1.814,ramp-.22));
    if(bound>.35) return bound;
    float k=clamp(floor((p.x+1.8)/.36),0.,9.);
    float d=100.;
    for(int i=-1;i<=1;i++){
        float j=clamp(k+float(i),0.,9.), x=-1.62+.36*j;
        d=min(d,sdBox(vec3(p.x-x,p.y-.86*x,z),vec3(.178,.105,.44))-.016);
    }
    return d*.8;
}
float scene(vec3 p){
    float d=min(min(iaStairs(p,1.),iaStairs(p,-1.)),iaBridge(p));
    float z=mod(p.z+3.,6.)-3.;
    vec3 q=vec3(abs(p.x)-2.67,p.y,z);
    d=min(d,sdBox(q,vec3(.18,2.85,.20))-.025);
    d=min(d,sdBox(vec3(abs(p.x)-2.67,abs(p.y)-2.7,p.z),vec3(.22,.16,100.))-.015);
    d=min(d,sdBox(vec3(p.x,abs(p.y)-2.7,z),vec3(2.7,.14,.19))-.02);
    return d;
}
vec3 surfaceColor(vec3 p,vec3 n,vec3 v){
    bool frame=abs(p.x)>2.48 || abs(p.y)>2.48;
    float grain=noise3(vec3(p.xy*6.,iaFold(p.z)*6.));
    vec3 base=frame?vec3(.20,.27,.29):vec3(.75,.59,.36);
    float joint=smoothstep(.008,.027,abs(fract(p.z*.5+.5)-.5));
    base*=mix(.72,1.,joint)*(.92+.16*grain);
    float edge=abs(fract(p.x*2.)-.5);
    float band=smoothstep(.36,.40,edge)*(1.-smoothstep(.44,.48,edge));
    base=mix(base,base*vec3(.65,.74,.77),band*.25*abs(n.y));
    // Warm light from each arcade bay; cool bounce from the opposite flight.
    vec3 delta=vec3(-1.8-p.x,2.25-p.y,1.1*cos(p.z*PI/3.));
    vec3 L=normalize(delta+vec3(.0001));
    float diff=sat(dot(n,L));
    float ao=sat(.45+.55*scene(p+n*.23)/.23);
    vec3 light=base*(vec3(.13,.23,.32)+vec3(1.6,1.12,.62)*diff)*ao;
    light+=base*vec3(.12,.35,.52)*sat(dot(n,normalize(vec3(.7,-.6,.5))));
    light+=vec3(.17,.11,.04)*pow(1.-sat(dot(n,v)),3.)*ao;
    return light;
}
void mainImage(out vec4 color,in vec2 px){
    vec2 uv=(2.*px-uResolution)/max(uResolution.x,uResolution.y);
    float t=mod(uTime,60.)*.20;
    float phase=t*PI/6.;
    vec3 ro=vec3(.18*sin(phase),.60+.09*cos(phase),-2.7+t);
    uv=rot(.035*sin(phase))*uv;
    vec3 rd=camera(ro,ro+vec3(.13*sin(phase),-.24,5.),uv,1.25);
    vec3 bg=mix(vec3(.008,.018,.035),vec3(.035,.085,.115),sat(rd.y*.5+.5));
    vec3 c=traceScene(ro,rd,bg);
    float vignette=1.-.26*sat(dot(uv,uv));
    color=vec4(tone(c*vignette),1.);
}
