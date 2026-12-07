// Thunderhead — bounded cumulonimbus, advancing shelf and intracloud illumination.
float thLobe(vec3 p,vec3 center,vec3 radii){return 1.-length((p-center)/radii);}
float thBody(vec3 p){
    float body=thLobe(p,vec3(-.15,-.28,0.),vec3(2.30,.89,1.08));
    body=max(body,thLobe(p,vec3(-1.75,-.63,.24),vec3(1.55,.53,.84)));
    body=max(body,thLobe(p,vec3(1.65,-.57,.34),vec3(1.58,.47,.79)));
    body=max(body,thLobe(p,vec3(-.78,.33,.05),vec3(.91,1.05,.79)));
    body=max(body,thLobe(p,vec3(.10,.67,.13),vec3(.85,1.14,.78)));
    body=max(body,thLobe(p,vec3(.89,.15,-.03),vec3(.95,.82,.86)));
    body=max(body,thLobe(p,vec3(1.18,.94,.28),vec3(1.04,.38,.72)));
    return body;
}
// Coarse optical-depth probe: no tertiary noise at shadow taps.
float thCoarse(vec3 p){
    float body=thBody(p);if(body<-.32)return 0.;
    vec3 w=p+vec3(uTime*.045,0.,uTime*.015);
    float n=.72*noise3(w*2.8+vec3(2.,5.,1.));
    return 5.8*smoothstep(-.03,.34,body+(n-.46)*.95);
}
float density(vec3 p){
    float body=thBody(p);if(body<-.36)return 0.;
    vec3 w=p+vec3(uTime*.045,0.,uTime*.015);
    float n=fb3(w*2.8+vec3(2.,5.,1.));
    float fine=noise3(w*13.);
    float edge=body+(n-.46)*.95+(fine-.5)*.13;
    return 5.8*smoothstep(-.03,.34,edge);
}
float thFlash(){
    float phase=mod(uTime+.75,8.6);
    float a=(phase-2.7)/.16;float first=exp(-a*a);
    float b=(phase-3.03)/.24;float echo=.36*exp(-b*b);
    return min(1.,first+echo);
}
vec3 emission(vec3 p,float d){
    vec3 l=normalize(vec3(-.65,.78,-.42));
    float optical=thCoarse(p+l*.50)*.83+d*.16;
    float sun=exp(-optical);
    float fill=exp(-d*.36);
    float pulse=thFlash()*exp(-dot(p-vec3(.25,.0,-.18),p-vec3(.25,.0,-.18))*3.2);
    return vec3(.009,.015,.035)+vec3(.045,.085,.16)*fill+vec3(.48,.61,.88)*sun*mix(.37,1.,smoothstep(-.85,.9,p.y))+vec3(.55,.78,1.55)*pulse;
}
vec3 thIntegrate(vec3 ro,vec3 rd,vec3 bg){
    // All nonzero density is within this depth slab; forward camera only.
    float invZ=1./max(rd.z,.001);
    float a=max(0.,(-1.65-ro.z)*invZ),end=(1.85-ro.z)*invZ;
    if(end<=a)return bg;
    int count=int(mix(28.,44.,clamp(uQuality,0.,1.)));float ds=(end-a)/float(count);
    vec3 c=vec3(0.);float trans=1.;
    for(int i=0;i<44;i++){if(i>=count||trans<.012)break;vec3 p=ro+rd*(a+(float(i)+.5)*ds);float d=density(p);if(d>.001){float opacity=1.-exp(-d*ds);c+=trans*opacity*emission(p,d);trans*=1.-opacity;}}
    return c+trans*bg;
}
void mainImage(out vec4 color,in vec2 px){
    vec2 q=uvp(px);float ar=uResolution.x/uResolution.y;q*=max(1.,.95/ar);
    vec3 ro=vec3(0.,.22,-5.1),rd=normalize(vec3(q,2.55));
    vec3 bg=mix(vec3(.002,.004,.014),vec3(.029,.045,.077),exp(-abs(rd.y+.19)*6.));
    float horizon=exp(-abs(rd.y+.22)*14.);
    float distant=fb(vec2(rd.x*5.,rd.y*10.)+vec2(uTime*.008,4.));
    bg*=1.-.66*horizon*smoothstep(.22,.64,distant);
    bg+=star(q*63.)*.032*smoothstep(.08,.30,rd.y);
    color=vec4(tone(thIntegrate(ro,rd,bg)),1.);
}
