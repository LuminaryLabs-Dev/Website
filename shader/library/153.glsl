// Kiln Glaze — celadon crazing, lathe marks and mineral depth beneath fired glass.
float kilnFresnel(float c){float f=1.-clamp(c,0.,1.);return .04+.96*f*f*f*f*f;}
float kilnBox(vec2 p,vec2 b,float r){vec2 q=abs(p)-b+r;return length(max(q,0.))+min(max(q.x,q.y),0.)-r;}
vec3 kilnCell(vec2 p){
    vec2 g=floor(p),f=fract(p);float a=10.,b=10.,id=0.;
    for(int y=-1;y<=1;y++)for(int x=-1;x<=1;x++){
        vec2 o=vec2(float(x),float(y)),s=g+o;
        vec2 j=.12+.76*vec2(h2(s+vec2(1.7,9.2)),h2(s+vec2(4.5,2.8)));
        vec2 delta=o+j-f;float d=length(vec2(delta.x*1.04,delta.y*.94));
        if(d<a){b=a;a=d;id=h2(s+vec2(3.2,7.1));}else b=min(b,d);
    }
    return vec3(a,b,id);
}
vec3 kilnLight(vec3 base,float rough,vec3 n,vec3 v,vec3 l,vec3 radiance){
    vec3 h=normalize(v+l+vec3(.00001));float nl=max(dot(n,l),0.),nv=max(dot(n,v),.001),nh=max(dot(n,h),0.),vh=max(dot(v,h),0.);
    float a=max(.045,rough*rough),a2=a*a,d=nh*nh*(a2-1.)+1.;float D=a2/max(PI*d*d,.0001);
    float k=pow(rough+1.,2.)*.125,Gv=nv/(nv*(1.-k)+k),Gl=nl/(nl*(1.-k)+k),F=kilnFresnel(vh);
    vec3 spec=vec3(D*Gv*Gl*F/max(4.*nv*max(nl,.001),.001));
    return (base*(1.-F)/PI+spec)*radiance*nl;
}
void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=uvp(pixel);float t=uTime;
    vec2 warp=vec2(fb(p*1.38+vec2(2.7,5.1)),fb(p*1.38+vec2(8.2,1.9)))-.5;
    vec2 sweep=p-vec2(-.18,.10);
    float sweepR2=dot(sweep,sweep),sweepRadius=sqrt(sweepR2);
    float twist=.14*sin(sweepR2*3.2+warp.x*1.2);
    vec2 turned=sweep+vec2(-sweep.y,sweep.x)*twist;
    vec2 q0=turned*6.05+warp*1.28;
    vec2 q=vec2(q0.x+.18*q0.y,q0.y-.105*q0.x);
    vec3 cell=kilnCell(q);float edge=cell.y-cell.x,id=cell.z;
    float aa=max(fwidth(edge)*1.3,.00065);
    float crackWidth=.009+.008*fract(id*17.17+cell.x*7.13);
    float crack=1.-smoothstep(crackWidth-aa,crackWidth+aa,edge);
    float meniscus=exp(-pow((edge-(crackWidth*2.0+.021))/.018,2.));
    float pool=exp(-edge*25.);float interior=smoothstep(crackWidth*2.4,.15,edge);

    float mineral=.5+warp.x;
    float bloom=noise2(p*2.25+warp.yx*1.15+vec2(3.4,-2.1));
    float grain=noise2(q*16.0+vec2(8.1,3.7));
    float micro=grain;
    float cloud=smoothstep(.23,.81,.58*mineral+.42*bloom);

    vec3 abyss=vec3(.006,.032,.039),deep=vec3(.015,.082,.083);
    vec3 jade=vec3(.055,.255,.218),celadon=vec3(.31,.57,.425),opal=vec3(.70,.79,.64);
    vec3 base=mix(abyss,deep,smoothstep(.04,.63,mineral));
    base=mix(base,jade,smoothstep(.18,.78,bloom)*.68);
    base=mix(base,celadon,cloud*.56);
    base=mix(base,opal,pow(max(0.,cloud-.64),1.55)*.46);
    base=mix(base,vec3(.54,.64,.49),pow(id,5.)*.12);
    float detailLevel=mix(.35,1.,clamp(uQuality,0.,1.));
    base+=vec3(.024,.037,.023)*(grain-.5)*(.25+.75*interior)*detailLevel;
    base+=vec3(.010,.018,.014)*(micro-.5)*interior;
    base+=vec3(.026,.040,.029)*meniscus*.22;

    // Throwing rings, a shallow convex sweep and pooled crack edges shape the surface.
    float radius=sweepRadius;
    float ringPhase=radius*34.+warp.x*1.8+warp.y*.75;
    float rings=exp(-abs(sin(ringPhase))*48.);
    base+=vec3(.025,.039,.028)*rings*.24;
    float height=.017*mineral+.011*bloom+.0048*sin(id*6.28318+mineral*2.2);
    height-=.014*pool;height+=.009*meniscus+rings*.0052;
    height+=-.013*dot(p,p);
    height+=(.0012*(grain-.5)+.0008*(micro-.5))*detailLevel;
    vec3 n=normalize(vec3(-dFdx(height)*23.,-dFdy(height)*23.,1.));
    vec3 v=normalize(vec3(-p*.13,1.28));
    vec3 l1=normalize(vec3(-.48,.62,.95)),l2=normalize(vec3(.82,-.24,.78));
    float rough=clamp(.12+.13*grain+.065*(1.-bloom)+.14*crack+.025*rings*detailLevel,.105,.40);
    vec3 fired=vec3(.003,.014,.017);base=mix(base,fired,crack*.965);
    float ao=1.-.39*crack-.16*pool;
    vec3 lit=base*.16;
    lit+=kilnLight(base,rough,n,v,l1,vec3(3.2,3.3,2.85));
    lit+=base*vec3(.16,.22,.19)*max(dot(n,l2),0.);
    lit+=vec3(.105,.15,.112)*meniscus*pow(max(dot(n,l1),0.),1.3);
    lit+=vec3(.035,.054,.039)*rings*(.22+.78*max(dot(n,l2),0.));

    // Reflected softboxes move over a stable fired surface; the glaze itself does not slide.
    vec2 a=rot(-.42)*p;float driftA=.40*sin(t*.43)+.10*sin(t*.17);
    float boxA=1.-smoothstep(.005,.048,kilnBox(a-vec2(driftA,.04),vec2(.052,.61),.045));
    vec2 b=rot(.62)*p;float driftB=.25*cos(t*.31+.8);
    float boxB=1.-smoothstep(.008,.064,kilnBox(b-vec2(.46+driftB,-.12),vec2(.12,.24),.078));
    float reflection=boxA*(.14+.24*pow(max(n.z,0.),3.))+boxB*(.08+.17*pow(max(n.z,0.),4.));
    lit+=vec3(.78,.89,.79)*reflection;
    lit*=ao;
    lit+=vec3(.034,.060,.041)*meniscus*(.25+.75*max(dot(n,l2),0.));
    float warm=exp(-dot(p-vec2(-.58,.46),p-vec2(-.58,.46))*1.18);
    lit=mix(lit,lit*vec3(1.09,1.035,.92),warm*.13);
    lit=lit/(1.+lit*.70);lit=pow(max(lit,0.),vec3(1./2.2));
    color=vec4(clamp(lit,0.,1.),1.);
}
