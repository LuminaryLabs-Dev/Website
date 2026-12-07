// Ion Vortex — a five-arm, differentially rotating ionized plasma spiral.
// Analytic log-spiral phase with advected turbulence and scale-separated emission.
float ivBand(float x,float width,float aa){float z=x/max(width+aa,.001);return exp(-z*z);}
float ivStar(vec2 p,float footprint){
    vec2 i=floor(p), f=fract(p)-.5;
    float h=h2(i);vec2 offset=vec2(h2(i+17.3),h2(i-31.7))*.48-.24;
    float radius=mix(.045,.12,h2(i+5.));
    float w=sqrt(radius*radius+footprint*footprint);
    return step(.978,h)*exp(-dot(f-offset,f-offset)/(w*w))*radius*radius/(w*w)*mix(.35,1.,h2(i+9.));
}
void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=uvp(pixel), q=rot(-.18)*p; q.y*=1.13; q*=1.12;
    float t=uTime*.24,r=length(q),a=atan(q.y,q.x+1e-7),sr=sqrt(r*r+.025*.025);
    // A bounded radial angular velocity gives the core faster motion than the outskirts.
    // Bounded periodic differential twist avoids unbounded spatial frequencies over time.
    float drift=.50*t+.35*sin(.37*t)/(1.+3.*r*r);
    vec2 adv=rot(-drift)*q;
    float n=fb(adv*5.+vec2(.13*t,-.18*t));
    float phase=5.*a+8.*log(sr+.12)-5.*drift+1.45*(n-.5)+.36*sin(r*9.-t);
    float ad=abs(sin(.5*phase));
    float aa=clamp(length(vec2(dFdx(ad),dFdy(ad)))*.60,.006,.13);
    float body=ivBand(ad,.39,aa), spine=ivBand(ad,.064,aa);
    float offset=.18+.10*sin(15.*r-1.3*t+4.*n);
    float edge=ivBand(abs(ad-offset),.025,aa);
    float rr=25.*r+2.1*t+2.*n;
    float knot=pow(.5+.5*cos(rr),7.);
    float grain=noise2(vec2(45.*r+1.1*t,12.*cos(phase)+n*2.));
    // Nested strands follow the spiral rather than overlaying unrelated noise.
    float finePhase=phase*4.+r*17.+5.*n;
    float fineWave=.5+.5*cos(finePhase);
    float fineAA=clamp(fwidth(cos(finePhase)),.0,1.);
    float fil=pow(fineWave,mix(12.,3.,fineAA));
    float asym=.72+.28*cos(2.*a-2.*drift+.7*r);
    float envelope=smoothstep(.035,.14,r)*exp(-1.6*r*r);
    float bright=envelope/(.40+r);
    vec3 c=vec3(.0025,.002,.009)+exp(-r*r*1.3)*vec3(.012,.004,.035);
    float cloud=fb(adv*2.8+vec2(.1*t,3.));
    c+=exp(-r*r*1.7)*cloud*vec3(.025,.009,.06);
    c+=body*bright*(.28+.85*grain)*vec3(.34,.045,.82)*asym;
    c+=spine*bright*(.44+1.7*knot)*vec3(.045,.50,1.30);
    c+=edge*bright*(.18+.8*grain)*vec3(.75,.07,.48)*.75;
    c+=fil*body*bright*vec3(.10,.25,.52)*.38;
    // Rare moving emission beads are constrained to the narrow plasma spine.
    float pulse=pow(.5+.5*cos(52.*r+3.4*t+7.*n),20.);
    float bead=spine*pulse*smoothstep(.48,.76,grain);
    c+=bead*bright*vec3(.65,1.5,2.3)*.8;
    float halo=exp(-r*r*24.);
    c+=halo*vec3(.23,.048,.36)+exp(-r*23.)*vec3(3.1,2.1,3.3);
    // Distinct star depths with energy-compensated subpixel footprints.
    for(int j=0;j<3;j++){
        float z=float(j)+1.;float scale=20.+z*13.;
        vec2 s=rot(t*.045/z)*p*scale+vec2(z*19.7,z*7.3);
        float footprint=scale*1.0/max(1.,min(uResolution.x,uResolution.y));
        c+=ivStar(s,footprint)*mix(vec3(.46,.57,1.),vec3(1.,.69,.85),z/4.)*.50/z;
    }
    color=vec4(tone(c),1.);
}
