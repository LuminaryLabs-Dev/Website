// Kiln Glaze — celadon crazing beneath a layered, kiln-fired glass surface.
float kilnFresnel(float c){float f=1.-clamp(c,0.,1.);return .04+.96*f*f*f*f*f;}
float kilnBox(vec2 p,vec2 b,float r){vec2 q=abs(p)-b+r;return length(max(q,0.))+min(max(q.x,q.y),0.)-r;}
vec3 kilnLight(vec3 base,float rough,vec3 n,vec3 v,vec3 l,vec3 radiance){
    vec3 h=normalize(v+l);
    float nl=max(dot(n,l),0.);
    float nv=max(dot(n,v),.001);
    float nh=max(dot(n,h),0.);
    float vh=max(dot(v,h),0.);
    float a=max(.045,rough*rough);
    float a2=a*a;
    float d=nh*nh*(a2-1.)+1.;
    float D=a2/max(PI*d*d,.0001);
    float k=pow(rough+1.,2.)*.125;
    float Gv=nv/(nv*(1.-k)+k);
    float Gl=nl/(nl*(1.-k)+k);
    float F=kilnFresnel(vh);
    vec3 spec=vec3(D*Gv*Gl*F/max(4.*nv*max(nl,.001),.001));
    vec3 diff=base*(1.-F)/PI;
    return (diff+spec)*radiance*nl;
}
void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=uvp(pixel);
    vec2 warp=vec2(fb(p*1.35+vec2(2.7,5.1)),fb(p*1.35+vec2(8.2,1.9)))-.5;
    vec2 q=p*6.55+.34*warp;
    vec2 grid=floor(q),f=fract(q);
    float d1=10.,d2=10.,cellId=0.;
    for(int y=-1;y<=1;y++)for(int x=-1;x<=1;x++){
        vec2 g=vec2(float(x),float(y));
        vec2 seed=grid+g;
        vec2 jitter=.14+.72*vec2(h2(seed+vec2(1.7,9.2)),h2(seed+vec2(4.5,2.8)));
        float d=length(g+jitter-f);
        if(d<d1){d2=d1;d1=d;cellId=h2(seed+vec2(3.2,7.1));}
        else d2=min(d2,d);
    }
    float edge=d2-d1;
    float aa=max(fwidth(edge)*1.25,.0008);
    float crack=1.-smoothstep(.018-aa,.036+aa,edge);
    float rim=exp(-pow((edge-.056)/.025,2.));
    float pool=exp(-edge*21.);
    float interior=smoothstep(.025,.13,edge);
    float mineral=noise2(q*1.05+vec2(3.4,-2.1));
    float bloom=.58*warp.x+.42*warp.y+.5;
    float grain=noise2(q*11.0+vec2(8.1,3.7));
    float fineGrain=grain;
    vec3 deep=vec3(.025,.105,.090);
    vec3 jade=vec3(.105,.355,.285);
    vec3 pale=vec3(.49,.69,.52);
    vec3 base=mix(deep,jade,smoothstep(.20,.77,mineral));
    base=mix(base,pale,smoothstep(.43,.76,bloom)*.34);
    base=mix(base,vec3(.63,.72,.57),pow(cellId,5.)*.12);
    base*=.90+.18*grain;
    base*=.90+.12*interior;
    base+=vec3(.012,.021,.014)*(fineGrain-.5)*interior*(.35+.65*uQuality);

    // Shallow menisci, recessed crack beds and faint throwing rings shape the glaze.
    float wheelPhase=length(p+vec2(.16,-.11))*37.+warp.x*1.2;
    float wheelRidge=exp(-abs(sin(wheelPhase))*42.)*.0022;
    float height=.020*mineral+.008*grain+.006*sin(cellId*6.28318+mineral*2.);
    height-=.013*pool;
    height+=.007*rim+wheelRidge;
    vec3 n=normalize(vec3(-dFdx(height)*18.,-dFdy(height)*18.,1.));
    vec3 v=normalize(vec3(-p*.10,1.35));
    vec3 l1=normalize(vec3(-.48,.62,.95));
    vec3 l2=normalize(vec3(.82,-.24,.78));
    float rough=clamp(.145+.14*grain+.08*(1.-bloom)+.12*crack,.12,.46);
    vec3 fired=vec3(.010,.032,.030);
    base=mix(base,fired,crack*.94);
    float ao=1.-.34*crack-.12*pool;
    vec3 lit=base*.22;
    lit+=kilnLight(base,rough,n,v,l1,vec3(2.8,3.0,2.5));
    lit+=base*vec3(.15,.19,.18)*max(dot(n,l2),0.);
    float meniscusLight=rim*pow(max(dot(n,l1),0.),1.5);
    lit+=vec3(.10,.16,.105)*meniscusLight;

    // Two reflected studio softboxes drift slowly across the wet-looking glaze.
    float t=uTime;
    vec2 lightA=rot(-.38)*p;
    float driftA=.45*sin(t*.65)+.12*sin(t*.23);
    float softA=1.-smoothstep(.008,.052,kilnBox(lightA-vec2(driftA,.08),vec2(.052,.58),.042));
    vec2 lightB=rot(.57)*p;
    float driftB=.26*cos(t*.43+.8);
    float softB=1.-smoothstep(.008,.060,kilnBox(lightB-vec2(.48+driftB,-.12),vec2(.115,.24),.072));
    float reflection=softA*(.18+.22*pow(max(n.z,0.),3.))+softB*(.10+.18*pow(max(n.z,0.),4.));
    lit+=vec3(.72,.82,.72)*reflection;
    lit*=ao;
    lit+=vec3(.012,.024,.016)*(fineGrain-.5)*interior;
    float edgeGlow=rim*(.35+.65*max(dot(n,l2),0.));
    lit+=vec3(.028,.055,.037)*edgeGlow;

    // A restrained warm kiln bloom gives the celadon a fired, mineral depth.
    float kilnBloom=exp(-dot(p-vec2(-.62,.48),p-vec2(-.62,.48))*1.35);
    lit=mix(lit,lit*vec3(1.08,1.035,.94),kilnBloom*.12);
    lit=lit/(1.+lit*.72);
    lit=pow(max(lit,0.),vec3(1./2.2));
    color=vec4(clamp(lit,0.,1.),1.);
}
