// Gyroid Cathedral P03 — a moving procession of bronze and verdigris arches.
const float GC_K=2.3;
const float GC_PERIOD=6.28318530718/GC_K;

float archField(vec2 p){
    float x=abs(p.x);
    float roof=p.y-(2.22-.66*x-.16*x*x);
    float side=x-1.72;
    float floor=-1.42-p.y;
    return max(max(roof*.78,side),floor);
}

float pierField(vec3 p,float bay){
    float radial=length(vec2(abs(p.x)-1.48,bay));
    float shaft=max(radial-.105,abs(p.y+.20)-.98);
    float base=max(radial-.17,abs(p.y+1.12)-.105);
    float capital=max(radial-.17,abs(p.y-.72)-.105);
    return min(shaft,min(base,capital));
}

float scene(vec3 p);

vec3 cathedralNormal(vec3 p){
    const vec2 k=vec2(1.,-1.);
    float e=.002;
    return normalize(
        k.xyy*scene(p+k.xyy*e)+
        k.yyx*scene(p+k.yyx*e)+
        k.yxy*scene(p+k.yxy*e)+
        k.xxx*scene(p+k.xxx*e)
    );
}

float scene(vec3 p){
    vec3 q=p*GC_K;
    float gyroid=(abs(dot(sin(q),cos(q.zxy)))-.28)/(2.*sqrt(3.)*GC_K);
    float arch=archField(p.xy);
    float shell=abs(arch)-.40;
    float lattice=max(gyroid,shell);
    float bay=abs(mod(p.z+GC_PERIOD*1.5,GC_PERIOD*3.)-GC_PERIOD*1.5);
    float archRib=length(vec2(arch,bay))-.125;
    float pier=pierField(p,bay);
    float aisle=sdBox(vec3(p.x,p.y+1.52,p.z),vec3(1.38,.11,40.));
    return min(min(lattice,archRib),min(pier,aisle));
}

vec3 surfaceColor(vec3 p,vec3 n,vec3 v){
    float arch=archField(p.xy);
    float bay=abs(mod(p.z+GC_PERIOD*1.5,GC_PERIOD*3.)-GC_PERIOD*1.5);
    float rib=1.-smoothstep(.105,.155,length(vec2(arch,bay)));
    float trim=rib*(1.-smoothstep(.016,.034,abs(bay-.085)));
    float pierD=pierField(p,bay);
    float aisleD=sdBox(vec3(p.x,p.y+1.52,p.z),vec3(1.38,.11,40.));
    float pier=1.-smoothstep(.015,.095,pierD);
    float floorMask=1.-smoothstep(.015,.095,aisleD);

    // Analytic layered grain keeps the patina readable without a noise-octave stack.
    float grain=.5+.5*sin(23.*p.x+3.*sin(7.*p.y))*sin(19.*p.y+2.*sin(5.*p.z));
    float veins=.5+.5*sin(7.5*length(p.xy)+2.7*sin(5.2*p.y)+1.7*cos(2.*PI*p.z/GC_PERIOD));
    float oxidationField=.5+.5*sin(3.1*p.x+2.4*sin(2.1*p.y))*cos(3.3*p.z+1.4*sin(1.8*p.x));
    float patina=smoothstep(.54,.79,oxidationField)*(1.-.66*trim)*(1.-.28*pier);
    float micro=.5+.5*sin(41.*p.x+4.*sin(17.*p.y))*cos(37.*p.y+3.*sin(13.*p.z));

    vec3 base=mix(vec3(.075,.027,.012),vec3(.43,.225,.082),.20+.43*veins+.10*grain);
    base=mix(base,vec3(.025,.145,.145),patina*.76);
    base=mix(base,vec3(.19,.092,.036),rib*.72);
    base=mix(base,vec3(.49,.255,.083),pier*.32);
    base=mix(base,vec3(.085,.041,.021),floorMask*.86);
    base=mix(base,vec3(.84,.54,.20),trim);

    float rough=mix(.42,.18,trim)*mix(.92,1.04,micro);
    rough=mix(rough,.55,patina*.72);
    float metal=mix(.62,.86,trim);
    metal=mix(metal,.16,patina*.8);
    float ao=clamp(1.-max(0.,.09-scene(p+n*.09))*1.28,.48,1.);

    float travel=mod(uTime*.22+GC_PERIOD*1.5,GC_PERIOD*3.);
    float phase=travel*GC_K/3.;
    float pulse=.68+.32*cos(p.z*GC_K/3.+phase);
    vec3 inward=normalize(vec3(-p.x,-p.y+.12,.4));
    vec3 lamp=normalize(vec3(-p.x*.42,-p.y*.28,2.25*cos(p.z*GC_K/3.+phase)));
    vec3 lit=brdf(base,metal,rough,n,v,lamp,vec3(13.5,7.4,2.65)*pulse);
    lit+=brdf(base,metal,rough,n,v,normalize(vec3(.2,1.,-.5)),vec3(.65,2.65,4.7));
    lit+=brdf(base,metal,rough,n,v,normalize(vec3(-.3,-.7,-.6)),vec3(1.8,.7,.25));
    lit+=base*(.065+.12*sat(dot(n,inward)));
    lit+=vec3(.035,.16,.16)*patina*.18;
    lit+=vec3(.72,.31,.075)*trim*.34;
    lit+=base*micro*.025;
    lit+=fresnel(sat(dot(n,v)),mix(vec3(.04),base,metal))*(.04+.20*pow(sat(1.-abs(dot(reflect(-v,n),vec3(0,0,1)))),3.));
    return lit*clamp(ao,.46,1.);
}

void mainImage(out vec4 color,in vec2 px){
    float z=mod(uTime*.22+GC_PERIOD*1.5,GC_PERIOD*3.);
    float phase=z*GC_K/3.;
    vec3 ro=vec3(.10*sin(phase),-.025+.045*cos(phase*2.),z);
    vec2 screen=uvp(px);
    vec3 target=ro+vec3(-.055*sin(phase+.3),.17+.025*cos(phase*2.),6.);
    vec3 rd=camera(ro,target,screen,2.45);
    vec3 bg=mix(vec3(.005,.014,.026),vec3(.105,.19,.265),exp(-dot(rd.xy,rd.xy)*31.));
    float t=0.;
    vec3 c=bg;
    for(int i=0;i<72;i++){
        if(i>=int(mix(52.,72.,uQuality))||t>28.)break;
        vec3 p=ro+rd*t;
        float d=scene(p);
        if(d<.0020*(1.+t*.06)){
            c=mix(bg,surfaceColor(p,cathedralNormal(p),-rd),exp(-t*.042));break;
        }
        t+=max(.0018,d*.98);
    }
    float vignette=1.-.16*smoothstep(.4,2.05,length(screen));
    color=vec4(tone(c*vignette),1.);
}
