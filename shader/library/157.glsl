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
void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=uvp(pixel);
    int side=uQuality>.5?64:32;
    int last=side*side-1;
    vec2 q=(p*.54+.5)*float(side);
    ivec2 i=ivec2(floor(q));
    vec2 f=fract(q);
    float radial=length(p);
    vec3 c=vec3(.0035,.007,.018)+vec3(.012,.021,.039)*exp(-radial*radial*.55);
    if(all(greaterThanEqual(i,ivec2(0)))&&all(lessThan(i,ivec2(side)))){
        int a=hcIndex(i,side);
        float d=5.;
        float along=float(a);
        for(int j=0;j<4;j++){
            ivec2 k=j==0?ivec2(1,0):j==1?ivec2(-1,0):j==2?ivec2(0,1):ivec2(0,-1);
            ivec2 n=i+k;
            if(all(greaterThanEqual(n,ivec2(0)))&&all(lessThan(n,ivec2(side)))){
                int b=hcIndex(n,side);
                if(abs(b-a)==1){
                    float v=clamp(dot(f-.5,vec2(k)),0.,.5);
                    float z=length(f-.5-vec2(k)*v);
                    if(z<d){d=z;along=float(a)+float(b-a)*v;}
                }
            }
        }
        float aa=max(.012,float(side)*1.08/min(uResolution.x,uResolution.y));
        float phase=6.2831853*5.5*along/float(last)-uTime*1.72;
        float crest=pow(max(0.,cos(phase)),16.);
        float wake=pow(max(0.,cos(phase-.40)),5.5);
        float echo=pow(max(0.,cos(phase-.88)),2.5);
        float tide=.5+.5*cos(phase*.5+.55*sin(along*.0012));
        float bead=pow(max(0.,cos(along*.105-uTime*2.15)),34.);
        float radius=(side==64?.092:.097)*(.95+.09*wake);
        float line=1.-smoothstep(radius-aa*.48,radius+aa*.48,d);
        float core=1.-smoothstep(radius*.28-aa*.20,radius*.28+aa*.20,d);
        float halo=exp(-d*10.);
        float bloom=exp(-d*3.1);
        vec3 cyan=vec3(.024,.22,.36);
        vec3 blue=vec3(.055,.34,.48);
        vec3 amber=vec3(1.62,.49,.12);
        vec3 ice=vec3(.78,.96,1.32);
        c+=mix(cyan,blue,.20*tide)*(.66*line+.18*halo+.020*bloom);
        c+=vec3(.10,.17,.34)*(.035*echo*halo);
        c+=amber*(1.18*crest*line+.22*wake*halo+.030*echo*bloom);
        c+=ice*(.48*crest*core+.22*bead*exp(-d*25.));
        if(a==0||a==last){
            float endPulse=.76+.24*(.5+.5*cos(uTime*1.18));
            float end=exp(-dot(f-.5,f-.5)*88.);
            c+=ice*(.82*endPulse*end);
            c+=vec3(.10,.34,.56)*(.32*exp(-dot(f-.5,f-.5)*17.));
        }
    }
    float frameD=abs(max(abs(p.x),abs(p.y))-.965);
    float frameCore=exp(-frameD*105.);
    c+=vec3(.016,.052,.082)*frameCore;
    c+=vec3(.006,.018,.032)*exp(-frameD*19.);
    float vignette=smoothstep(1.66,.40,radial);
    c*=.80+.20*vignette;
    color=vec4(tone(c),1.);
}
