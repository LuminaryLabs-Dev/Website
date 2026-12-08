// Gravity Lens 032 — Pass 3: balanced turbulent flow and a refined photon ring.
float glSq(float v){return v*v;}
vec3 glStars(vec2 p){
    vec2 cell=floor(p),f=fract(p)-.5;
    float k=h2(cell),j=h2(cell+19.);
    f-=.58*(vec2(j,h2(cell+57.))-.5);
    float width=.025+.065*j;
    float aa=max(length(fwidth(p))*.42,.008);
    float v=exp(-dot(f,f)/max(width*width+aa*aa,1e-5))*width*width/(width*width+aa*aa);
    return step(.975,k)*v*mix(vec3(.48,.69,1.),vec3(1.,.73,.42),j)*(.6+1.8*j*j);
}
void mainImage(out vec4 color,in vec2 px){
    float t=uTime;
    float aspect=uResolution.x/max(1.,uResolution.y);
    float framing=mix(1.17,1.,smoothstep(.85,1.5,aspect));
    vec2 p=rot(.15+.026*sin(t*.10))*uvp(px)*framing;
    float r=length(p),r2=max(dot(p,p),.075);
    float aa=2.*framing/max(1.,min(uResolution.x,uResolution.y));
    float shadow=.312;

    // Point-mass lens mapping with a weak-field post-Newtonian correction.
    // The transverse term approximates frame dragging without a singular core.
    float invR2=1./r2;
    float bend=.145*invR2+.00072*invR2*sqrt(invR2);
    vec2 q=p*(1.-bend)+.006*vec2(-p.y,p.x)*invR2;
    q=rot(.018*t)*q;
    q=clamp(q,vec2(-32.),vec2(32.));
    vec3 c=glStars(q*35.)+glStars(q*68.+17.)*.48;
    float nebula=noise2(q*3.1+vec2(t*.005,-t*.002));
    c+=vec3(.0013,.0021,.006)*(1.+1.35*nebula);
    float mask=smoothstep(shadow-aa,shadow+aa,r);
    c*=mask;

    // Thin accretion disk: differential Keplerian flow, warped turbulence,
    // radial emissivity and bounded relativistic beaming/redshift weighting.
    float inclination=.22+.006*sin(t*.11);
    vec2 plane=vec2(p.x,p.y/inclination);
    float dr=length(plane),a=atan(plane.y,plane.x+1e-6);
    float inner=.36,outer=1.12;
    float ann=smoothstep(inner,inner+.06,dr)*(1.-smoothstep(.92,outer,dr));
    float orbit=t*.39/pow(max(dr,inner),1.5);
    float phase=a-orbit;
    vec2 flow=vec2(cos(phase),sin(phase));
    float logR=log(max(dr,inner)/inner);
    vec2 diskUV=vec2(a*2.1-orbit*.12,logR*5.0+orbit*.03);
    vec2 warp=vec2(
        noise2(diskUV*1.7+vec2(t*.022,-t*.011)),
        noise2(diskUV*2.1+vec2(-t*.015,t*.018))
    )-.5;
    float field=noise2(diskUV*3.3+warp*2.2+vec2(t*.035,-t*.022));
    float eddies=noise2(flow*3.5+vec2(dr*8.,t*.03));
    if(uQuality>.5)field=.72*field+.28*noise2(diskUV*7.1+warp*3.1+vec2(t*.06,-t*.035));
    float filamentPhase=78.*dr+5.2*field+2.2*sin(phase+warp.x*1.8);
    float filaments=.5+.5*sin(filamentPhase);
    float spiral=.5+.5*sin(13.*logR-2.05*a+4.2*field+2.0*warp.y);
    float tex=.18+.38*field+.20*filaments+.16*spiral+.12*eddies;

    float edgeTerm=1.-sqrt(inner/max(dr,inner));
    float radialHeat=exp(-2.1*max(0.,dr-.38));
    float emissivity=.68+.26*edgeTerm+.34*pow(inner/max(dr,inner),1.2);
    float beta=min(.47,.38*sqrt(.42/max(dr,.36)));
    float gamma=inversesqrt(max(.12,1.-beta*beta));
    float vlos=sin(a)*sqrt(max(.5,1.-inclination*inclination));
    float doppler=1./max(.28,gamma*(1.-beta*vlos));
    float redshift=sqrt(max(.20,1.-.27/max(dr,inner)));
    float boost=clamp(pow(doppler*redshift,3.),.25,3.5);
    float hot=exp(-2.2*max(0.,dr-.38));
    vec3 thermal=mix(vec3(2.0,.20,.014),vec3(4.45,2.35,.98),smoothstep(.16,.92,hot));
    vec3 disk=ann*radialHeat*emissivity*tex*boost*thermal*(.72+.28*filaments);
    float innerRim=exp(-glSq((dr-.414)/.055));
    disk+=ann*innerRim*vec3(1.40,.58,.18)*(.54+.46*field);
    float knots=smoothstep(.68,.94,eddies+.22*field);
    disk+=ann*knots*vec3(.62,.13,.012);
    float dustLane=exp(-glSq((dr-.80)/.13))*(.28+.72*eddies);
    disk+=ann*dustLane*vec3(.22,.034,.007);
    disk*=1.10;

    float nearSide=1.-smoothstep(-aa,aa,p.y);
    c+=disk*mix(mask,1.,nearSide);

    // The far-side disk is lifted into a textured upper arc by lensing.
    float theta=atan(p.y,p.x+1e-6);
    float arcR=.348+.102*max(0.,p.y/max(r,.001));
    float arc=exp(-glSq((r-arcR)/.027))*smoothstep(-.022,.105,p.y);
    float arcTexture=.60+.40*field;
    float arcBeaming=.62+.55*max(0.,p.x/max(r,.001));
    c+=arc*vec3(2.20,.64,.12)*arcTexture*arcBeaming;

    // Bright critical curve, compact photon ring and a restrained warm halo.
    float ringSide=.62+.38*smoothstep(-.9,.85,p.x/max(r,.001));
    float photon=exp(-glSq((r-.327)/max(.0048,aa*.82)));
    float photonCore=exp(-glSq((r-.334)/max(.0035,aa*.58)));
    float halo=exp(-glSq((r-.353)/max(.010,aa*2.5)));
    c+=photon*vec3(1.95,.72,.20)*ringSide*(1.-.97*nearSide*ann);
    c+=photonCore*vec3(1.18,.78,.42)*(.55+.45*ringSide);
    c+=halo*vec3(.46,.12,.018)*(.62+.38*arcTexture);
    c+=exp(-abs(r-.35)*21.)*mask*vec3(.026,.007,.0014);

    float vignette=1.-.16*smoothstep(.82,2.2,length(uvp(px)));
    c*=vignette;
    color=vec4(tone(c),1.);
}
