int hcIndex(ivec2 p,int side){
    int d=0;
    for(int s=32;s>0;s/=2){
        if(s>=side) continue;
        int rx=(p.x&s)>0?1:0;
        int ry=(p.y&s)>0?1:0;
        d+=s*s*((3*rx)^ry);
        if(ry==0){if(rx==1)p=ivec2(s-1)-p;p=p.yx;}
    }
    return d;
}
ivec2 hcPoint(int d,int side){
    ivec2 p=ivec2(0);
    for(int s=1;s<64;s*=2){
        if(s>=side) break;
        int rx=(d/2)&1;
        int ry=(d^rx)&1;
        if(ry==0){if(rx==1)p=ivec2(s-1)-p;p=p.yx;}
        p+=s*ivec2(rx,ry);
        d/=4;
    }
    return p;
}
void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=uvp(pixel);
    int side=uQuality>.5?64:32;
    int last=side*side-1;
    vec2 q=(p*.54+.5)*float(side);
    ivec2 cell=ivec2(floor(q));
    vec2 f=fract(q);
    float radial=length(p);
    vec3 c=vec3(.0022,.005,.014)+vec3(.016,.030,.055)*exp(-radial*radial*.42);
    bool inside=all(greaterThanEqual(cell,ivec2(0)))&&all(lessThan(cell,ivec2(side)));
    if(inside){
        vec2 blockF=fract(q/8.);
        vec2 blockEdge=min(blockF,1.-blockF);
        float macroGrid=1.-smoothstep(.012,.045,min(blockEdge.x,blockEdge.y));
        float macroNode=exp(-dot(blockEdge,blockEdge)*460.);
        c+=vec3(.010,.034,.052)*macroGrid;
        c+=vec3(.012,.040,.058)*macroNode;
        int a=hcIndex(cell,side);
        float d=5.;
        float along=float(a);
        vec2 tangent=vec2(1.,0.);
        if(a>0){
            vec2 k=vec2(hcPoint(a-1,side)-cell);
            float v=clamp(dot(f-.5,k),0.,.5);
            float z=length(f-.5-k*v);
            if(z<d){d=z;along=float(a)-v;tangent=-k;}
        }
        if(a<last){
            vec2 k=vec2(hcPoint(a+1,side)-cell);
            float v=clamp(dot(f-.5,k),0.,.5);
            float z=length(f-.5-k*v);
            if(z<d){d=z;along=float(a)+v;tangent=k;}
        }
        float aa=max(.010,float(side)*1.04/min(uResolution.x,uResolution.y));
        float u=clamp(along/float(last),0.,1.);
        float phase=6.2831853*4.75*u-uTime*2.05;
        float pulse=pow(max(0.,cos(phase)),24.);
        float tail=pow(max(0.,cos(phase-.34)),6.5);
        float echo=pow(max(0.,cos(phase-.82)),2.4);
        float slow=.5+.5*cos(6.2831853*(1.5*u-uTime*.028));
        float mid=.5+.5*cos(6.2831853*(16.*u-uTime*.055));
        float fine=.5+.5*cos(6.2831853*(64.*u-uTime*.16));
        float spark=pow(max(0.,cos(6.2831853*(24.*u)-uTime*2.6)),34.);
        float node=pow(max(0.,cos(6.2831853*(8.*u)-uTime*.32)),26.);
        float radius=(side==64?.086:.093)*(.94+.10*tail);
        float line=1.-smoothstep(radius-aa*.48,radius+aa*.48,d);
        float core=1.-smoothstep(radius*.34-aa*.18,radius*.34+aa*.18,d);
        float sheath=exp(-d*7.2);
        float aura=exp(-d*2.8);
        vec2 normal=vec2(-tangent.y,tangent.x);
        float lateral=dot(f-.5,normal);
        float edge=exp(-abs(abs(lateral)-radius*.72)*86.)*line;
        vec3 body=mix(vec3(.014,.16,.27),vec3(.045,.34,.46),.28*slow+.18*mid);
        c+=body*(.78*line+.24*sheath+.035*aura);
        c+=vec3(.08,.25,.38)*(.12*edge);
        c+=vec3(.045,.12,.22)*(.055*echo*sheath);
        c+=vec3(1.72,.47,.10)*(.98*pulse*line+.32*tail*sheath+.05*echo*aura);
        c+=vec3(.82,.97,1.36)*(.52*pulse*core+.18*spark*exp(-d*23.)+.12*node*core);
        c+=vec3(.10,.30,.42)*(.035*fine*line);
        if(a==0||a==last){
            float endPulse=.78+.22*(.5+.5*cos(uTime*1.05));
            float end=exp(-dot(f-.5,f-.5)*88.);
            float ring=exp(-abs(length(f-.5)-.22)*58.);
            c+=vec3(.82,.97,1.36)*(.92*endPulse*end);
            c+=vec3(.10,.38,.62)*(.35*exp(-dot(f-.5,f-.5)*16.));
            c+=vec3(.22,.52,.68)*(.12*ring);
        }
    }
    float frameD=abs(max(abs(p.x),abs(p.y))-.965);
    float frameCore=exp(-frameD*112.);
    float innerFrame=abs(max(abs(p.x),abs(p.y))-.948);
    c+=vec3(.018,.060,.092)*frameCore;
    c+=vec3(.008,.022,.038)*exp(-frameD*18.);
    c+=vec3(.008,.025,.038)*exp(-innerFrame*150.);
    float vignette=smoothstep(1.72,.38,radial);
    c*=.79+.21*vignette;
    color=vec4(tone(c),1.);
}
