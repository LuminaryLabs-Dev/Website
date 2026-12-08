// Cellular Monolith — an ancient basalt relic with softly joined cellular voids.
float shell(vec3 p){return sdBox(p,vec3(1.02))-.045;}
float smoothMax(float a,float b,float k){float h=max(k-abs(a-b),0.)/k;return max(a,b)+h*h*k*.25;}
float cellular(vec3 p){
    vec3 q=p*2.8, id=floor(q), f=fract(q)-.5;
    vec3 side=step(vec3(0.),f)*2.-1.;
    float field=-.20;
    for(int z=0;z<2;z++)for(int y=0;y<2;y++)for(int x=0;x<2;x++){
        vec3 j=vec3(float(x),float(y),float(z))*side, c=id+j;
        vec3 seed=vec3(h3(c),h3(c+31.),h3(c+71.));
        vec3 offset=seed*.34-.17;
        vec3 local=f-j-offset;
        vec3 shape=vec3(.90+.20*seed.x,.90+.20*seed.y,.90+.20*seed.z);
        float r=.43+.16*fract(seed.y*1.73);
        field=max(field,r-length(local/shape));
    }
    return field/2.8;
}
float scene(vec3 p){
    float b=shell(p);
    if(b>.045)return b;
    return smoothMax(cellular(p),b,.026);
}
vec3 specimenNormal(vec3 p){
    const float e=.0018;
    vec3 k0=vec3(1.,-1.,-1.),k1=vec3(-1.,-1.,1.),k2=vec3(-1.,1.,-1.),k3=vec3(1.,1.,1.);
    return normalize(k0*scene(p+k0*e)+k1*scene(p+k1*e)+k2*scene(p+k2*e)+k3*scene(p+k3*e));
}
vec3 surfaceColor(vec3 p,vec3 n,vec3 v){
    float depth=max(0.,-shell(p));
    float cavity=smoothstep(.004,.090,depth);
    float macro=fb3(p*3.15),grain=noise3(p*32.);
    float warp=noise3(p*4.6+vec3(0.,uTime*.004,0.));
    float flow=p.y*25.+p.x*2.1+p.z*1.1+warp*4.5+1.15*sin(p.x*2.7+p.z*2.0+macro*2.);
    float strata=.5+.5*sin(flow);
    float layer=smoothstep(.86,.985,strata);
    float vein=pow(1.-abs(sin(p.y*34.+p.x*2.3+macro*6.8+warp*2.2)),20.)*smoothstep(.42,.82,macro);
    vec3 stone=mix(vec3(.014,.019,.022),vec3(.145,.068,.035),smoothstep(.14,.82,macro));
    stone=mix(stone,vec3(.29,.13,.055),layer*.23);
    stone=mix(stone,vec3(.60,.31,.135),vein*.16);
    float oxide=smoothstep(.70,.92,grain)*smoothstep(.18,.80,macro);
    stone=mix(stone,vec3(.026,.078,.071),oxide*.13*(1.-cavity));
    stone*=.81+.34*grain;
    stone*=1.-smoothstep(.76,.95,grain)*.10*(1.-cavity);
    float cell=cellular(p);
    float rim=exp(-abs(cell)*76.)*(1.-cavity);
    stone=mix(stone,vec3(.66,.32,.13),rim*.40);
    vec3 inner=mix(vec3(.006,.008,.010),vec3(.042,.020,.012),grain);
    stone=mix(stone,inner,cavity*.94);
    float metal=mix(.34,.025,cavity);
    float rough=mix(.33,.82,cavity);
    vec3 lit=studio(stone,metal,rough,n,v);
    float grazing=pow(1.-sat(dot(n,v)),4.);
    lit+=vec3(.080,.031,.010)*grazing*(1.-cavity);
    float warmEdge=pow(sat(dot(n,normalize(vec3(-.45,.58,-.68)))),5.);
    lit+=vec3(.030,.010,.003)*warmEdge*(1.-cavity);
    return lit*mix(1.,.27,cavity);
}
vec3 specimenTrace(vec3 ro,vec3 rd,vec3 bg,mat2 turn,mat2 inverseTurn){
    ro.xz=turn*ro.xz;
    rd.xz=turn*rd.xz;
    float b=dot(ro,rd), c=dot(ro,ro)-3.66, h=b*b-c;
    if(h<0.)return bg;
    float s=sqrt(max(h,0.)), t=max(0.,-b-s), farT=-b+s;
    for(int i=0;i<72;i++){
        if(i>=int(mix(48.,72.,sat(uQuality)))||t>farT)break;
        vec3 p=ro+rd*t;float d=scene(p);
        if(d<.00135*(1.+.07*t)){
            vec3 n=specimenNormal(p),v=-rd;
            n.xz=inverseTurn*n.xz;
            v.xz=inverseTurn*v.xz;
            return mix(surfaceColor(p,n,v),bg,1.-exp(-t*.020));
        }
        t+=max(.0012,d*.84);
    }
    return bg;
}
void mainImage(out vec4 color,in vec2 px){
    vec2 uv=uvp(px);
    vec3 ro=vec3(2.62,1.82,3.78+.025*sin(uTime*.12));
    vec3 rd=camera(ro,vec3(0),uv,2.43);
    mat2 turn=rot(uTime*.072),inverseTurn=rot(-uTime*.072);
    vec2 back=uv*vec2(.82,1.08);
    float halo=exp(-dot(back,back)*.62);
    float shaft=exp(-pow(uv.x+.12,2.)*7.)*exp(-pow(uv.y-.22,2.)*1.8);
    vec3 bg=mix(vec3(.003,.006,.010),vec3(.019,.039,.047),halo);
    bg+=vec3(.011,.021,.023)*shaft;
    bg*=1.-.32*smoothstep(.45,1.65,length(uv));
    color=vec4(tone(specimenTrace(ro,rd,bg,turn,inverseTurn)),1.);
}
