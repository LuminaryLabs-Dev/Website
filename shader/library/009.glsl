// Weathered Bronze — fluted cast bronze with stratified oxide, worn ridges and studio reflections.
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
// Broad rectangular reflection lobes approximate studio softboxes, not a sampled HDR environment.
vec3 bronzeLights(vec3 base,float metal,float rough,vec3 n,vec3 v){
    vec3 key=normalize(vec3(-.65,.65,1.)),fill=normalize(vec3(.9,.12,.6));
    vec3 c=brdf(base,metal,rough,n,v,key,vec3(3.5,2.9,2.15));
    c+=brdf(base,metal,rough,n,v,fill,vec3(.85,1.25,1.65));
    c+=brdf(base,metal,rough,n,v,normalize(vec3(.1,-.8,-.65)),vec3(2.2,1.15,.65));
    vec3 r=reflect(-v,n);float blur=.055+rough*.24;
    float strip=(1.-smoothstep(.08,.08+blur,abs(dot(r,normalize(vec3(.86,0.,.51))))))*smoothstep(-.4,.0,r.y)*smoothstep(-.15,.1,r.z);
    float dy=(r.y-.53)/(.12+rough*.28);
    float top=exp(-dy*dy)*smoothstep(-.6,.2,r.z);
    float rim=pow(sat(dot(r,normalize(vec3(.72,.3,-.8)))),5.);
    vec3 env=vec3(.085,.086,.09)+strip*vec3(1.65,1.37,1.0)+top*vec3(.88,.92,1.02)+rim*vec3(.25,.33,.43);
    return c+fresnel(sat(dot(n,v)),mix(vec3(.04),base,metal))*env*(1.-rough*.45)+base*(1.-metal)*.10;
}
vec3 bronzeMaterial(vec3 p,vec3 n,vec3 v,float a){
    float rho2=dot(p.xz,p.xz), pole=smoothstep(.015,.15,rho2);
    float angle=rho2>1e-8?atan(p.z,p.x==0.?1e-8:p.x):0.;
    float phase=30.*angle+6.*p.y;
    float ridge=.5+.5*cos(phase)*pole;
    float poleT=sat((rho2-.015)/.135);
    vec3 dpole=6.*poleT*(1.-poleT)/.135*vec3(2.*p.x,0.,2.*p.z);
    vec3 dr=-.5*sin(phase)*pole*vec3(-30.*p.z/max(.015,rho2),6.,30.*p.x/max(.015,rho2))+.5*cos(phase)*dpole;
    vec4 A=bronzeNoise(p*5.2),B=bronzeNoise(p*15.+vec3(7.,13.,3.)),C=bronzeNoise(p*48.+vec3(9.,2.,11.));
    // Suppress undersampled fine relief at grazing angles and on small viewports.
    float pixel=2./max(1.,min(uResolution.x,uResolution.y));
    float footprint=pixel/max(.18,dot(n,v));
    float fine=1.-smoothstep(.19,.72,48.*footprint);
    float corrosion=.61*A.x+.27*B.x+.12*mix(.5,C.x,fine)+.19*(1.-ridge);
    float patina=smoothstep(.55,.69,corrosion),oxide=smoothstep(.43,.57,corrosion);
    float worn=smoothstep(.66,.95,ridge)*(1.-patina);
    float grain=mix(.5,C.x,fine);
    vec3 copper=mix(vec3(.39,.16,.052),vec3(.88,.49,.205),worn)*mix(.83,1.08,grain);
    vec3 darkOxide=vec3(.16,.075,.034),verdigris=mix(vec3(.022,.085,.058),vec3(.10,.32,.22),sat(.64*B.x+.36*grain));
    vec3 base=mix(mix(copper,darkOxide,oxide*.64),verdigris,patina);
    float metal=mix(.97,.08,patina),rough=mix(mix(.35,.20,worn),.76,patina)+.055*oxide;
    vec3 gradient=.0065*dr+.0025*5.2*A.yzw+.0022*15.*B.yzw+.0014*48.*C.yzw*fine;
    gradient-=p*dot(gradient,p);gradient.xz=rot(-a)*gradient.xz;
    n=normalize(n-gradient);
    return bronzeLights(base,metal,clamp(rough,.17,.82),n,v);
}
void mainImage(out vec4 color,in vec2 px){
    vec2 q=uvp(px);vec3 ro=vec3(0,0,3.5),rd=normalize(vec3(q,-2.6));
    float b=dot(ro,rd),disc=b*b-dot(ro,ro)+1.;
    float edge=max(.0001,.5*fwidth(disc)),coverage=smoothstep(-edge,edge,disc);
    vec3 c=vec3(.009,.014,.018)+vec3(.035,.045,.052)*exp(-dot(q,q)*2.2);
    if(coverage>0.){float t=-b-sqrt(max(0.,disc));vec3 p=ro+rd*t,n=normalize(p),obj=n;
        float a=mod(uTime*.22,2.*PI);obj.xz=rot(a)*obj.xz;
        c=mix(c,bronzeMaterial(obj,n,-rd,a),coverage);
    }
    color=vec4(tone(c),1.);
}
