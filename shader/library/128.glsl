// Binary stellar images orbit through a square-aperture diffraction field.
// The Gaussian passband envelope approximates finite spectral bandwidth while
// the two incoherent stellar intensities remain additive.
// Stable normalized sinc: use its Taylor expansion near the origin.
vec3 sincStable3(vec3 x){
    vec3 x2=x*x;
    vec3 series=vec3(1.)-x2/6.+x2*x2/120.;
    vec3 direct=sin(x)/max(abs(x),vec3(.0001));
    return mix(direct,series,step(abs(x),vec3(.035)));
}
// Fraunhofer intensity for a square aperture: sinc^2(kx) * sinc^2(ky).
vec3 squareAperturePSF(vec2 p,vec3 wavelength){
    vec3 phaseX=PI*7.3*p.x/wavelength;
    vec3 phaseY=PI*7.3*p.y/wavelength;
    vec3 sx=sincStable3(phaseX),sy=sincStable3(phaseY);
    return sx*sx*sy*sy;
}
// High quality adds a low-cost Gaussian finite-bandwidth envelope.
vec3 spectralPSF(vec2 p,vec3 wavelength){
    vec3 response=squareAperturePSF(p,wavelength);
    if(uQuality<.5)return response;
    vec3 phaseX=PI*7.3*p.x/wavelength;
    vec3 phaseY=PI*7.3*p.y/wavelength;
    const float bandwidth=.014;
    vec3 passband=exp(-.5*bandwidth*bandwidth*(phaseX*phaseX+phaseY*phaseY));
    return response*passband;
}
// Solve Kepler's equation with four Newton iterations.
vec2 keplerOrbit(float t){
    const float eccentricity=.18;
    float meanAnomaly=mod(.145*t,6.28318530718);
    float eccentricAnomaly=meanAnomaly;
    for(int i=0;i<4;i++){
        float f=eccentricAnomaly-eccentricity*sin(eccentricAnomaly)-meanAnomaly;
        float fp=1.-eccentricity*cos(eccentricAnomaly);
        eccentricAnomaly-=f/fp;
    }
    return .32*vec2(cos(eccentricAnomaly)-eccentricity,
                    sqrt(1.-eccentricity*eccentricity)*sin(eccentricAnomaly));
}
float ringAA(float r,float radius,float width){
    float aa=max(fwidth(r),.0008);
    return 1.-smoothstep(width-aa,width+aa,abs(r-radius));
}
void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=uvp(pixel);
    float t=uTime;
    const float eccentricity=.18;
    const float orbitScale=.32;
    const float massRatio=.72;
    const float brightnessRatio=.62;
    float instrumentRoll=.28+.035*sin(t*.075);
    vec2 q=rot(instrumentRoll)*p;
    vec2 orbitFrame=keplerOrbit(t);
    // Mass-weighted offsets keep the pair's barycentre at the origin.
    vec2 brightStar=-orbitFrame*(massRatio/(1.+massRatio));
    vec2 dimStar= orbitFrame*(1./(1.+massRatio));
    vec3 wavelength=vec3(1.15,.98,.81);
    vec3 pair=spectralPSF(q-brightStar,wavelength)
             +brightnessRatio*spectralPSF(q-dimStar,wavelength);
    vec3 light=pow(vec3(1.)-exp(-pair*10.4),vec3(.74));

    float coreA=exp(-dot(q-brightStar,q-brightStar)*2100.);
    float coreB=exp(-dot(q-dimStar,q-dimStar)*2100.);
    vec3 cores=vec3(1.,.89,.72)*(coreA*.055+coreB*.038);
    vec2 ellipsePoint=q-vec2(-orbitScale*eccentricity,0.);
    float ellipseRadius=length(vec2(ellipsePoint.x/orbitScale,
                                    ellipsePoint.y/(orbitScale*sqrt(1.-eccentricity*eccentricity))));
    float ellipseAngle=atan(ellipsePoint.y/(orbitScale*sqrt(1.-eccentricity*eccentricity)),ellipsePoint.x/orbitScale);
    float orbitDash=step(.20,abs(sin(ellipseAngle*22.)));
    float orbitTrack=(1.-smoothstep(.012,.026,abs(ellipseRadius-1.)))*orbitDash;

    float r=length(p);
    float aa=max(fwidth(r),2./min(uResolution.x,uResolution.y));
    float aperture=1.-smoothstep(.925-aa,.925+aa,r);
    float outer=ringAA(r,.925,.0022);
    float inner=ringAA(r,.765,.0012);
    float fine=ringAA(r,.68,.00075);
    float guideA=ringAA(r,.48,.0007);
    float guideB=ringAA(r,.61,.00065);
    float angle=atan(p.y,p.x);
    float minorTicks=(1.-smoothstep(.06,.18,abs(sin(angle*48.))))
                    *(smoothstep(.855,.862,r)-smoothstep(.887,.894,r));
    float majorTicks=(1.-smoothstep(.035,.13,abs(sin(angle*12.))))
                    *(smoothstep(.842,.85,r)-smoothstep(.895,.903,r));
    float axisMarks=(1.-smoothstep(.015,.09,abs(sin(angle*4.))))
                  *(smoothstep(.82,.83,r)-smoothstep(.905,.915,r));
    float crossX=(1.-smoothstep(.0012,.0028,abs(q.y)))*(1.-smoothstep(.52,.58,abs(q.x)));
    float crossY=(1.-smoothstep(.0012,.0028,abs(q.x)))*(1.-smoothstep(.52,.58,abs(q.y)));

    vec3 bg=vec3(.0038,.007,.017);
    bg+=vec3(.005,.012,.024)*exp(-r*r*2.0);
    vec3 frame=vec3(.045,.105,.145)*(outer*.85+inner*.30+fine*.16);
    frame+=vec3(.035,.075,.105)*minorTicks;
    frame+=vec3(.075,.16,.21)*majorTicks;
    frame+=vec3(.11,.20,.25)*axisMarks;
    frame+=vec3(.018,.065,.095)*(guideA*.55+guideB*.4);
    frame+=vec3(.018,.075,.12)*orbitTrack;
    vec3 c=bg+light*aperture+cores*aperture+frame;
    c+=vec3(.006,.018,.032)*(crossX+crossY)*.12;
    c*=1.-.32*smoothstep(.84,.99,r);
    color=vec4(clamp(c,0.,1.),1.);
}
