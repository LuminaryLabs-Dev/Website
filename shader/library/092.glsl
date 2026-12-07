// Möbius Ribbon — a precessing opalescent sculpture whose single boundary carries a travelling light.
vec3 mrRotate(vec3 p){
    p.yz=rot(.72+.08*sin(uTime*.19))*p.yz;
    p.xz=rot(.92+.08*sin(uTime*.15)+uTime*.03)*p.xz;
    return p;
}
vec3 mrPoint(float a,float s){
    float h=.5*a;
    float r=.58+s*cos(h);
    vec3 p=mrRotate(vec3(r*cos(a),r*sin(a),s*sin(h)));
    float perspective=2.65/max(1.65,2.65-p.z);
    p.xy*=perspective*1.055;
    return p;
}
vec3 mrNormal(float a,float s){
    float h=.5*a,ch=cos(h),sh=sin(h);
    float r=.58+s*ch,dr=-.5*s*sh;
    vec3 da=vec3(dr*cos(a)-r*sin(a),dr*sin(a)+r*cos(a),.5*s*ch);
    vec3 ds=vec3(ch*cos(a),ch*sin(a),sh);
    vec3 n=normalize(cross(da,ds));
    n.yz=rot(.72+.08*sin(uTime*.19))*n.yz;
    n.xz=rot(.92+.08*sin(uTime*.15)+uTime*.03)*n.xz;
    return normalize(n);
}
void mrTri(vec2 p,vec3 a,vec3 b,vec3 c,vec3 angles,vec3 widths,bool edgeAtB,inout float depth,inout vec3 col){
    vec2 v=b.xy-a.xy,w=c.xy-a.xy,q=p-a.xy;
    float det=v.x*w.y-v.y*w.x;
    if(abs(det)<.00001)return;
    float u=(q.x*w.y-q.y*w.x)/det;
    float k=(v.x*q.y-v.y*q.x)/det;
    vec3 bary=vec3(1.-u-k,u,k);
    float edge=edgeAtB?bary.y:bary.z;
    float aa=clamp(fwidth(edge)*1.35,.00035,.075);
    if(bary.x<0. || (edgeAtB?bary.z:bary.y)<0. || edge < -aa)return;
    float coverage=smoothstep(-aa,aa,edge);
    if(coverage<.001)return;
    vec3 invDepth=1./(2.65-vec3(a.z,b.z,c.z));
    float invD=dot(bary,invDepth);
    if(invD<=.0001)return;
    float z=2.65-1./invD;
    if(z<depth-1e-5)return;
    depth=max(depth,z);
    vec3 pb=bary*invDepth/invD;
    float t=dot(pb,angles),s=dot(pb,widths);
    vec3 n=mrNormal(t,s);
    n*=n.z<0.?-1.:1.;
    vec3 vdir=normalize(vec3(-p*.10,2.65));
    float phase=.5+.5*cos(2.*t-uTime*.22+7.*s*s);
    float hue=.485+.052*sin(2.*t-uTime*.14)+.034*s*s;
    vec3 spectral=.5+.5*cos(6.28318*(hue+vec3(0.,.27,.54)));
    vec3 sea=mix(vec3(.018,.095,.12),vec3(.085,.58,.56),.25+.50*phase);
    vec3 base=mix(sea,spectral,.19);
    float etch=.5+.5*cos(68.*abs(s)+2.2*cos(3.*t)-uTime*.075);
    float grooves=smoothstep(.78,.98,etch);
    base*=.90+.10*grooves;
    float flow=pow(max(0.,cos(t-uTime*.36)),20.);
    base+=flow*vec3(.085,.19,.19);
    vec3 shaded=tone(studio(base,.36,.22,n,vdir)*1.58+base*.12);
    shaded+=pow(1.-max(0.,dot(n,vdir)),3.)*vec3(.022,.095,.105);
    float edgeDist=.18-abs(s);
    float rail=1.-smoothstep(.002,.026,edgeDist);
    vec3 gold=tone(studio(vec3(.92,.52,.18),.58,.17,n,vdir)*1.70);
    gold=mix(gold,vec3(1.0,.72,.36),.52)+vec3(.15,.075,.022);
    shaded=mix(shaded,gold,rail*.99);
    float innerInlay=exp(-pow((edgeDist-.027)/.0045,2.));
    shaded=mix(shaded,vec3(.24,.72,.68),innerInlay*.38);
    float spine=exp(-pow(s/.007,2.));
    shaded=mix(shaded,vec3(.30,.80,.76),spine*.28);
    float boundaryPhase=mod(uTime*.55,4.*PI);
    float targetA=mod(boundaryPhase,2.*PI);
    float targetS=boundaryPhase<2.*PI?.18:-.18;
    float da=abs(t-targetA); da=min(da,2.*PI-da);
    float across=exp(-pow((s-targetS)/.021,2.));
    float marker=exp(-pow(da/.085,2.))*across;
    float tail=exp(-pow((da-.14)/.11,2.))*across;
    shaded+=marker*vec3(.46,.30,.10)+tail*vec3(.095,.065,.028);
    col=mix(col,shaded,coverage);
}
void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=uvp(pixel);
    float radius=length(p);
    float vignette=1.-.27*smoothstep(.32,1.50,radius);
    vec3 c=vec3(.020,.031,.049)+vec3(.070,.105,.132)*exp(-radius*radius*1.55);
    c+=exp(-pow((radius-.60)/.36,2.))*vec3(.012,.030,.037);
    vec2 shadowP=(p-vec2(.015,-.72))*vec2(1.55,7.2);
    c*=1.-.30*exp(-dot(shadowP,shadowP));
    float depth=-10.;
    int steps=uQuality>.5?44:32;
    if(radius<.91){
        float da=2.*PI/float(steps);
        vec3 q=mrPoint(0.,-.18),r=mrPoint(0.,.18);
        for(int i=0;i<44;i++){
            if(i>=steps)break;
            float a=float(i)*da,b=a+da;
            vec3 s=mrPoint(b,-.18),t=mrPoint(b,.18);
            mrTri(p,q,r,s,vec3(a,a,b),vec3(-.18,.18,-.18),true,depth,c);
            mrTri(p,r,t,s,vec3(a,b,b),vec3(.18,.18,-.18),false,depth,c);
            q=s;r=t;
        }
    }
    color=vec4(clamp(c*vignette,0.,1.),1.);
}
