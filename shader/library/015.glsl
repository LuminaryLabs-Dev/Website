// Morphogenesis 015 — continuous toroidal growth and coalescence.
vec3 morphFrame(vec3 p){
    float t=uTime*(2.0*PI/24.0);
    p.xz=rot(.36*sin(t))*p.xz;
    p.yz=rot(.86+.24*cos(t))*p.yz;
    // A bounded, low-frequency vertical wave bends the toroidal backbone.
    p.y-=.10*sin(3.0*p.x+uTime*(2.0*PI/24.0))*cos(2.0*p.z-uTime*(2.0*PI/24.0));
    return p;
}
float morphUnion(float a,float b,float k){
    float h=sat(.5+.5*(b-a)/k);
    return mix(b,a,h)-k*h*(1.-h);
}
float scene(vec3 p){
    vec3 q=morphFrame(p);float t=uTime*(2.0*PI/24.0);
    float major=.74+.115*cos(t),minor=.20+.044*sin(t);
    float a=sdTorus(q,vec2(major,minor));
    vec3 axis=vec3(cos(t),0.,sin(t));
    vec3 c=axis*(major+.13*sin(2.*t))+vec3(0.,.13+.18*cos(t),0.);
    vec3 l=q-c;
    // The primary lobe elongates along its own growth axis; minimum scale
    // makes this a conservative distance bound for the ellipsoid.
    float stretch=1.0+.28*(.5+.5*sin(t+.7));
    l-=axis*dot(l,axis)*(1.0-1.0/stretch);
    float b=length(l)-(.40+.095*sin(t+.7));
    vec3 c2=-axis*(major-.10)+vec3(0.,-.10-.11*cos(t),0.);
    float b2=length(q-c2)-(.27+.075*cos(t+.7));
    float k=.21+.10*(.5+.5*sin(t));
    return morphUnion(morphUnion(a,b,k),b2,.19)*.78;
}
vec3 surfaceColor(vec3 p,vec3 n,vec3 v){
    vec3 q=morphFrame(p);
    // Material coordinate follows the curved body rather than screen space.
    float radial=length(q.xz);
    float sweep=sin(7.0*q.y+3.2*q.x+2.0*sin(3.0*q.z));
    float layered=smoothstep(-.55,.78,sweep);
    float grain=fb3(q*12.);
    float fine=sin(34.0*q.y+8.0*q.x+5.0*sin(5.0*q.z));
    float bands=1.0-smoothstep(.08,.34,abs(fine));
    float crest=smoothstep(.88,1.03,radial);
    vec3 base=mix(vec3(.055,.19,.32),vec3(.30,.63,.67),layered);
    base=mix(base,vec3(.62,.34,.15),bands*.40*crest);
    base*=.84+.32*grain;
    float rough=mix(.28,.41,layered)+.03*grain;
    vec3 c=studio(base,.48,rough,n,v);
    vec3 r=reflect(-v,n);
    float stripAxis=(r.y-.38)*5.5;
    float strip=exp(-stripAxis*stripAxis)*smoothstep(-.25,.75,r.x);
    c+=fresnel(sat(dot(n,v)),mix(vec3(.04),base,.48))*strip*.48;
    float ao=1.;
    ao-=.40*max(0.,.10-scene(p+n*.10))/.10;
    ao-=.20*max(0.,.21-scene(p+n*.21))/.21;
    return c*clamp(ao,.55,1.)+base*.055;
}
// Analytic enclosing sphere rejects background rays before field evaluation.
// The 1.85 radius bounds all animated primitives, blend, and vertical warp.
vec3 morphTrace(vec3 ro,vec3 rd,vec3 bg){
    float b=dot(ro,rd),c=dot(ro,ro)-1.85*1.85;
    float h=b*b-c;if(h<0.)return bg;
    float root=sqrt(h),t=max(0.,-b-root),end=-b+root;
    for(int i=0;i<96;i++){
        if(i>=int(mix(48.,96.,uQuality))||t>end)break;
        vec3 p=ro+rd*t;float d=scene(p);
        if(d<.0022*(1.+t*.1)){
            vec3 n=normScene(p);
            return mix(surfaceColor(p,n,-rd),bg,1.-exp(-t*.018));
        }
        t+=max(.0022,d*.90);
    }
    return bg;
}
void mainImage(out vec4 color,in vec2 px){
    vec2 uv=uvp(px);vec3 ro=vec3(.55,.38,4.3),rd=camera(ro,vec3(0),uv,2.75);
    vec3 bg=mix(vec3(.010,.017,.030),vec3(.057,.082,.107),exp(-dot(uv,uv)*.62));
    color=vec4(tone(morphTrace(ro,rd,bg)),1.);
}
