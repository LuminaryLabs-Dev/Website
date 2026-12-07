// Mandelbulb Citadel — original eight-power spherical recurrence.
// Distance estimator with bounded escape and a pole-safe angular transform.
vec2 citadelSquare(vec2 a){return vec2(a.x*a.x-a.y*a.y,2.*a.x*a.y);}
vec2 citadelPow8(vec2 a){return citadelSquare(citadelSquare(citadelSquare(a)));}
float citadelField(vec3 p,out vec3 trap){
    vec3 z=p; float dr=1.,r=0.; trap=vec3(10.);
    for(int i=0;i<9;i++){
        r=length(z);
        if(r>2.) break;
        trap=min(trap,vec3(r,abs(z.z),length(z.xy)));
        float rr=max(r,1e-7),rho=length(z.xy);
        vec2 a=citadelPow8(vec2(z.z,rho)/rr);
        vec2 b=citadelPow8(rho>1e-7?z.xy/rho:vec2(1.,0.));
        float r2=r*r,r4=r2*r2,r8=r4*r4;
        dr=8.*r4*r2*r*dr+1.;
        z=r8*vec3(a.y*b,a.x)+p;
    }
    return max(0.,.5*log(max(r,1e-7))*r/max(dr,1.));
}
float scene(vec3 p){vec3 trap;return citadelField(p,trap);}
vec3 citadelNormal(vec3 p,float e){
    vec2 k=vec2(1.,-1.);
    vec3 n=k.xyy*scene(p+k.xyy*e)+k.yyx*scene(p+k.yyx*e)+k.yxy*scene(p+k.yxy*e)+k.xxx*scene(p+k.xxx*e);
    return length(n)>1e-8?normalize(n):normalize(p+vec3(0.,.0001,0.));
}
// A warm mineral citadel with cooler recessed chambers. Orbit traps anchor color to geometry.
vec3 surfaceColor(vec3 p,vec3 n,vec3 v){
    vec3 trap;citadelField(p,trap);
    float exposed=smoothstep(.62,1.24,length(p));
    float seam=1.-smoothstep(.018,.11,trap.y);
    vec3 base=mix(vec3(.035,.115,.13),vec3(.54,.27,.095),exposed);
    base=mix(base,vec3(.13,.32,.30),seam*.55);
    float ao=1.;
    for(int i=1;i<=3;i++){
        float h=.025*float(i*i);
        ao-=max(0.,h-scene(p+n*h))*.95/float(i);
    }
    ao=clamp(ao,.35,1.);
    vec3 key=normalize(vec3(-.65,.85,.8)),fill=normalize(vec3(.85,.15,-.45));
    vec3 c=brdf(base,.33,.65,n,v,key,vec3(8.,5.2,3.));
    c+=brdf(base,.28,.70,n,v,fill,vec3(1.25,2.9,4.2));
    c+=(base*(.22+.24*sat(n.y)) + vec3(.012,.023,.032))*ao;
    return c*ao+vec3(.06,.15,.17)*pow(1.-sat(dot(n,v)),4.)*ao;
}
void mainImage(out vec4 color,in vec2 px){
    float angle=uTime*.09;
    float elevation=1.25+.30*sin(angle*.5);
    vec3 ro=vec3(3.1*cos(angle),elevation,3.1*sin(angle));
    vec3 rd=camera(ro,vec3(0),uvp(px),2.35);
    vec2 uv=uvp(px);
    float halo=exp(-dot(uv-vec2(-.12,.08),uv-vec2(-.12,.08))*1.45);
    vec3 bg=mix(vec3(.004,.008,.015),vec3(.025,.056,.072),halo);
    vec3 c=bg;
    float b=dot(ro,rd),h=b*b-dot(ro,ro)+1.7*1.7;
    if(h>0.){
        float t=max(0.,-b-sqrt(h)),end=-b+sqrt(h);
        for(int i=0;i<112;i++){
            if(i>=int(mix(64.,112.,uQuality))||t>end)break;
            vec3 p=ro+rd*t;float d=scene(p);
            float eps=max(.00065,t/max(1.,min(uResolution.x,uResolution.y))*.24);
            if(d<eps){vec3 n=citadelNormal(p,max(.0038,eps*3.1));c=mix(surfaceColor(p,n,-rd),bg,1.-exp(-t*.035));break;}
            t+=max(eps*.5,d*.72);
        }
    }
    color=vec4(tone(c),1.);
}
