// Porcelain Bloom — hand-painted cobalt underglaze and fired ivory porcelain.
float pbMask(float d,float aa){return 1.-smoothstep(-aa,aa,d);}
float pbCrackle(vec2 uv,float aa){
    vec2 st=vec2(uv.x*48.,uv.y*26.),id=floor(st),f=fract(st);
    float d1=10.,d2=10.;
    for(int y=-1;y<=1;y++)for(int x=-1;x<=1;x++){
        vec2 o=vec2(float(x),float(y)), k=id+o;k.x=mod(k.x,48.);
        vec2 seed=.22+.56*vec2(h2(k),h2(k+vec2(13.,7.)));
        vec2 r=o+seed-f;float d=dot(r,r);
        if(d<d1){d2=d1;d1=d;}else d2=min(d2,d);
    }
    float gap=sqrt(d2)-sqrt(d1);
    return 1.-smoothstep(.009,.023+aa,gap);
}
vec3 material(vec3 p,vec3 n,vec3 v){
    float lon=dot(p.xz,p.xz)<1e-10?0.:atan(p.z,p.x),lat=asin(clamp(p.y,-1.,1.));
    float aa=clamp(2.4/max(1.,min(uResolution.x,uResolution.y)),.002,.022);
    float row=floor((lat+1.5)/.8);
    float angle=lon+row*PI/6.;
    vec2 cell=vec2((fract(angle*3./PI+.5)-.5)*PI/3.,lat-(row*.8-1.1));
    cell.x*=max(.4,cos(lat));
    float r=length(cell),a=atan(cell.y,cell.x+.000001),petal=.178+.072*cos(5.*a+.2*sin(row*2.));
    float flower=pbMask(r-petal,aa),outline=pbMask(abs(r-petal+.012)-.009,aa);
    float center=pbMask(r-.038,aa),ring=pbMask(abs(r-.052)-.006,aa);
    float vein=pow(.5+.5*cos(5.*a),18.)*smoothstep(.04,.075,r)*(1.-smoothstep(.13,.19,r));
    float brush=mix(.48,.5+.5*sin(13.*a+r*39.+1.8*noise3(p*34.)),smoothstep(.05,.12,r));
    float wash=.82+.16*brush;
    float ink=flower*wash;ink=max(ink,outline*.995);ink=max(ink,vein*flower*.99);ink=max(ink,center*.995);ink=max(ink,ring*.97);
    float filaments=pbMask(abs(r-.087-.014*cos(10.*a))-.004,aa)*flower;
    ink=max(ink,filaments*.98);
    // A continuous scrolling vine between alternating bands of blossoms.
    float wave=sin(lon*6.+row*PI),vineY=.30+.045*wave;
    float stem=pbMask(abs(cell.y-vineY)-.008,aa);
    vec2 leaf=vec2(cell.x,cell.y-vineY);leaf=rot(.65*sign(cell.x))*vec2(abs(leaf.x)-.14,leaf.y-.036);
    float leafShape=pbMask(length(leaf/vec2(.094,.035))-1.,aa*16.);
    float twig=pbMask(seg(cell,vec2(0.,.18),vec2(.09,vineY))-.006,aa);
    ink=max(ink,.97*stem);ink=max(ink,leafShape*.91);ink=max(ink,twig*.96);
    float poles=smoothstep(.08,.28,cos(lat));ink*=poles;
    vec2 uv=vec2(lon/(2.*PI)+.5,lat/PI+.5);
    float crack=pbCrackle(uv,aa*2.)*poles;
    vec3 ivory=vec3(.94,.86,.72)*(1.+.032*(noise3(p*18.)-.5));
    vec3 cobalt=mix(vec3(.006,.018,.075),vec3(.018,.075,.31),sat(brush));
    vec3 base=mix(ivory,cobalt,sat(ink));base*=1.-.14*crack;
    float rough=.24+.075*crack+.025*ink;
    vec3 lit=studio(base,0.,rough,n,v);
    // Broad softbox reflection on the transparent dielectric glaze.
    vec3 refl=reflect(-v,n);
    vec3 key=normalize(vec3(-.55,.70,.85));
    float sx=dot(refl,normalize(vec3(.84,0.,.54)));
    float sy=dot(refl,normalize(cross(key,vec3(.84,0.,.54))));
    float box=exp(-18.*sx*sx-7.*sy*sy)*smoothstep(.15,.82,dot(refl,key));
    lit+=fresnel(sat(dot(n,v)),vec3(.04))*box*vec3(1.6,1.48,1.3);
    float rim=pow(1.-sat(dot(n,v)),3.);
    return lit+vec3(.15,.072,.025)*rim*(1.-.65*ink);
}
void mainImage(out vec4 color,in vec2 px){
    vec2 q=uvp(px);vec3 ro=vec3(0,0,3.5),rd=normalize(vec3(q,-2.6));
    float b=dot(ro,rd),disc=b*b-dot(ro,ro)+1.;
    float edge=max(.0001,fwidth(disc));
    vec3 c=vec3(.006,.010,.019)+vec3(.018,.028,.047)*exp(-dot(q,q)*1.7);
    if(disc>-edge){float t=-b-sqrt(max(0.,disc));vec3 p=normalize(ro+rd*t),n=p,obj=p;obj.xz=rot(uTime*.22)*obj.xz;c=mix(c,material(obj,n,-rd),smoothstep(-edge,edge,disc));}
    color=vec4(tone(c),1.);
}
