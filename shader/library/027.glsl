// Julia Continuum — a spectral quaternion Julia relic, layered by four-dimensional orbit geometry.
vec4 jcC;float jcS;
vec4 jcConstant(){return jcC;}
float jcSlice(){return jcS;}
vec4 jcSquare(vec4 z){return vec4(2.*z.w*z.xyz,z.w*z.w-dot(z.xyz,z.xyz));}
vec4 jcStart(vec3 p){return vec4(p.y,p.z,jcSlice(),p.x);}
float scene(vec3 p){
    vec4 z=jcStart(p),c=jcConstant();float dr=1.,r2=dot(z,z);
    for(int i=0;i<11;i++){
        if(i>=int(mix(8.,11.,uQuality))||r2>16.)break;
        float r=sqrt(max(r2,1e-8));dr=max(1e-6,2.*r*dr);z=jcSquare(z)+c;r2=dot(z,z);
    }
    float r=sqrt(max(r2,1.000002));return max(.00012,.5*log(r)*r/max(dr,1e-6));
}
vec3 surfaceColor(vec3 p,vec3 n,vec3 v){
    vec4 z=jcStart(p),c=jcConstant();float axis=5.,shell=5.,torus=5.,fold=5.;
    for(int i=0;i<3;i++){
        if(dot(z,z)>16.)break;
        float xy=dot(z.xy,z.xy),zw=dot(z.zw,z.zw);
        axis=min(axis,abs(z.w));
        shell=min(shell,abs(dot(z,z)-.77));
        torus=min(torus,abs(xy-.30)+abs(zw-.38));
        fold=min(fold,abs(z.x+z.y-.7*z.z-.4*z.w));
        z=jcSquare(z)+c;
    }
    float a=exp(-7.*axis),b=exp(-11.*shell),cLine=exp(-17.*torus),d=exp(-15.*fold);
    float weave=.5+.5*cos(2.4*z.x+1.7*z.y+1.1*z.z+3.*axis-2.*shell);
    vec3 base=mix(vec3(.012,.020,.060),vec3(.025,.36,.45),smoothstep(.015,.22,a));
    base=mix(base,vec3(.26,.12,.52),smoothstep(.025,.19,d)*.62);
    base=mix(base,vec3(.95,.45,.16),smoothstep(.02,.17,cLine)*.68);
    base=mix(base,vec3(.12,.68,.70),smoothstep(.07,.34,b)*.27);
    base+=vec3(.018,.075,.13)*weave*a;
    float cavity=sat(scene(p+n*.055)/.055);
    float rim=1.-sat(dot(n,v));rim*=rim;
    vec3 lit=studio(base,.40,.28+.13*(1.-a),n,v);
    lit+=vec3(.018,.15,.25)*a*a+vec3(.25,.075,.018)*cLine*cLine+vec3(.11,.04,.23)*d*d;
    lit+=vec3(.075,.23,.38)*rim*.7;
    return lit*(.45+.55*cavity)+base*.06;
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
    for(int i=0;i<64;i++){
        if(i>=int(mix(38.,64.,uQuality))||t>farT)break;
        vec3 p=ro+rd*t;float d=scene(p);
        float eps=max(.0011,1.08*t/(max(1.,min(uResolution.x,uResolution.y))*2.1));
        if(d<eps){
            float lo=prev,hi=t;
            for(int j=0;j<3;j++){float mid=.5*(lo+hi);if(scene(ro+rd*mid)<eps)hi=mid;else lo=mid;}
            p=ro+rd*hi;
            return mix(surfaceColor(p,jcNormal(p,max(.0022,eps*1.25)),-rd),bg,.055);
        }
        prev=t;t+=max(.0015,d*.74);
    }return bg;
}
vec3 jcBackground(vec3 ro,vec3 rd,vec2 uv){
    vec3 bg=mix(vec3(.003,.006,.020),vec3(.015,.038,.078),exp(-.72*dot(uv,uv)));
    bg+=vec3(.012,.025,.052)*exp(-1.8*dot(uv,uv));
    if(rd.y<-.025){
        float t=(-1.8-ro.y)/rd.y;
        if(t>0.&&t<32.){
            vec3 q=ro+rd*t;float r=length(q.xz);
            float ring=exp(-pow((r-2.25)*13.,2.));
            float halo=exp(-pow((r-2.72)*18.,2.));
            bg+=vec3(.018,.10,.15)*ring+vec3(.055,.032,.12)*halo;
        }
    }
    bg+=sky(rd)*.055+vec3(.05,.09,.18)*star(uv*32.)*.35;
    return bg;
}
void mainImage(out vec4 color,in vec2 px){
    jcC=vec4(-.52,.54+.055*sin(uTime*.14),.22+.022*cos(uTime*.07),-.08+.018*sin(uTime*.07+.6));
    jcS=.16+.045*sin(uTime*.07+.3);
    vec2 uv=uvp(px);float a=uTime*.07;
    vec3 ro=vec3(3.10*cos(a),1.06+.12*sin(a*.5),3.10*sin(a));
    vec3 target=vec3(.035*sin(a*.6),-.08+.025*cos(a*.5),0.);
    vec3 rd=camera(ro,target,uv,2.00);
    color=vec4(tone(jcTrace(ro,rd,jcBackground(ro,rd,uv))),1.);
}
