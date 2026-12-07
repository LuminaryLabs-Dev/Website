// Julia Continuum — quaternion-space sculpture, evolving oblique cross-section, stabilized tracing.
vec4 jcConstant(){return vec4(-.52,.54+.06*sin(uTime*.17),.22,-.08);}
float jcSlice(){return .16+.055*sin(uTime*.12);}
vec4 jcSquare(vec4 z){return vec4(2.*z.w*z.xyz,z.w*z.w-dot(z.xyz,z.xyz));}
vec4 jcStart(vec3 p){return vec4(p.y,p.z,jcSlice(),p.x);}
float scene(vec3 p){
    vec4 z=jcStart(p),c=jcConstant();float dr=1.,r=length(z);
    for(int i=0;i<15;i++){
        if(r>4.)break;
        dr=max(1e-6,2.*r*dr);z=jcSquare(z)+c;r=length(z);
    }
    return max(.0001,.5*log(max(r,1e-6))*r/dr);
}
vec3 surfaceColor(vec3 p,vec3 n,vec3 v){
    vec4 z=jcStart(p),c=jcConstant();float trap=5.,shell=5.;
    for(int i=0;i<12;i++){
        if(length(z)>4.)break;
        trap=min(trap,abs(z.w));shell=min(shell,abs(length(z)-.85));z=jcSquare(z)+c;
    }
    float a=exp(-7.*trap),b=exp(-12.*shell);
    vec3 base=mix(vec3(.028,.12,.24),vec3(.10,.53,.61),a);
    base=mix(base,vec3(.85,.43,.15),b*b*.65);
    float cavity=sat(scene(p+n*.065)/.065);
    return studio(base,.28,.39+.13*(1.-a),n,v)*(.40+.60*cavity)+base*.12;
}
vec3 jcNormal(vec3 p,float e){
    vec3 a=vec3(1,-1,-1),b=vec3(-1,-1,1),c=vec3(-1,1,-1),d=vec3(1,1,1);
    vec3 n=a*scene(p+e*a)+b*scene(p+e*b)+c*scene(p+e*c)+d*scene(p+e*d);
    return normalize(n+vec3(1e-7));
}
vec3 jcTrace(vec3 ro,vec3 rd,vec3 bg){
    float b=dot(ro,rd),h=b*b-dot(ro,ro)+2.56;
    if(h<0.)return bg;
    float t=max(0.,-b-sqrt(h)),farT=-b+sqrt(h),prev=t;
    for(int i=0;i<96;i++){
        if(i>=int(mix(54.,96.,uQuality))||t>farT)break;
        vec3 p=ro+rd*t;float d=scene(p);
        float eps=max(.0012,1.15*t/(max(1.,min(uResolution.x,uResolution.y))*2.1));
        if(d<eps){
            float lo=prev,hi=t;
            for(int j=0;j<4;j++){float mid=.5*(lo+hi);if(scene(ro+rd*mid)<eps)hi=mid;else lo=mid;}
            p=ro+rd*hi;
            return mix(surfaceColor(p,jcNormal(p,max(.0025,eps*1.3)),-rd),bg,.06);
        }
        prev=t;t+=max(.0015,d*.74);
    }return bg;
}
void mainImage(out vec4 color,in vec2 px){
    vec2 uv=uvp(px);float a=uTime*.09;
    vec3 ro=vec3(3.15*cos(a),1.12,3.15*sin(a)),rd=camera(ro,vec3(0,-.10,0),uv,1.95);
    vec3 bg=mix(vec3(.003,.008,.017),vec3(.018,.052,.075),exp(-.85*dot(uv,uv)));
    color=vec4(tone(jcTrace(ro,rd,bg)),1.);
}
