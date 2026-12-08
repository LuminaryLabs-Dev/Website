// Living Obsidian — living tectonic glass with continuous ember flow and spectral edge light.
// Pass 3: refine glass optics and continuous motion; use an eight-cell local search
// with bounded feature jitter while retaining the large-scale fracture topology.
vec3 loHash33(vec3 p){
    p=fract(p*vec3(.1031,.1030,.0973));
    p+=dot(p,p.yxz+33.33);
    return fract((p.xxy+p.yxx)*p.zyx);
}
vec3 loFracture(vec3 p,float warp){
    vec3 w=p;
    w+=.125*sin(p.yzx*4.25+vec3(1.3,4.1,2.2)+warp*1.8);
    w+=.041*sin(p.zxy*10.2+vec3(2.1,.4,3.3)+warp*4.0);
    w+=.022*(warp-.5)*vec3(1.0,-.7,.85);
    // Eight nearest cells around the local half-cell boundary. Feature jitter is
    // deliberately bounded so the nearest and second-nearest candidates stay local.
    vec3 cell=floor(w*4.35-.5);
    vec3 f=fract(w*4.35-.5);
    float d1=10.0,d2=10.0;
    vec3 nearest=cell;
    for(int z=0;z<=1;z++){
        for(int y=0;y<=1;y++){
            for(int x=0;x<=1;x++){
                vec3 g=vec3(float(x),float(y),float(z));
                vec3 id=cell+g;
                vec3 h=loHash33(id);
                vec3 delta=g+(.24*h-.12)-f;
                float d=dot(delta,delta);
                if(d<d1){d2=d1;d1=d;nearest=id;}
                else if(d<d2){d2=d;}
            }
        }
    }
    vec3 cellSeed=loHash33(nearest);
    return vec3(sqrt(max(d1,0.0)),sqrt(max(d2,0.0))-sqrt(max(d1,0.0)),cellSeed.y);
}
void mainImage(out vec4 color,in vec2 px){
    vec2 q=uvp(px);
    vec3 ro=vec3(0,0,3.5),rd=normalize(vec3(q,-2.6));
    float b=dot(ro,rd),disc=b*b-dot(ro,ro)+1.0;
    float edgeAA=max(fwidth(disc),1e-5);
    float cover=smoothstep(-edgeAA*.5,edgeAA*.5,disc);
    vec3 backdrop=vec3(.0025,.0036,.0065)*(1.0+2.2*exp(-dot(q,q)*1.85));
    float t=-b-sqrt(max(0.0,disc));
    vec3 p=ro+rd*t,n=normalize(p),obj=n;
    obj.xz=rot(mod(uTime*.155,2.0*PI))*obj.xz;

    float mineral=noise3(obj*7.8+vec3(2.4,1.1,4.8));
    vec3 f=loFracture(obj,mineral);
    float aa=max(fwidth(f.y),.0010);
    float crack=1.0-smoothstep(.021-aa,.056+aa,f.y);
    float core=1.0-smoothstep(.0055-aa*.3,.018+aa*.35,f.y);
    float halo=exp(-f.y*8.0);
    float seam=exp(-f.y*20.0);
    float highDetail=step(.5,uQuality);
    float grain=.5;
    float plate=f.z;
    float branch=0.0,hairline=0.0;
    if(uQuality>.5){
        grain=noise3(obj*31.0);
        // Branching micro-faults inherit the main fracture network instead of filling every plate.
        float branchPhase=dot(obj,vec3(18.4,-12.7,15.1))+2.4*mineral;
        float branchWave=abs(sin(branchPhase));
        branch=exp(-branchWave*31.0)*(1.0-smoothstep(.035,.145,f.y))
              *smoothstep(.18,.66,grain)*(.095+.17*plate);
        hairline=exp(-abs(sin(dot(obj,vec3(31.0,19.0,-27.0))+mineral*3.2))*48.0)
                *(1.0-smoothstep(.018,.075,f.y))*.035;
    }

    // Shallow fracture troughs, polished lips and fine volcanic grain perturb the surface normal.
    float relief=.0070*(mineral-.5)+.00115*(grain-.5)*highDetail
                +.0058*exp(-f.y*19.0)-.0085*crack-.0020*branch;
    vec3 dx=dFdx(p),dy=dFdy(p),r1=cross(dy,n),r2=cross(n,dx);
    float det=dot(dx,r1);
    vec3 grad=sign(det)*(dFdx(relief)*r1+dFdy(relief)*r2)/max(abs(det),1e-6);
    n=normalize(n-grad/(1.0+length(grad)*2.3));

    // Dense black glass, cell-to-cell mineral variation and a restrained cold-violet body tone.
    vec3 obsidian=mix(vec3(.0010,.0016,.0031),vec3(.013,.018,.031),mineral*mineral);
    vec3 cellTint=mix(vec3(.78,.88,1.08),vec3(1.13,.88,.73),plate);
    vec3 base=obsidian*cellTint+vec3(.0010,.0010,.0025)*grain;
    float rough=clamp(.064+.115*(1.0-mineral)+.135*crack+.04*grain,.07,.42);
    vec3 v=-rd,r=reflect(-v,n);
    float sx=(r.x+.38)/.205;
    float strip=exp(-sx*sx)*smoothstep(-.43,-.03,r.y)*(1.0-smoothstep(.69,.95,r.y));
    float sx2=(r.x-.82)/.13;
    float rim=exp(-sx2*sx2)*smoothstep(-.55,-.18,r.y)*(1.0-smoothstep(.22,.62,r.y));
    float fx=(r.x-.69)/.24;
    float fill=exp(-fx*fx)*smoothstep(-.68,-.22,r.y)*(1.0-smoothstep(.24,.67,r.y));
    vec3 env=vec3(.013,.018,.030)+strip*vec3(2.3,2.1,1.92)
            +rim*vec3(.38,.58,.94)+fill*vec3(.23,.52,.90);
    float nv=sat(dot(n,v));
    vec3 c=base*.24+fresnel(nv,vec3(.042,.044,.055))*env*(1.0-.66*rough);
    c+=brdf(base,.05,rough,n,v,normalize(vec3(-.6,.8,1.)),vec3(1.18,1.07,.98));

    // A thin-film edge response reveals the glass without replacing its obsidian identity.
    float g=1.0-nv;
    float grazing=g*g*g*sqrt(max(g,0.0));
    float filmPhase=2.25*mineral+1.65*dot(obj,vec3(1.2,-.8,1.6))+uTime*.025;
    vec3 film=pal(filmPhase)*(.012+.027*grazing);
    float innerRefraction=pow(1.0-nv,2.0)*(.5+.5*sin(5.0*mineral+dot(obj,vec3(2.0,1.0,-3.0))));
    c+=film+innerRefraction*vec3(.006,.009,.018);

    // Continuous traveling heat: the pulse phase is object-space continuous across cell borders.
    float phase=dot(obj,vec3(3.8,-4.7,5.2))+mineral*5.2-uTime*.92;
    float wave=.5+.5*sin(phase);
    float pulse=.28+.72*wave*wave*wave*wave;
    float current=.5+.5*sin(uTime*1.08-dot(obj,vec3(7.0,-4.0,5.0))+mineral*3.4);
    float heat=.88+.12*sin(uTime*.55+dot(obj,vec3(1.2,3.2,-2.1)));
    float ember=0.72+0.28*current;
    c+=halo*vec3(.018,.0038,.0011)*heat;
    c+=seam*vec3(.082,.013,.0024)*pulse;
    c+=crack*vec3(.40,.045,.0065)*heat;
    c+=core*vec3(2.95,.40,.068)*pulse*ember;
    c+=branch*vec3(.42,.052,.008)*(0.52+.48*pulse);
    c+=hairline*vec3(.17,.050,.016);
    c+=fresnel(nv,vec3(.032))*vec3(.030,.058,.105);
    color=vec4(tone(mix(backdrop,c,cover)),1.0);
}
