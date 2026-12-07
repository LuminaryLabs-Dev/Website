float mobDisc(vec2 p,vec2 r){return (length(p/r)-1.)*min(r.x,r.y);}
float mobShape(vec2 q,vec2 size,int kind){
    vec2 z=q/size;
    if(kind==0)return (length(z)-1.)*min(size.x,size.y);
    if(kind==1)return (abs(z.x)+abs(z.y)-1.)*min(size.x,size.y);
    if(kind==2){vec2 a=abs(z);return (max(a.x*.8660254+a.y*.5,a.y)-.94)*min(size.x,size.y);}
    if(kind==3)return (length(vec2(z.x*.78,z.y*1.12))-1.)*min(size.x,size.y);
    return (abs(length(z)-.72)-.17)*min(size.x,size.y);
}
vec3 pendantBase(int tier,int side){
    if(tier==0)return side==0?vec3(.72,.16,.105):vec3(.77,.43,.075);
    if(tier==1)return side==0?vec3(.055,.32,.37):vec3(.69,.16,.11);
    if(tier==2)return side==0?vec3(.76,.43,.09):vec3(.055,.31,.36);
    if(tier==3)return side==0?vec3(.67,.14,.10):vec3(.10,.37,.39);
    return side==0?vec3(.08,.34,.38):vec3(.75,.42,.08);
}
vec3 enamelShade(vec2 q,vec2 size,int tier,int side){
    vec2 z=q/size;
    vec3 n=normalize(vec3(-z.x*.82,-z.y*.76,1.04));
    vec3 l=vec3(-.38,.66,.72);
    float diffuse=.28+.72*max(dot(n,l),0.);
    float spec=max(dot(n,vec3(-.20,.34,.92)),0.);
    float s2=spec*spec,s4=s2*s2,s8=s4*s4,s16=s8*s8;
    float edge=1.-max(n.z,0.);edge*=edge;edge*=edge;
    float facet=smoothstep(-.46,.44,z.x*.72-z.y*.31);
    vec3 base=pendantBase(tier,side);
    vec3 c=base*diffuse*mix(.86,1.14,facet);
    c+=vec3(1.,.88,.70)*s16*.58;
    c+=base*edge*.25;
    float streak=(1.-smoothstep(.02,.30,abs(z.x+.28)))*smoothstep(-.42,.08,z.y);
    c+=vec3(.94,.86,.71)*streak*.14;
    return c;
}
float lineCoverage(float d,float radius,float aa){return 1.-smoothstep(radius-aa,radius+aa,d);}
void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=uvp(pixel);
    float aa=2./min(uResolution.x,uResolution.y);
    float aspect=uResolution.x/uResolution.y;
    float portraitBoost=1.-smoothstep(.75,1.2,aspect);
    float zoom=1.02+.23*portraitBoost;
    p/=zoom;

    // Warm atelier paper, with low-cost grain and a soft gallery spotlight.
    vec3 paper=mix(vec3(.77,.69,.54),vec3(.97,.91,.78),sat(.55+p.y*.30));
    paper*=.965+.065*noise2(p*7.5);
    
    float vignette=smoothstep(.35,2.0,length(p*vec2(.78,.64)));
    paper*=.985-.055*vignette;
    paper+=vec3(.018,.014,.010)*exp(-dot(p*vec2(.68,.92),p*vec2(.68,.92))*1.25);
    vec3 c=paper;

    // Visible ceiling mount and continuous central suspension.
    vec2 mount=vec2(0.,.92);
    float mountCable=seg(p,vec2(0.,1.42),mount);
    c=mix(c,vec3(.24,.18,.11),lineCoverage(mountCable,.010,aa));
    c=mix(c,vec3(.88,.68,.36),lineCoverage(mountCable,.003,aa*.55));
    float mountD=mobDisc(p-mount,vec2(.044,.026));
    c=mix(c,vec3(.27,.19,.10),1.-smoothstep(-aa,aa,mountD));
    c=mix(c,vec3(.94,.72,.39),1.-smoothstep(-aa*.2,aa,mountD+.005));
    c=mix(c,vec3(1.,.91,.68),.72*(1.-smoothstep(.002,.008,length(p-mount-vec2(-.007,.008)))));

    vec2 previous=mount;
    float parent=0.;
    for(int j=0;j<5;j++){
        float i=float(j);
        float phase=uTime*.43-i*.88;
        float drive=.64*sin(phase)+.15*sin(uTime*.77+i*1.33);
        float a=drive+.12*parent;
        parent=a;
        vec2 pivot=vec2(.014*sin(uTime*.22+i*.43),.65-i*.31);
        float lengthArm=.585-i*.016;
        vec2 axis=vec2(cos(a),.23*sin(a));
        vec2 arm=lengthArm*axis;
        vec2 left=pivot-arm,right=pivot+arm;

        // One central cable and one shaded brass crossbar per tier.
        float spineD=seg(p,previous,pivot);
        c=mix(c,vec3(.25,.19,.12),lineCoverage(spineD,.006,aa));
        c=mix(c,vec3(.87,.67,.37),lineCoverage(spineD,.0022,aa*.5));
        previous=pivot;

        float barD=seg(p,left,right);
        float barShadow=lineCoverage(barD,.017,aa*2.);
        c=mix(c,vec3(.25,.17,.095),barShadow*.19);
        c=mix(c,vec3(.18,.13,.08),lineCoverage(barD,.010,aa));
        c=mix(c,vec3(.70,.49,.22),lineCoverage(barD,.0066,aa*.7));
        c=mix(c,vec3(.99,.83,.54),lineCoverage(barD,.0015,aa*.5));

        float pivotD=mobDisc(p-pivot,vec2(.025,.025));
        c=mix(c,vec3(.26,.18,.09),1.-smoothstep(-aa,aa,pivotD));
        c=mix(c,vec3(.91,.69,.35),1.-smoothstep(-aa*.2,aa,pivotD+.005));

        for(int k=0;k<2;k++){
            vec2 anchor=k==0?left:right;
            float pendPhase=uTime*.78+i*1.29+float(k)*1.72;
            float swing=.15*sin(pendPhase)+.065*a;
            float drop=.132+.010*mod(i+float(k),3.);
            vec2 bob=anchor+vec2(sin(swing)*drop,-cos(swing)*drop);
            vec2 size=vec2(.105+.006*mod(i+float(k),2.),.080+.005*mod(i+2.*float(k),3.));
            int kind=(j*2+k)%5;

            float threadD=seg(p,anchor,bob);
            c=mix(c,vec3(.20,.15,.10),lineCoverage(threadD,.0036,aa));
            c=mix(c,vec3(.90,.73,.45),lineCoverage(threadD,.00125,aa*.4));
            float roll=.075*sin(uTime*.49+i*.91+float(k)*2.1)+.032*a;
            vec2 delta=p-bob;
            vec2 q=delta+vec2(roll*delta.y,-roll*delta.x);
            // Bound the expensive pendant work to its local silhouette and shadow footprint.
            if(abs(q.x)<size.x*1.72&&abs(q.y)<size.y*1.72){
                vec2 shadowQ=(q-vec2(.030,-.026))/(size*1.28);
                float shadowR=length(shadowQ);
                float shadowFade=max(0.,1.-max(shadowR-.55,0.)/.60);
                float shadowAlpha=.13*shadowFade*shadowFade;
                c=mix(c,vec3(.29,.21,.13),shadowAlpha);
                float shape=mobShape(q,size,kind);
                if(shape<aa){
                    float coverage=1.-smoothstep(-aa,aa,shape);
                    c=mix(c,vec3(.17,.115,.07),1.-smoothstep(-aa*.15,aa,shape));
                    c=mix(c,enamelShade(q,size,j,k),coverage);
                    float rim=1.-smoothstep(.001,.010,abs(shape));
                    c=mix(c,vec3(.31,.22,.13),rim*.22);
                    vec2 z=q/size;
                    float glint=(1.-smoothstep(.08,.62,length(z-vec2(-.34,.38))))*smoothstep(-.25,.15,z.y);
                    c+=vec3(.17,.14,.09)*glint*coverage;
                }
            }
        }
    }
    color=vec4(c,1.);
}
