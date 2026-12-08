// Weathered Bronze — Super Shader: stratified patina, sculpted wear and studio reflections.
// Analytic derivatives of cubic value noise, returned with its scalar value.
vec4 bronzeNoise(vec3 p){
    vec3 i=floor(p),f=fract(p),u=f*f*(3.-2.*f),du=6.*f*(1.-f);
    float a=h3(i),b=h3(i+vec3(1,0,0)),c=h3(i+vec3(0,1,0)),d=h3(i+vec3(1,1,0));
    float e=h3(i+vec3(0,0,1)),g=h3(i+vec3(1,0,1)),h=h3(i+vec3(0,1,1)),j=h3(i+1.);
    float l=mix(mix(a,b,u.x),mix(c,d,u.x),u.y),r=mix(mix(e,g,u.x),mix(h,j,u.x),u.y);
    vec3 grad=vec3(mix(mix(b-a,d-c,u.y),mix(g-e,j-h,u.y),u.z)*du.x,
        mix(mix(c-a,d-b,u.x),mix(h-e,j-g,u.x),u.z)*du.y,(r-l)*du.z);
    return vec4(mix(l,r,u.z),grad);
}
// Analytic softbox reflections are deliberately described as a studio approximation.
vec3 bronzeLights(vec3 base,float metal,float rough,vec3 n,vec3 v){
    float drift=uTime*.055;
    vec3 key=normalize(vec3(-.65+.12*sin(drift),.68,1.));
    vec3 fill=normalize(vec3(.9,.12+.05*cos(drift*.73),.58));
    vec3 rim=normalize(vec3(.10,-.82,-.62));
    vec3 c=brdf(base,metal,rough,n,v,key,vec3(3.65,3.0,2.2));
    c+=brdf(base,metal,rough,n,v,fill,vec3(.88,1.28,1.72));
    c+=brdf(base,metal,rough,n,v,rim,vec3(2.25,1.18,.67));
    vec3 r=reflect(-v,n);
    float blur=.045+rough*.27;
    float strip=(1.-smoothstep(.055,.055+blur,abs(dot(r,normalize(vec3(.86,0.,.51))))))*smoothstep(-.42,-.02,r.y)*smoothstep(-.18,.12,r.z);
    float dy=(r.y-(.51+.025*sin(drift)))/(.115+rough*.30);
    float top=exp(-dy*dy)*smoothstep(-.62,.16,r.z);
    float rimBand=pow(sat(dot(r,normalize(vec3(.72,.3,-.8)))),mix(22.,5.,rough));
    float sweep=exp(-pow((r.x-(.18+.22*sin(drift*.8)))/(.11+rough*.24),2.))*smoothstep(-.25,.20,r.y);
    vec3 env=vec3(.045,.052,.057)+strip*vec3(1.78,1.46,1.05)+top*vec3(.94,.98,1.06)+rimBand*vec3(.31,.40,.50)+sweep*vec3(.22,.13,.055);
    return c+fresnel(sat(dot(n,v)),mix(vec3(.04),base,metal))*env*(1.-rough*.48)+base*(1.-metal)*.09;
}
vec3 bronzeMaterial(vec3 p,vec3 n,vec3 v,float a){
    float rho2=dot(p.xz,p.xz),pole=smoothstep(.014,.145,rho2);
    float angle=rho2>1e-8?atan(p.z,p.x==0.?1e-8:p.x):0.;
    float phase=30.*angle+5.35*p.y+1.02*sin(3.*angle+2.1*p.y)+.46*sin(7.*angle-4.3*p.y);
    float ridge=.5+.5*cos(phase)*pole;
    float poleT=sat((rho2-.014)/.131);
    vec3 dpole=6.*poleT*(1.-poleT)/.131*vec3(2.*p.x,0.,2.*p.z);
    vec3 dr=-.5*sin(phase)*pole*vec3(-30.*p.z/max(.014,rho2),5.35,30.*p.x/max(.014,rho2))+.5*cos(phase)*dpole;

    // A low-frequency vector field bends the corrosion strata without moving the silhouette.
    vec4 W=bronzeNoise(p*2.8+vec3(2.7,5.1,1.3));
    vec3 warped=p+.052*W.yzw;
    vec4 A=bronzeNoise(warped*4.8+vec3(1.2,4.7,2.1));
    vec4 B=bronzeNoise(warped*13.5+vec3(7.,13.,3.));
    vec4 C=bronzeNoise(warped*39.+vec3(9.,2.,11.));
    float detailQuality=clamp(uQuality,0.,1.);
    vec4 D=vec4(.5,0.,0.,0.),S=vec4(.5,0.,0.,0.);
    if(detailQuality>.12) D=bronzeNoise(warped*104.+vec3(4.,17.,6.));
    if(detailQuality>.42) S=bronzeNoise(warped*vec3(148.,28.,148.)+vec3(3.,9.,5.));

    float pixel=2./max(1.,min(uResolution.x,uResolution.y));
    float footprint=pixel/max(.18,dot(n,v));
    float fine=(1.-smoothstep(.17,.66,104.*footprint))*mix(.55,1.,detailQuality);
    float scratchFine=(1.-smoothstep(.14,.54,148.*footprint))*smoothstep(.25,.8,detailQuality);
    float crevice=1.-smoothstep(.30,.86,ridge);
    float corrosion=.52*A.x+.28*B.x+.13*mix(.5,C.x,fine)+.07*mix(.5,D.x,fine)+.11*crevice;
    float oxide=smoothstep(.425,.625,corrosion+.035*crevice);
    float patina=smoothstep(.635,.795,corrosion+.12*crevice);
    float patinaEdge=smoothstep(.455,.525,corrosion)*(1.-smoothstep(.615,.695,corrosion));
    float wear=smoothstep(.54,.87,ridge+.17*(1.-A.x))*(1.-patina*.68);
    float grain=mix(.5,D.x,fine);
    float pits=smoothstep(.79,.94,C.x)*fine*(.60+.40*crevice);
    float scratches=smoothstep(.75,.91,S.x)*scratchFine*(1.-smoothstep(.12,.72,abs(ridge-.5)));

    vec3 copper=mix(vec3(.265,.078,.024),vec3(.94,.55,.245),wear)*mix(.84,1.12,grain);
    vec3 darkOxide=vec3(.075,.033,.018);
    vec3 verdigris=mix(vec3(.012,.052,.041),vec3(.072,.225,.156),sat(.68*B.x+.32*grain));
    vec3 base=mix(mix(copper,darkOxide,oxide*.55),verdigris,patina*.76);
    base=mix(base,darkOxide,patinaEdge*.20);
    // A restrained circumferential casting join breaks the perfect natural repetition.
    float join=exp(-pow((p.y-.028)/.012,2.));
    float joinLip=exp(-pow((abs(p.y-.028)-.022)/.008,2.));
    base=mix(base,darkOxide,join*.34);
    base=mix(base,vec3(.68,.34,.135),joinLip*.18*(1.-patina));
    base=mix(base,vec3(.045,.027,.017),pits*.38);
    base=mix(base,mix(vec3(.075,.038,.021),vec3(.90,.45,.17),wear),scratches*.22);
    float crest=pow(sat(ridge),8.)*(1.-patina);
    base=mix(base,vec3(.88,.47,.19),crest*.075);
    float mineralFleck=smoothstep(.84,.96,D.x)*fine;
    base=mix(base,vec3(.095,.265,.185),mineralFleck*.075);

    float metal=mix(.975,.105,patina);
    float rough=mix(mix(.32,.175,wear),.80,patina)+.055*oxide+.085*pits+.045*scratches+.075*join;
    vec3 gradient=.0072*dr+.0029*4.8*A.yzw+.0021*13.5*B.yzw+.00125*39.*C.yzw*fine+.00062*104.*D.yzw*fine;
    gradient+=.00018*S.yzw*vec3(148.,28.,148.)*scratchFine;
    gradient-=p*dot(gradient,p);
    gradient.xz=rot(-a)*gradient.xz;
    n=normalize(n-gradient);
    return bronzeLights(base,metal,clamp(rough,.17,.84),n,v);
}
void mainImage(out vec4 color,in vec2 px){
    vec2 q=uvp(px);
    vec3 center=vec3(0.,.065,0.);
    vec3 ro=vec3(0.,0.,3.5)-center,rd=normalize(vec3(q,-2.6));
    float radius=.95;
    float b=dot(ro,rd),disc=b*b-dot(ro,ro)+radius*radius;
    float edge=max(.0001,.5*fwidth(disc)),coverage=smoothstep(-edge,edge,disc);
    float radial=length(q-vec2(0.,.065));
    float halo=exp(-pow((radial-1.00)/.34,2.));
    float haloRing=exp(-pow((radial-1.045)/.055,2.));
    float vignette=1.-.42*smoothstep(.54,1.78,length(q));
    vec3 c=vec3(.0012,.0019,.0028)
        +vec3(.006,.009,.012)*exp(-dot(q-vec2(0.,.06),q-vec2(0.,.06))*.72)
        +vec3(.006,.0038,.0022)*halo
        +vec3(.003,.0045,.007)*exp(-dot(q-vec2(-.55,.20),q-vec2(-.55,.20))*1.4)
        +vec3(.0065,.008,.009)*haloRing;
    // A low, soft contact shadow anchors the specimen without introducing new geometry.
    vec2 shadowUv=vec2(q.x/.70,(q.y+.955)/.050);
    float shadow=exp(-dot(shadowUv,shadowUv)*1.60);
    float floorGlow=exp(-pow((q.y+.94)/.13,2.))*exp(-q.x*q.x*1.6);
    c=mix(c,vec3(.0007,.001,.0014),shadow*.72);
    c+=vec3(.006,.0035,.0018)*floorGlow*.22;
    if(coverage>0.){
        float t=-b-sqrt(max(0.,disc));
        vec3 p=ro+rd*t,n=normalize(p),obj=n;
        float a=mod(uTime*.22,2.*PI);
        obj.xz=rot(a)*obj.xz;
        c=mix(c,bronzeMaterial(obj,n,-rd,a),coverage);
    }
    c*=vignette;
    color=vec4(tone(c),1.);
}
