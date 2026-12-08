// Möbius Ribbon — a precessing opalescent sculpture whose single boundary carries a travelling light.
vec3 mrRotate(vec3 p){
    // A restrained, periodic precession keeps the half-twist readable at every phase.
    p.yz=rot(.72+.05*sin(uTime*.16))*p.yz;
    p.xz=rot(.92+.075*sin(uTime*.13)+uTime*.008)*p.xz;
    return p;
}
vec3 mrPoint(float a,float s){
    float h=.5*a;
    float r=.58+s*cos(h);
    vec3 p=mrRotate(vec3(r*cos(a),r*sin(a),s*sin(h)));
    float perspective=2.65/max(1.65,2.65-p.z);
    p.xy*=perspective*1.16;
    return p;
}
vec3 mrNormal(float a,float s){
    // Differentiate the canonical Mobius parameterization, then carry the
    // derivatives through the camera rotation and projective screen mapping.
    float h=.5*a,ch=cos(h),sh=sin(h);
    float r=.58+s*ch,dr=-.5*s*sh;
    vec3 da=vec3(dr*cos(a)-r*sin(a),dr*sin(a)+r*cos(a),.5*s*ch);
    vec3 ds=vec3(ch*cos(a),ch*sin(a),sh);
    da.yz=rot(.72+.05*sin(uTime*.16))*da.yz;
    da.xz=rot(.92+.075*sin(uTime*.13)+uTime*.008)*da.xz;
    ds.yz=rot(.72+.05*sin(uTime*.16))*ds.yz;
    ds.xz=rot(.92+.075*sin(uTime*.13)+uTime*.008)*ds.xz;
    vec3 point=mrRotate(vec3(r*cos(a),r*sin(a),s*sh));
    float zDen=max(1.65,2.65-point.z);
    float k=2.65*1.16/zDen;
    vec3 pa=vec3(k*(da.x+point.x*da.z/zDen),k*(da.y+point.y*da.z/zDen),da.z);
    vec3 ps=vec3(k*(ds.x+point.x*ds.z/zDen),k*(ds.y+point.y*ds.z/zDen),ds.z);
    vec3 n=normalize(cross(pa,ps));
    n*=n.z<0.?-1.:1.;
    return n;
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
    float phase=.5+.5*cos(2.*t-uTime*.18+7.*s*s);
    // The signed transverse coordinate is seam-invariant when paired with
    // cos(a/2): (a,s) and (a+2pi,-s) describe the same point on the strip.
    float twistCoord=s*cos(.5*t);
    float weave=.5+.5*cos(54.*twistCoord+3.4*sin(2.*t-uTime*.075));
    float hue=.50+.105*sin(2.*t-uTime*.12)+.055*cos(5.*t+18.*twistCoord);
    float ndv=max(0.,dot(n,vdir));
    float grazing=pow(1.-ndv,2.15);
    hue+=.075*grazing;
    vec3 spectral=.5+.5*cos(6.28318*(hue+vec3(0.,.30,.62)));
    vec3 sea=mix(vec3(.012,.055,.082),vec3(.055,.39,.43),.22+.62*phase);
    vec3 base=mix(sea,spectral,.34+.24*grazing);
    float etch=.5+.5*cos(76.*abs(s)+2.5*cos(3.*t)-uTime*.055);
    float grooves=smoothstep(.82,.99,etch);
    float filigree=smoothstep(.84,.99,weave);
    base*=.86+.09*grooves+.09*filigree;
    float flow=pow(max(0.,cos(t-uTime*.30)),22.);
    base+=flow*vec3(.065,.17,.19);
    vec3 shaded=tone(studio(base,.42,.19,n,vdir)*1.48+base*.14);
    shaded+=spectral*grazing*.105;
    shaded+=pow(1.-ndv,3.2)*vec3(.026,.105,.125);
    float edgeDist=.18-abs(s);
    float rail=1.-smoothstep(.002,.026,edgeDist);
    vec3 gold=tone(studio(vec3(.92,.52,.18),.58,.17,n,vdir)*1.70);
    gold=mix(gold,vec3(1.0,.72,.36),.52)+vec3(.15,.075,.022);
    shaded=mix(shaded,gold,rail*.99);
    float innerInlay=exp(-pow((edgeDist-.027)/.0045,2.));
    shaded=mix(shaded,vec3(.30,.83,.79),innerInlay*.42);
    float spine=exp(-pow(s/.007,2.));
    shaded=mix(shaded,vec3(.34,.86,.82),spine*.30);
    // A single seam-compatible filament crosses the ribbon as its local
    // transverse direction turns through the half-twist.
    float twistPath=s-.112*cos(.5*t);
    float filamentGlow=exp(-pow(twistPath/.026,2.));
    float filament=exp(-pow(twistPath/.0085,2.));
    shaded+=filamentGlow*vec3(.018,.060,.078);
    shaded=mix(shaded,vec3(.76,.91,.94),filament*.68);
    // The Mobius boundary is one 4pi loop: the two transverse edges
    // exchange identity after one 2pi revolution.
    float boundaryPhase=mod(uTime*.55,4.*PI);
    float boundaryCoord=t+(s<0.?2.*PI:0.);
    float da=abs(boundaryCoord-boundaryPhase);
    da=min(da,4.*PI-da);
    float across=exp(-pow((abs(s)-.18)/.021,2.));
    float marker=exp(-pow(da/.092,2.))*across;
    float tail=exp(-pow((da-.17)/.145,2.))*across;
    float halo=exp(-pow(da/.31,2.))*across;
    shaded+=halo*vec3(.060,.036,.014);
    shaded+=marker*vec3(1.05,.72,.38)+tail*vec3(.19,.115,.045);
    col=mix(col,shaded,coverage);
}
void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=uvp(pixel);
    float radius=length(p);
    float vignette=1.-.27*smoothstep(.32,1.50,radius);
    vec3 c=vec3(.020,.031,.049)+vec3(.070,.105,.132)*exp(-radius*radius*1.55);
    c+=exp(-pow((radius-.60)/.36,2.))*vec3(.014,.034,.043);
    c+=exp(-dot(p*vec2(.92,1.08),p*vec2(.92,1.08))*2.8)*vec3(.006,.016,.022);
    vec2 shadowP=(p-vec2(.015,-.72))*vec2(1.55,7.2);
    c*=1.-.30*exp(-dot(shadowP,shadowP));
    float depth=-10.;
    int steps=uQuality>.5?56:40;
    if(radius<.91){
        float da=2.*PI/float(steps);
        vec3 q=mrPoint(0.,-.18),r=mrPoint(0.,.18);
        for(int i=0;i<56;i++){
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
