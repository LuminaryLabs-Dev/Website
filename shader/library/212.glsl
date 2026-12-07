vec4 corkCell(vec2 p){
    vec2 g=floor(p),f=fract(p),siteA=vec2(0.),siteB=vec2(0.);
    float dA=1e5,dB=1e5,identity=0.;
    for(int y=-1;y<=1;y++)for(int x=-1;x<=1;x++){
        vec2 k=vec2(x,y);
        vec2 jitter=(vec2(h2(g+k+vec2(1.7,9.2)),h2(g+k+vec2(5.1,2.8)))-.5)*vec2(.96,.84);
        vec2 site=k+.5+jitter,r=f-site;
        float d=dot(r,r);
        if(d<dA){dB=dA;siteB=siteA;dA=d;siteA=site;identity=h2(g+k+19.);}
        else if(d<dB){dB=d;siteB=site;}
    }
    float edge=(dB-dA)/(2.*max(length(siteB-siteA),.001));
    return vec4(edge,identity,f-siteA);
}
void mainImage(out vec4 color,in vec2 pixel){
    vec2 uv=uvp(pixel);
    float t=uTime;
    vec2 base=uv*vec2(8.45,6.55);
    vec2 warpA=vec2(noise2(base*.17+vec2(t*.007,2.1)),noise2(base*.17+vec2(7.3,t*.006)))-.5;
    vec2 warpB=vec2(noise2(base*.68+vec2(2.4,t*.016)),noise2(base*.68+vec2(t*.013,6.8)))-.5;
    float swell=1.+.085*(warpA.x-.5);
    vec2 p=rot(.052*sin(t*.061))*(base+vec2(.028*t,.011*sin(t*.14))+warpA*.36+warpB*.065)*swell;
    vec4 cell=corkCell(p);
    float edge=max(cell.x,0.),id=cell.y;
    vec2 local=cell.zw;
    float aa=max(fwidth(edge),.0012);
    float wallWidth=mix(.012,.026,h2(vec2(id,21.)));
    float wallCore=1.-smoothstep(wallWidth-aa,wallWidth+aa,edge);
    float wallBevel=exp(-abs(edge-wallWidth*1.55)*42.)*(1.-wallCore*.72);
    float wallHighlight=exp(-abs(edge-wallWidth*2.8)*54.);
    float poreSeed=h2(vec2(id*17.3,4.9));
    float porePresence=smoothstep(.48,.83,poreSeed);
    float poreAngle=(h2(vec2(id,7.2))-.5)*1.25;
    vec2 poreP=rot(poreAngle)*(local-(vec2(h2(vec2(id,3.4)),h2(vec2(id,11.8)))-.5)*.19);
    float poreRadius=mix(.055,.175,h2(vec2(id,13.1)));
    float poreAspect=mix(1.15,2.45,h2(vec2(id,15.7)));
    float poreDist=length(poreP*vec2(1.0,poreAspect));
    float poreWarp=(noise2(poreP*vec2(18.,25.)+id*8.)-.5)*.024;
    float pore=1.-smoothstep(poreRadius+poreWarp-aa,poreRadius+poreWarp+aa,poreDist);
    pore*=porePresence;
    float poreRim=exp(-abs(poreDist-poreRadius-poreWarp)*29.)*porePresence;
    vec2 lenticelGrid=floor(p*vec2(.34,.82));
    vec2 lenticelLocal=fract(p*vec2(.34,.82))-.5;
    float lenticelSeed=h2(lenticelGrid+97.);
    float lenticelBend=lenticelLocal.x-.065*sin(lenticelLocal.y*7.+lenticelSeed*6.28318);
    float lenticel=1.-smoothstep(.014,.052,abs(lenticelBend));
    lenticel*=smoothstep(.958,.995,lenticelSeed)*(1.-smoothstep(.18,.37,abs(lenticelLocal.y)));
    float grainA=noise2(p*vec2(1.85,19.)+vec2(0.,t*.012));
    float fiber=noise2(p*vec2(2.4,52.)+vec2(0.,t*.020));
    float fiberFine=noise2(p*vec2(4.8,94.)+vec2(0.,t*.031));
    float grain=mix(grainA,fiber,.32);
    float cellMottle=.66*noise2(p*vec2(1.12,3.4)+vec2(id*4.1,id*7.3))+.34*noise2(p*vec2(2.05,6.7)+vec2(id*7.3,id*2.4));
    float pits=smoothstep(.81,.96,fiberFine)*smoothstep(.09,.22,edge);
    float striation=smoothstep(.56,.83,fiberFine)*smoothstep(.10,.28,edge);
    float grainRidge=1.-smoothstep(.02,.16,abs(fiber-.5));
    vec3 baseColor=mix(vec3(.30,.132,.050),vec3(.82,.54,.275),clamp(.17+.56*cellMottle+.27*(id-.5),0.,1.));
    baseColor=mix(baseColor,vec3(.98,.75,.45),.16*grain+.07*striation);
    baseColor*=.99+.19*grain+.075*fiber;
    vec3 c=baseColor;
    c=mix(c,vec3(.145,.056,.021),wallCore*.74);
    c+=vec3(.25,.142,.060)*wallBevel*.20;
    c+=vec3(.31,.19,.085)*wallHighlight*.075;
    c=mix(c,vec3(.055,.024,.010),pore*.82);
    c+=vec3(.23,.125,.052)*poreRim*.22;
    c=mix(c,vec3(.12,.050,.019),lenticel*.54);
    c+=vec3(.14,.072,.030)*lenticel*wallBevel*.16;
    c*=1.-pits*(.20+.08*uQuality);
    c*=1.-striation*.045;
    c+=vec3(.12,.060,.024)*grainRidge*.018;
    float height=wallBevel*.066-wallCore*.014-pore*.135-lenticel*.038-pits*.030+(grain-.5)*.022+(fiber-.5)*.012+grainRidge*.006;
    vec3 n=normalize(vec3(-dFdx(height)*25.,-dFdy(height)*25.,1.));
    vec3 l=normalize(vec3(-.48,.64,.60));
    vec3 fill=normalize(vec3(.72,.12,.68));
    float diffuse=.69+.34*max(dot(n,l),0.)+.10*max(dot(n,fill),0.);
    float specular=pow(max(dot(reflect(-l,n),vec3(0.,0.,1.)),0.),42.)*.095;
    c*=diffuse;
    c+=vec3(1.,.81,.57)*specular;
    c*=1.-.095*wallCore-.13*pore-.075*lenticel;
    float vignette=1.-.065*smoothstep(.58,1.58,length(uv)*.68);
    c*=vignette*(.985+.035*uv.y);
    c=pow(max(c,0.),vec3(.93));
    color=vec4(c,1.);
}
