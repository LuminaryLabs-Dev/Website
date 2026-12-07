float crystalHex(vec2 p){
    return max(abs(p.x*.8660254+p.y*.5),max(abs(p.x*.8660254-p.y*.5),abs(p.y)));
}
void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=uvp(pixel);
    float t=uTime;
    vec2 q=rot(.048*t+.13)*p;
    float edge=crystalHex(q);
    float aa=max(fwidth(edge),.0008);
    float plate=1.-smoothstep(.82-aa,.82+aa,edge);
    float r=length(q);
    float angle=atan(q.y,q.x+.00001);
    float sector=floor((angle+PI)*3./PI);
    float local=mod(angle+PI/6.,PI/3.)-PI/6.;

    float opticAxis=.26*sin(6.*angle+.68*r-.13*t)+.10*cos(3.*angle+.19*t)+.06*sin(2.*r*PI+t*.11);
    float thickness=.19+1.26*r+.17*sin(6.*angle-.20*t)+.065*cos(12.*angle+.15*t);
    float inputAngle=.22;
    float analyzerAngle=inputAngle+.91+.06*sin(t*.14);
    vec3 phase=6.2831853*thickness*vec3(.72/.650+.035/pow(.650,3.),.72/.530+.035/pow(.530,3.),.72/.460+.035/pow(.460,3.));
    vec3 cosPhase=cos(phase);
    float a=cos(analyzerAngle-opticAxis)*cos(inputAngle-opticAxis);
    float b=sin(analyzerAngle-opticAxis)*sin(inputAngle-opticAxis);
    vec3 transmission=clamp(vec3(a*a+b*b)+2.*a*b*cosPhase,0.,1.);
    vec3 retardanceBands=.5+.5*cos(phase+vec3(.25,2.05,4.15));
    vec3 optical=mix(vec3(.30),transmission,.58)*.54+retardanceBands*.46;
    vec3 spectrum=optical.r*vec3(1.00,.23,.15)+optical.g*vec3(.10,.90,.82)+optical.b*vec3(.42,.30,1.00);

    float facetTone=.90+.10*cos(sector*1.0472+.22*sin(r*6.));
    float facetFacing=.28+.72*abs(cos(local));
    float f=1.-facetFacing;float f2=f*f;float fresnel=.035+.965*f2*f2*f;
    float edgeRim=exp(-abs(edge-.798)*88.);
    float bevel=exp(-abs(edge-.772)*39.);
    float seam=exp(-abs(sin(3.*angle+.10*sin(5.*r)))*r*260.);
    float subFacet=exp(-abs(sin(6.*angle+.24*sin(4.*r-t*.1)))*r*118.);
    float innerHex=exp(-abs(crystalHex(q*1.32)-.785)*88.);
    float ring=exp(-abs(r-(.31+.018*sin(6.*angle-t*.12)))*82.);
    float lightAngle=-.88+.12*sin(t*.10);
    float spec=pow(max(0.,cos(angle-lightAngle)),22.)*smoothstep(.22,.72,r);
    float vertexGlint=pow(max(0.,cos(6.*angle+.18*t)),38.)*smoothstep(.66,.80,r);
    float centerGlow=exp(-r*r*8.);
    float caustic=pow(max(0.,cos(6.*angle+2.4*r-.16*t)),18.)*exp(-abs(r-.55)*7.);

    vec3 body=vec3(.014,.027,.052)+spectrum*vec3(.86,.91,1.06)*(.48+.62*(1.-fresnel))*facetTone;
    body+=vec3(.10,.22,.34)*ring*.24;
    body+=vec3(.13,.30,.42)*subFacet*.17;
    body+=vec3(.12,.27,.40)*seam*.32;
    body+=vec3(.28,.48,.66)*innerHex*.18;
    body+=vec3(.46,.67,.86)*spec*.32;
    body+=vec3(.82,.94,1.)*vertexGlint*.30;
    body+=vec3(.25,.43,.60)*centerGlow*.20;
    body+=vec3(.24,.52,.72)*caustic*.16;
    body+=vec3(.40,.67,.88)*bevel*.38;
    body+=vec3(.56,.82,1.)*edgeRim*.54;
    body*=plate;

    float orbit=exp(-abs(r-1.055)*100.)*.060;
    vec3 bg=vec3(.004,.010,.024)+vec3(.018,.040,.070)*exp(-r*r*2.0);
    bg+=vec3(.025,.070,.12)*orbit;
    color=vec4(clamp(mix(bg,body,plate),0.,1.),1.);
}
