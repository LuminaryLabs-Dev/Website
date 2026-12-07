// Fractal Metamorphosis — variable-power Mandelbulb with a periodic azimuth.
float morphPower(){return 5.+2.*sin(uTime*.21);}
vec3 morphMap(vec3 z,float r,float power,float radial){
    float polar=acos(clamp(z.z/r,-1.,1.))*power;
    float xy=length(z.xy);
    float az=xy>1e-7?atan(z.y,z.x):0.;
    float low=floor(power),blend=smoothstep(0.,1.,fract(power));
    vec2 a=vec2(cos(low*az),sin(low*az));
    vec2 dir=xy>1e-7?z.xy/xy:vec2(1,0);
    vec2 b=vec2(a.x*dir.x-a.y*dir.y,a.y*dir.x+a.x*dir.y);
    vec2 ph=mix(a,b,blend);
    // The azimuth is periodic. Fade the polar transverse component at the axis.
    float pole=smoothstep(0.,.16,xy/r);
    float endSign=cos(low*PI);float axial=z.z>=0.?1.:mix(endSign,-endSign,blend);
    return radial*vec3(sin(polar)*ph*pole,mix(axial,cos(polar),pole));
}
vec4 morphField(vec3 p){
    float power=morphPower();vec3 z=p;float dr=1.,r=length(z),trap=4.,tube=4.;
    for(int i=0;i<9;i++){
        r=length(z);if(r>2.5)break;
        trap=min(trap,r);tube=min(tube,length(z.xy));
        r=max(r,1e-6);
        float radial=pow(r,power-1.);
        dr=min(1e18,1.+(power+.35)*radial*dr);
        z=morphMap(z,r,power,radial*r)+p;
    }
    r=max(length(z),1e-6);
    return vec4(max(0.,.5*log(r)*r/max(dr,1.)),trap,tube,r);
}
float scene(vec3 p){return morphField(p).x;}
vec3 surfaceColor(vec3 p,vec3 n,vec3 v){vec4 f=morphField(p);
    float r=length(p),seed=exp(-2.3*f.y),groove=exp(-5.5*f.z);
    float strata=.5+.5*cos(12.*r+3.*p.z+2.*seed);
    vec3 deep=vec3(.055,.075,.18),teal=vec3(.09,.57,.57),violet=vec3(.55,.18,.55),gold=vec3(.95,.51,.20);
    vec3 base=mix(deep,teal,smoothstep(.20,.85,strata));
    base=mix(base,violet,smoothstep(.12,.55,seed)*(.45+.55*smoothstep(.25,.8,.5+.5*sin(r*9.+p.y*2.))));
    base=mix(base,gold,smoothstep(.35,.75,groove)*.75);
    float ao=0.;
    for(int i=1;i<=1;i++){float h=.045*float(i);ao+=max(0.,h-scene(p+n*h))/h;}
    ao=clamp(1.-.33*ao,.55,1.);
    vec3 c=studio(base,.27,.50,n,v)*ao;
    c+=vec3(.09,.21,.30)*pow(1.-sat(dot(n,v)),3.)*ao;
    return c;}
vec3 morphNormal(vec3 p,float e,vec3 v){
    vec3 k1=vec3(1,-1,-1),k2=vec3(-1,-1,1),k3=vec3(-1,1,-1),k4=vec3(1,1,1);
    vec3 g=k1*scene(p+k1*e)+k2*scene(p+k2*e)+k3*scene(p+k3*e)+k4*scene(p+k4*e);
    return length(g)>1e-8?normalize(g):v;
}
void mainImage(out vec4 color,in vec2 px){
    vec2 uv=uvp(px);vec3 ro=vec3(3.1*cos(uTime*.09),1.25+.12*sin(uTime*.21),3.1*sin(uTime*.09)),rd=camera(ro,vec3(0),uv,mix(1.48,1.98,smoothstep(3.2,5.,morphPower())));
    float radial=dot(uv,uv);
    vec3 bg=vec3(.003,.006,.018)+vec3(.018,.037,.055)*exp(-radial*1.8);
    bg+=vec3(.023,.009,.029)*exp(-dot(uv-vec2(-.35,.35),uv-vec2(-.35,.35))*2.5);
    vec3 c=bg;float b=dot(ro,rd),disc=b*b-dot(ro,ro)+1.85*1.85;
    if(disc>0.){
        float far=-b+sqrt(disc),t=max(0.,-b-sqrt(disc));
        int limit=uQuality>.5?80:48;
        for(int i=0;i<80;i++){
            if(i>=limit||t>far)break;
            vec3 p=ro+t*rd;float d=scene(p),eps=max(.0024,t*.00125);
            if(d<eps){vec3 n=morphNormal(p,max(.0025,eps*1.25),-rd);c=mix(surfaceColor(p,n,-rd),bg,1.-exp(-t*.035));break;}
            t+=max(eps*.5,d*.84);
        }
    }
    color=vec4(tone(c),1.);
}
