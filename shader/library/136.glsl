// Pass 3 — refine volumetric dust, beam penumbra, gallery detailing and frame-rate cost.
float galleryArch(vec2 p,float x){
    vec2 q=p-vec2(x,.18);
    float rect=max(abs(q.x)-.17,max(-q.y-.43,q.y));
    float cap=length(q)-.17;
    return min(rect,cap);
}
float hgPhase(float mu,float g){
    float d=max(.045,1.+g*g-2.*g*mu);
    return (1.-g*g)/(4.*PI*d*sqrt(d));
}
float softShaft(float x){
    float wide=exp(-x*x*76.);
    float core=exp(-x*x*520.);
    return wide*.72+core*.28;
}
void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=uvp(pixel);
    float aspect=uResolution.x/uResolution.y;
    p.x*=min(1.,1.28/aspect);
    p.y*=min(1.,aspect/.72);
    float t=uTime;
    vec3 ro=vec3(0.,.12,-4.1);
    vec3 rd=normalize(vec3(p.x*.72,p.y*.72,1.));
    vec3 sum=vec3(0.);
    float trans=1.;
    int steps=uQuality<.5?14:20;
    float ds=7.1/float(steps);
    float mu=clamp(dot(-rd,normalize(vec3(-.10,-.36,-1.))),-1.,1.);
    float phase=clamp(hgPhase(mu,.48)*15.,.52,1.20);
    for(int i=0;i<20;i++){
        if(i>=steps||trans<.018)break;
        float z=(float(i)+.5)*ds;
        vec3 q=ro+rd*z;
        vec3 flow=vec3(t*.032,-t*.064,t*.018);
        float n=noise3(q*2.45+flow);
        float ribbon=.5+.5*sin(q.x*4.1+q.y*2.75+q.z*1.2+t*.22);
        float height=smoothstep(-1.65,-.48,q.y)*(1.-smoothstep(2.0,2.8,q.y));
        float density=(.008+.145*n*n)*mix(.70,1.22,ribbon)*height;
        float drift=.022*sin(t*.19+q.z*.22);
        float bx0=p.x+.34*p.y+.47+drift;
        float bx1=p.x-.015*p.y-.015-.7*drift;
        float bx2=p.x-.31*p.y-.47+.85*drift;
        float b0=softShaft(bx0);
        float b1=softShaft(bx1);
        float b2=softShaft(bx2);
        float depth=smoothstep(-3.75,-2.75,q.z)*(1.-smoothstep(2.45,3.12,q.z));
        float pulse=.94+.06*sin(q.z*1.4+t*.42);
        vec3 radiance=(b0*vec3(2.25,1.20,.46)+b1*vec3(1.92,1.38,.76)+b2*vec3(2.02,1.02,.40))*depth*pulse;
        float extinction=density*1.10;
        float alpha=1.-exp(-extinction*ds);
        vec3 ambient=vec3(.0035,.007,.013)+vec3(.010,.016,.022)*density*3.5;
        sum+=trans*alpha*(ambient+radiance*phase);
        trans*=1.-alpha;
    }
    vec3 wall=mix(vec3(.0025,.006,.013),vec3(.011,.018,.027),sat(p.y*.32+.52));
    wall+=vec3(.004,.006,.008)*noise2(p*vec2(13.,9.));
    vec3 c=sum+trans*wall;
    float beam0=softShaft(p.x+.34*p.y+.47);
    float beam1=softShaft(p.x-.015*p.y-.015);
    float beam2=softShaft(p.x-.31*p.y-.47);
    float shafts=beam0+beam1*.92+beam2*.84;
    float motes=star(p*vec2(23.,17.)+vec2(t*.060,-t*.12));
    motes+=.55*star(p*vec2(47.,35.)+vec2(-t*.085,-t*.075));
    motes+=.20*star(p*vec2(83.,62.)+vec2(t*.12,-t*.15));
    float dustVeil=.5+.5*sin(p.x*31.+p.y*23.+t*.32)*sin(p.y*41.-t*.24);
    c+=vec3(.74,.48,.21)*motes*sat(shafts*.92);
    c+=vec3(.035,.023,.010)*dustVeil*sat(shafts*.8)*(.25+.75*trans);
    float frame=0.;
    float innerShadow=0.;
    float sill=0.;
    for(int j=0;j<3;j++){
        float x=(float(j)-1.)*.48;
        float d=galleryArch(p,x);
        frame=max(frame,exp(-abs(d)*145.));
        innerShadow=max(innerShadow,1.-smoothstep(-.035,.012,d));
        sill=max(sill,exp(-pow((p.y+.25)*150.,2.))*(1.-smoothstep(.155,.19,abs(p.x-x))));
    }
    float sidePillar=exp(-pow((abs(p.x)-.82)*68.,2.))*smoothstep(-.67,-.56,p.y)*(1.-smoothstep(.75,.83,p.y));
    float pillarEdge=exp(-pow((abs(p.x)-.792)*110.,2.))*smoothstep(-.64,-.52,p.y)*(1.-smoothstep(.72,.80,p.y));
    float capital=exp(-pow((abs(p.x)-.82)*44.,2.))*exp(-pow((p.y-.73)*78.,2.));
    float cornice=exp(-pow((p.y-.82)*105.,2.));
    float baseboard=exp(-pow((p.y+.63)*125.,2.));
    c=mix(c,vec3(.007,.011,.018),sidePillar*.96+capital*.82);
    c+=vec3(.080,.052,.028)*pillarEdge*.40;
    c=mix(c,vec3(.007,.011,.017),cornice*.90+baseboard*.86);
    c=mix(c,vec3(.092,.061,.033),frame*.68);
    c=mix(c,c*vec3(.52,.62,.76),innerShadow*.13);
    c+=vec3(.15,.095,.045)*sill*.16;
    float floorMask=1.-smoothstep(-.67,-.61,p.y);
    float floorGlow=exp(-pow((p.y+.665)*8.5,2.));
    float perspective=1./max(.14,-p.y-.52);
    float groutX=exp(-pow(sin(p.x*perspective*5.7)*34.,2.));
    float groutY=exp(-pow(sin((p.y+.68)*39.)*30.,2.));
    float tile=max(groutX,groutY)*floorMask;
    c+=floorMask*floorGlow*(vec3(.010,.008,.006)+vec3(.014,.009,.005)*tile);
    c+=vec3(.105,.060,.023)*shafts*exp(-pow((p.y+.72)*8.,2.))*.15;
    c*=1.-.25*smoothstep(.80,1.32,length(p));
    color=vec4(clamp(tone(c),0.,1.),1.);
}
