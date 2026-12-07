// Living Obsidian — connected mineral fractures in rotating volcanic glass.
vec3 obsFields(vec3 p){
    vec3 w=p+0.095*sin(p.yzx*9.0+vec3(1.2,3.0,0.4))+0.037*sin(p.zxy*21.0+2.0)+0.014*sin(p.yzx*57.0+1.5);
    float a=sin(dot(w,vec3(6.1,3.4,4.2))+1.15*sin(w.y*7.0));
    float b=sin(dot(w,vec3(-4.4,7.2,2.7))+0.8*sin(w.z*8.0));
    float d=abs(a);float secondary=abs(b)+0.025+0.42*smoothstep(-0.45,0.55,a);
    return vec3(min(d,secondary),a,b);
}
void mainImage(out vec4 color,in vec2 px){
    vec2 q=uvp(px);vec3 ro=vec3(0,0,3.5),rd=normalize(vec3(q,-2.6));
    float b=dot(ro,rd),disc=b*b-dot(ro,ro)+1.0;
    float edge=max(fwidth(disc),1e-5);
    float cover=smoothstep(-edge*.5,edge*.5,disc);
    vec3 backdrop=vec3(.0035,.0055,.009)*(1.0+2.0*exp(-dot(q,q)*1.9));
    float t=-b-sqrt(max(0.0,disc));
    vec3 p=ro+rd*t,n=normalize(p),obj=n;
    obj.xz=rot(mod(uTime*.22,2.0*PI))*obj.xz;
    vec3 c;{
        vec3 f=obsFields(obj);float aa=max(0.012,fwidth(f.x));
        float core=1.0-smoothstep(.019,.019+aa,f.x);
        float fine=abs(sin(dot(obj,vec3(15.7,-9.2,12.1))+2.3*f.y));
        float micro=exp(-fine*19.0)*smoothstep(.36,.82,abs(f.y))*.12;
        float hot=exp(-f.x*16.0);float halo=exp(-f.x*5.0);
        float mineral=fb3(obj*7.0);float grain=noise3(obj*29.0);
        // Screen-space surface gradient; continuous object-locked relief.
        float relief=.005*mineral+.0012*grain-.008*exp(-f.x*11.0)-.002*micro;
        vec3 dx=dFdx(p),dy=dFdy(p),r1=cross(dy,n),r2=cross(n,dx);
        float det=dot(dx,r1);
        vec3 grad=sign(det)*(dFdx(relief)*r1+dFdy(relief)*r2)/max(abs(det),1e-6);
        n=normalize(n-grad/(1.0+length(grad)*2.0));
        vec3 base=mix(vec3(.0015,.0025,.0045),vec3(.014,.021,.032),mineral*mineral);
        float rough=clamp(.075+.12*mineral+.24*halo+.045*grain,.08,.55);
        float phase=dot(obj,vec3(3.0,5.0,-2.0))+1.6*f.z-uTime*1.05;
        float wave=.5+.5*sin(phase);
        float packet=wave*wave*wave;
        float pulse=.31+.69*packet;
        vec3 v=-rd,r=reflect(-v,n);
        float sx=(r.x+.42)/.19;float strip=exp(-sx*sx)*smoothstep(-.35,.0,r.y)*(1.0-smoothstep(.68,.94,r.y));
        float fx=(r.x-.73)/.22;float fill=exp(-fx*fx)*smoothstep(-.65,-.25,r.y)*(1.0-smoothstep(.25,.65,r.y));
        vec3 env=vec3(.024,.033,.045)+strip*vec3(2.8,2.45,2.05)+fill*vec3(.35,.75,1.15);
        c=base*.36+fresnel(sat(dot(n,v)),vec3(.042))*env*(1.0-.65*rough);
        c+=brdf(base,.025,rough,n,v,normalize(vec3(-.6,.8,1.)),vec3(1.1,1.0,.9));
        c+=halo*vec3(.018,.003,.001)+hot*pulse*vec3(.95,.055,.004);
        c+=core*mix(vec3(.95,.065,.003),vec3(4.2,1.05,.16),packet);
        c+=micro*vec3(.12,.045,.019)*(0.35+0.65*packet);
        // Additional broad cool reflection gives the dark glass a legible silhouette.
        c+=fresnel(sat(dot(n,v)),vec3(.035))*vec3(.035,.067,.11);
    }color=vec4(tone(mix(backdrop,c,cover)),1.0);
}
