// A continuous bronze gyroid vault with periodic structural ribs.
const float GC_K=2.3;
const float GC_PERIOD=6.28318530718/GC_K;
float scene(vec3 p){
    vec3 q=p*GC_K;
    float g=(abs(dot(sin(q),cos(q.zxy)))-.28)/(2.*sqrt(3.)*GC_K);
    float r=length(p.xy*vec2(1.,.86));
    float wall=abs(r-2.25)-.72;
    float lattice=max(g,wall);
    float bay=abs(mod(p.z+GC_PERIOD*1.5,GC_PERIOD*3.)-GC_PERIOD*1.5);
    float rib=length(vec2(r-1.60,bay))-.145;
    return min(lattice,rib);
}
vec3 surfaceColor(vec3 p,vec3 n,vec3 v){
    float r=length(p.xy*vec2(1.,.86)), bay=abs(mod(p.z+GC_PERIOD*1.5,GC_PERIOD*3.)-GC_PERIOD*1.5);
    float rib=1.-smoothstep(.135,.155,length(vec2(r-1.60,bay)));
    float trim=rib*(1.-smoothstep(.016,.034,abs(bay-.085)));
    float fine=.5+.5*sin(38.*p.x+2.*sin(21.*p.y))*cos(38.*p.y+2.*sin(2.*PI*p.z/GC_PERIOD));
    float veins=.5+.5*sin(8.*r+3.*sin(6.*p.y)+2.*cos(2.*PI*p.z/GC_PERIOD));
    float inner=1.-smoothstep(1.53,1.77,r);
    vec3 base=mix(vec3(.095,.037,.016),vec3(.40,.21,.075),.24+.42*veins+.14*fine);
    base=mix(base,vec3(.52,.28,.09),inner*.58);
    base=mix(base,vec3(.22,.12,.048),rib);
    base=mix(base,vec3(.78,.48,.14),trim);
    float rough=mix(.37,.20,trim)*(.88+.24*fine);
    float metal=mix(.40,.78,trim);
    float ao=1.;
    for(int j=1;j<=3;j++){
        float h=.055*float(j);
        ao-=max(0.,h-scene(p+n*h))*(1.2/float(j));
    }
    vec3 inward=normalize(vec3(-p.xy,.4));
    vec3 lamp=normalize(vec3(-p.xy,2.2*cos(p.z*GC_K/3.)));
    float pulse=.65+.35*cos(p.z*GC_K/3.);
    vec3 lit=brdf(base,metal,rough,n,v,lamp,vec3(13.,7.1,2.5)*pulse);
    lit+=brdf(base,metal,rough,n,v,normalize(vec3(.2,1.,-.5)),vec3(.85,2.9,4.8));
    lit+=brdf(base,metal,rough,n,v,normalize(vec3(-.3,-.7,-.6)),vec3(1.8,.7,.25));
    lit+=base*(.07+.13*sat(dot(n,inward)));
    lit+=fresnel(sat(dot(n,v)),mix(vec3(.04),base,metal))*(.04+.22*pow(sat(1.-abs(dot(reflect(-v,n),vec3(0,0,1)))),3.));
    return lit*clamp(ao,.46,1.);
}
void mainImage(out vec4 color,in vec2 px){
    float z=mod(uTime*.22,GC_PERIOD*3.);
    float phase=z*GC_K/3.;
    vec3 ro=vec3(.13*sin(phase),.08*cos(phase),z);
    vec2 screen=uvp(px);
    vec3 rd=camera(ro,ro+vec3(-.07*sin(phase),.09+.04*cos(phase),6),screen,1.85);
    vec3 bg=mix(vec3(.008,.024,.043),vec3(.19,.30,.40),exp(-dot(rd.xy,rd.xy)*35.));
    float a=dot(rd.xy,rd.xy),b=dot(ro.xy,rd.xy);
    float t=min(30.,(-b+sqrt(max(0.,b*b+a*(1.44*1.44-dot(ro.xy,ro.xy)))))/max(a,.000001));
    if(a<.000001)t=30.;
    vec3 c=bg;
    for(int i=0;i<140;i++){
        if(i>=int(mix(84.,140.,uQuality))||t>30.)break;
        vec3 p=ro+rd*t;
        float d=scene(p);
        if(d<.0018*(1.+t*.065)){
            c=mix(bg,surfaceColor(p,normScene(p),-rd),exp(-t*.042));break;
        }
        t+=max(.0015,d*.92);
    }
    float vignette=1.-.19*smoothstep(.35,1.9,length(screen));
    color=vec4(tone(c*vignette),1.);
}
