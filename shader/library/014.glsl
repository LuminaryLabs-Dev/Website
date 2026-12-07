// Cellular Monolith — a mineral specimen sculpted by a bounded union of cellular voids.
vec3 mineralFrame(vec3 p){p.xz=rot(uTime*.14)*p.xz;return p;}
float shell(vec3 p){return sdBox(p,vec3(1.065))-.035;}
// Only the eight potentially intersecting neighboring cells are needed: omitted
// centers are at least .82 cell units away; the largest radius is .62.
float cellular(vec3 p){
    vec3 q=p*2.8, id=floor(q), f=fract(q)-.5;
    vec3 side=step(vec3(0.),f)*2.-1.;
    float field=-.18;
    for(int z=0;z<2;z++)for(int y=0;y<2;y++)for(int x=0;x<2;x++){
        vec3 j=vec3(float(x),float(y),float(z))*side, c=id+j;
        vec3 offset=vec3(h3(c),h3(c+31.),h3(c+71.))*.36-.18;
        float r=.45+.17*h3(c+19.);
        field=max(field,r-length(f-j-offset));
    }
    return field/2.8;
}
float scene(vec3 p){p=mineralFrame(p);float b=shell(p);if(b>.035)return b;float a=cellular(p);float h=max(.016-abs(a-b),0.)/.016;return max(a,b)+h*h*.004;}
vec3 surfaceColor(vec3 p,vec3 n,vec3 v){
    vec3 q=mineralFrame(p);
    float depth=max(0.,-shell(q));
    float cavity=smoothstep(.005,.065,depth);
    float macro=fb3(q*3.7),grain=fb3(q*29.);
    float band=.5+.5*sin(23.*q.y+4.*macro+2.*q.x);
    float stratum=smoothstep(.65,.9,band);
    vec3 stone=mix(vec3(.11,.055,.025),vec3(.46,.23,.095),smoothstep(.15,.78,macro));
    stone=mix(stone,vec3(.66,.39,.17),stratum*.20);
    stone*=.76+.46*grain;
    float rim=(1.-smoothstep(.006,.025,abs(cellular(q))))*(1.-cavity);
    stone=mix(stone,vec3(.65,.35,.12),rim*.32);
    stone=mix(stone,vec3(.11,.055,.027)*(.6+.8*grain),cavity*.75);
    vec3 lit=studio(stone,mix(.30,.08,cavity),mix(.46,.67,cavity),n,v);
    return lit*mix(1.,.46,cavity);
}
// Bounding sphere restricts work to the monolith; the cavity field is a
// bounded, conservative signed-distance estimate. A tighter hit threshold
// reduces false rim hits while the extra steps are confined to the specimen.
vec3 specimenTrace(vec3 ro,vec3 rd,vec3 bg){
    float b=dot(ro,rd), c=dot(ro,ro)-3.66, h=b*b-c;
    if(h<0.)return bg;
    float s=sqrt(max(h,0.)), t=max(0.,-b-s), farT=-b+s;
    for(int i=0;i<112;i++){
        if(i>=int(mix(72.,112.,sat(uQuality)))||t>farT)break;
        vec3 p=ro+rd*t;float d=scene(p);
        if(d<.0015*(1.+.08*t)){
            vec3 n=normScene(p);
            return mix(surfaceColor(p,n,-rd),bg,1.-exp(-t*.022));
        }
        t+=max(.0012,d*.82);
    }
    return bg;
}
void mainImage(out vec4 color,in vec2 px){
    vec2 uv=uvp(px);vec3 ro=vec3(2.8,2.+.18*sin(uTime*.10),4.),rd=camera(ro,vec3(0),uv,2.17);
    float halo=exp(-dot(uv,uv)*.65);
    vec3 bg=mix(vec3(.018,.029,.042),vec3(.070,.105,.135),halo);
    color=vec4(tone(specimenTrace(ro,rd,bg)),1.);
}
