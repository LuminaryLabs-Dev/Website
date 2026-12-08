// Morphogenesis 015 — cellular emergence.
// Preserve the toroidal scaffold and paired coalescing lobes while evolving
// the membrane through cyclic harmonic growth, cellular patterning and
// geometry-linked iridescent mineral shading. All motion loops at 24 s.
float cycle24(){return mod(uTime,24.0)*(2.0*PI/24.0);}
vec3 morphFrame(vec3 p){
    float t=cycle24();
    p.xz=rot(.36*sin(t))*p.xz;
    p.yz=rot(.86+.24*cos(t))*p.yz;
    p.y-=.10*sin(3.0*p.x+t)*cos(2.0*p.z-t);
    return p;
}
float morphUnion(float a,float b,float k){
    float h=sat(.5+.5*(b-a)/k);
    return mix(b,a,h)-k*h*(1.-h);
}
float scene(vec3 p){
    vec3 q=morphFrame(p);float t=cycle24();
    float st=sin(t),ct=cos(t);
    float st2=2.0*st*ct,ct2=ct*ct-st*st;
    float s07=st*.764842+ct*.644218;
    float c07=ct*.764842-st*.644218;
    float radial=max(.001,length(q.xz));
    float co1=q.x/radial,si1=q.z/radial;
    float co2=co1*co1-si1*si1,si2=2.0*co1*si1;
    float co3=co2*co1-si2*si1,si3=si2*co1+co2*si1;
    float co4=co2*co2-si2*si2,si4=2.0*co2*si2;
    float co5=co4*co1-si4*si1,si5=si4*co1+co4*si1;
    float co7=co5*co2-si5*si2,si7=si5*co2+co5*si2;
    float delta=.22*(st*co1+ct*si1);
    float sinA=si3*ct-co3*st,cosA=co3*ct+si3*st;
    float harmonic3=sinA*(1.0-.5*delta*delta)+cosA*delta;
    float harmonic5=co5*ct-si5*st;
    float major=.74+.115*cos(t)+.072*harmonic3+.024*harmonic5;
    float minor=.20+.044*sin(t)+.028*(si4*ct+co4*st)+.012*(co7*ct2+si7*st2);
    float ring=length(vec2(radial-major,q.y))-minor;
    vec3 axis=vec3(ct,0.,st);
    vec3 centerA=axis*(major+.13*st2)+vec3(0.,.13+.18*ct,0.);
    vec3 l=q-centerA;
    float stretch=1.0+.28*(.5+.5*s07);
    l-=axis*dot(l,axis)*(1.0-1.0/stretch);
    float lobeA=length(l)-(.40+.095*s07);
    vec3 centerB=-axis*(major-.10)+vec3(0.,-.10-.11*c07,0.);
    float lobeB=length(q-centerB)-(.27+.075*c07);
    float blend=.21+.10*(.5+.5*st);
    return morphUnion(morphUnion(ring,lobeA,blend),lobeB,.19)*.78;
}
vec3 morphNormal(vec3 p){
    float e=.0024;vec2 k=vec2(1.,-1.);
    return normalize(k.xyy*scene(p+k.xyy*e)+k.yyx*scene(p+k.yyx*e)+k.yxy*scene(p+k.yxy*e)+k.xxx*scene(p+k.xxx*e));
}
vec3 surfaceColor(vec3 p,vec3 n,vec3 v){
    vec3 q=morphFrame(p);
    float phase=cycle24();
    float theta=atan(q.z,q.x);
    float grain=fb3(q*5.6);
    float fine=noise3(q*12.0);
    vec3 warped=q+.035*vec3(grain,fine,grain-fine);
    float gyroid=sin(5.2*warped.x)*cos(5.2*warped.y)+sin(5.2*warped.y)*cos(5.2*warped.z)+sin(5.2*warped.z)*cos(5.2*warped.x);
    float cellWall=1.0-smoothstep(.035,.24,abs(gyroid+.12*sin(phase+theta*2.0)));
    float veinWave=sin(9.0*theta-2.4*q.y+phase+1.7*sin(2.0*q.z));
    float vein=1.0-smoothstep(.055,.25,abs(veinWave));
    float mineral=smoothstep(.24,.78,grain*.72+fine*.28);
    vec3 deep=vec3(.018,.070,.135);
    vec3 teal=vec3(.065,.285,.315);
    vec3 jade=vec3(.23,.52,.49);
    vec3 opal=vec3(.57,.73,.69);
    vec3 base=mix(deep,teal,mineral);
    base=mix(base,jade,smoothstep(.48,.82,grain*.72+fine*.28)*.48);
    base=mix(base,opal,cellWall*.20);
    base=mix(base,vec3(.69,.39,.18),vein*.30*smoothstep(.28,.78,grain*.72+fine*.28));
    base*=.92+.15*grain;
    float filmPhase=dot(n,v)*.18+grain*.20+phase+theta*.018;
    vec3 film=pal(filmPhase)*.5+vec3(.18,.24,.25);
    base=mix(base,base*film,.16);
    float rough=mix(.285,.43,1.0-mineral)+.018*fine;
    vec3 c=studio(base,.50,rough,n,v);
    float rim=pow(1.0-sat(dot(n,v)),3.0);
    float backlight=pow(sat(dot(-n,normalize(vec3(-.35,.75,-.55)))),2.0);
    c+=base*(rim*.12+backlight*.065);
    return c;
}
vec3 morphTrace(vec3 ro,vec3 rd,vec3 bg){
    float b=dot(ro,rd),c=dot(ro,ro)-1.90*1.90;
    float h=b*b-c;if(h<0.)return bg;
    float root=sqrt(h),t=max(0.,-b-root),end=-b+root;
    for(int i=0;i<48;i++){
        if(i>=int(mix(28.,48.,uQuality))||t>end)break;
        vec3 p=ro+rd*t;float d=scene(p);
        if(d<.0030*(1.+t*.1)){
            vec3 n=morphNormal(p);
            return mix(surfaceColor(p,n,-rd),bg,1.-exp(-t*.018));
        }
        t+=max(.0030,d*.95);
    }
    return bg;
}
void mainImage(out vec4 color,in vec2 px){
    vec2 uv=uvp(px);vec3 ro=vec3(.55,.38,4.3),rd=camera(ro,vec3(0),uv,2.78);
    float r=length(uv);
    float halo=exp(-r*r*2.35);
    float phase=cycle24();
    float field=.5+.5*sin(19.0*r-phase*2.0);
    vec3 bg=mix(vec3(.006,.012,.024),vec3(.031,.055,.072),exp(-r*r*.58));
    bg+=vec3(.008,.023,.027)*halo*(.76+.24*field);
    color=vec4(tone(morphTrace(ro,rd,bg)),1.);
}