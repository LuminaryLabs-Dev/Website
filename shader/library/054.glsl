// Polarized Crystal — layered Jones retarders with wavelength-dispersive phase.
float crystalHex(vec2 p){
    return max(abs(p.x*.8660254+p.y*.5),max(abs(p.x*.8660254-p.y*.5),abs(p.y)));
}

void applyRetarder(inout vec3 exr,inout vec3 exi,inout vec3 eyr,inout vec3 eyi,float axis,vec3 phase){
    float c=cos(axis),s=sin(axis);
    vec3 fastR=c*exr+s*eyr;
    vec3 fastI=c*exi+s*eyi;
    vec3 slowR=-s*exr+c*eyr;
    vec3 slowI=-s*exi+c*eyi;
    vec3 phaseR=cos(phase),phaseI=sin(phase);
    vec3 turnedR=slowR*phaseR-slowI*phaseI;
    vec3 turnedI=slowR*phaseI+slowI*phaseR;
    exr=c*fastR-s*turnedR;
    exi=c*fastI-s*turnedI;
    eyr=s*fastR+c*turnedR;
    eyi=s*fastI+c*turnedI;
}

vec3 polarizedTransmission(float axisA,float axisB,float inputAngle,float analyzerAngle,vec3 phaseA,vec3 phaseB){
    vec3 exr=vec3(cos(inputAngle)),exi=vec3(0.0);
    vec3 eyr=vec3(sin(inputAngle)),eyi=vec3(0.0);
    applyRetarder(exr,exi,eyr,eyi,axisA,phaseA);
    applyRetarder(exr,exi,eyr,eyi,axisB,phaseB);
    float ca=cos(analyzerAngle),sa=sin(analyzerAngle);
    vec3 ar=ca*exr+sa*eyr;
    vec3 ai=ca*exi+sa*eyi;
    return clamp(ar*ar+ai*ai,0.0,1.0);
}

void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=uvp(pixel);
    float t=uTime;
    vec2 q=rot(.068*t+.12)*p;
    float r=length(q);
    float angle=atan(q.y,q.x+.00001);
    float edge=crystalHex(q);
    float aa=max(fwidth(edge),.00065);
    float plate=1.0-smoothstep(.826-aa,.826+aa,edge);
    float sector=floor((angle+PI)*3.0/PI);
    float local=mod(angle+PI/6.0,PI/3.0)-PI/6.0;
    float face=clamp(cos(local),0.0,1.0);
    float fresnel=.035+.965*pow(1.0-face,5.0);

    // Two slightly misaligned retarders create a layered, wavelength-dependent Jones response.
    float opticA=.22*sin(6.0*angle+.78*r-.17*t)+.09*cos(3.0*angle+.15*t)+.035*sin(2.0*r*PI+.10*t);
    float opticB=opticA+.39+.075*sin(2.0*angle+1.65*r-.13*t);
    float thicknessA=13.5+12.5*r+1.75*sin(6.0*angle+1.48*r-.14*t)+.82*cos(12.0*angle+.10*t);
    float thicknessB=8.2+6.2*r+1.22*cos(3.0*angle-2.10*r+.12*t)+.52*sin(9.0*angle-.11*t);
    vec3 wavelength=vec3(.610,.550,.460);
    vec3 inv2=1.0/(wavelength*wavelength);
    vec3 inv4=inv2*inv2;
    vec3 deltaN_A=vec3(.0084)+.0018*inv2+.00013*inv4;
    vec3 deltaN_B=vec3(.0061)+.00135*inv2+.00010*inv4;
    vec3 phaseA=6.2831853*thicknessA*deltaN_A/wavelength;
    vec3 phaseB=6.2831853*thicknessB*deltaN_B/wavelength;
    float inputAngle=.145+.035*sin(.12*t);
    float analyzerAngle=inputAngle+1.17+.065*sin(.16*t);
    vec3 transmission=polarizedTransmission(opticA,opticB,inputAngle,analyzerAngle,phaseA,phaseB);

    // Phase-domain warping separates the three spectral bands without hard temporal steps.
    float phaseWarp=.46*sin(6.0*angle+1.32*r-.13*t)+.19*cos(12.0*angle-.09*t)+.12*sin(3.0*angle-2.0*r+.08*t);
    vec3 spectralPhase=phaseA+phaseB*vec3(.82,-.64,.76)+vec3(0.0,2.0943951,4.1887902)+phaseWarp;
    vec3 phaseBands=.12+.88*(.5+.5*cos(spectralPhase));
    vec3 prismColor=phaseBands.r*vec3(.055,.66,1.0)
                   +phaseBands.g*vec3(1.0,.12,.66)
                   +phaseBands.b*vec3(1.0,.68,.16);
    vec3 analyzerGate=.52+.48*transmission;
    vec3 spectrum=prismColor*analyzerGate;
    spectrum+=transmission*vec3(.12,.15,.20);

    float facetTone=.78+.22*cos(sector*1.0472+.25*sin(r*5.0-.12*t));
    float facetWash=.70+.30*max(0.0,cos(angle+.86));
    float rosePhase=6.0*angle+2.28*r-.16*t+.22*sin(6.0*angle-.32*r+.10*t);
    float roseA=.5+.5*cos(rosePhase);
    float roseB=.5+.5*cos(rosePhase+2.0943951);
    float roseC=.5+.5*cos(rosePhase+4.1887902);
    float roseMask=smoothstep(.07,.24,r)*(1.0-smoothstep(.70,.82,r));
    vec3 roseColor=roseA*vec3(.08,.54,1.0)+roseB*vec3(1.0,.14,.64)+roseC*vec3(.94,.58,.18);
    float radialPetal=pow(max(0.0,cos(6.0*angle+2.20*r-.16*t)),3.0)*smoothstep(.08,.26,r)*(1.0-smoothstep(.66,.82,r));
    float counterPetal=pow(max(0.0,cos(6.0*angle-2.65*r+.12*t)),6.0)*smoothstep(.20,.42,r)*(1.0-smoothstep(.72,.82,r));
    float phaseLattice=.5+.5*cos(phaseA.g+phaseB.b+4.8*r+.5*sin(6.0*angle-.12*t));
    float lamella=exp(-abs(sin(12.0*r+.46*sin(6.0*angle-.12*t)))*88.0)*smoothstep(.10,.22,r);
    float strata=exp(-abs(sin(19.0*r+.34*cos(6.0*angle+.09*t)))*76.0)*smoothstep(.25,.38,r);
    float seam=exp(-abs(sin(3.0*angle+.12*sin(5.0*r-.1*t)))*r*250.0);
    float subFacet=exp(-abs(sin(6.0*angle+.24*sin(4.2*r-.12*t)))*r*138.0);
    float innerHex=exp(-abs(crystalHex(q*1.30)-.785)*100.0);
    float innerRing=exp(-abs(r-(.285+.018*sin(6.0*angle-.12*t)))*84.0);
    float midRing=exp(-abs(r-(.535+.018*cos(6.0*angle+.11*t)))*74.0);
    float coreHex=1.0-smoothstep(.19,.225,crystalHex(q*2.55+vec2(.006*sin(.3*t),.004*cos(.27*t))));
    float centerRing=exp(-abs(r-(.18+.012*sin(6.0*angle-.10*t)))*116.0);
    float coreGlow=exp(-r*r*11.0);
    float lightAngle=-.96+.13*sin(.11*t);
    float spec=pow(max(0.0,cos(angle-lightAngle)),32.0)*smoothstep(.18,.70,r);
    float vertexGlint=pow(max(0.0,cos(6.0*angle+.20*t)),52.0)*smoothstep(.66,.815,r);
    float caustic=pow(max(0.0,cos(6.0*angle+2.62*r-.17*t)),16.0)*exp(-abs(r-.56)*7.2);
    float edgeRim=exp(-abs(edge-.802)*108.0);
    float bevel=exp(-abs(edge-.774)*50.0);
    float sidewall=exp(-abs(edge-.741)*34.0);
    float innerBevel=exp(-abs(crystalHex(q*1.22)-.796)*62.0);
    float ghostRim=exp(-abs(crystalHex(q*1.075+vec2(.0,.012*sin(.1*t)))-.821)*88.0);

    vec3 facetTint=mix(vec3(1.0,.93,1.08),vec3(.76,1.05,1.18),.5+.5*cos(sector*1.0472+phaseWarp));
    vec3 body=vec3(.008,.015,.038);
    body+=spectrum*vec3(.72,.82,1.02)*(.66+.26*facetWash)*facetTone*facetTint;
    body+=roseColor*.17*roseMask;
    body+=vec3(.48,.13,.54)*radialPetal*(.28+.42*phaseLattice);
    body+=vec3(.055,.028,.12)*exp(-r*r*2.6);
    body+=vec3(.30,.14,.52)*centerRing*.24;
    body+=vec3(.12,.48,.72)*counterPetal*.22;
    body+=vec3(.12,.34,.52)*lamella*(.18+.24*phaseLattice);
    body+=vec3(.17,.29,.52)*strata*.14;
    body+=vec3(.10,.28,.48)*innerRing*.24;
    body+=vec3(.08,.23,.45)*midRing*.18;
    body+=vec3(.13,.32,.52)*subFacet*.24;
    body+=vec3(.16,.36,.56)*seam*.27;
    body+=vec3(.34,.54,.78)*innerHex*.24;
    body+=vec3(.42,.62,.84)*innerBevel*.22;
    body+=vec3(.46,.68,.91)*spec*.42;
    body+=vec3(.84,.94,1.0)*vertexGlint*.40;
    body+=vec3(.58,.30,.82)*coreHex*.48;
    body+=vec3(.38,.20,.64)*coreGlow*.28;
    body+=vec3(.30,.56,.82)*caustic*.25;
    body+=vec3(.24,.50,.72)*sidewall*.42;
    body+=vec3(.46,.70,.90)*bevel*.54;
    body+=vec3(.68,.85,1.0)*edgeRim*.70;
    body+=vec3(.20,.42,.70)*ghostRim*.22;
    body*=plate;

    float orbit=exp(-abs(r-1.055)*96.0)*(.026+.018*cos(6.0*angle-.09*t));
    float ghostRing=exp(-abs(r-1.115)*72.0)*(.5+.5*cos(6.0*angle+.2*t));
    vec3 bg=vec3(.0035,.008,.020)+vec3(.014,.031,.058)*exp(-r*r*2.0);
    bg+=vec3(.020,.058,.105)*orbit+vec3(.012,.026,.052)*ghostRing;
    color=vec4(clamp(mix(bg,body,plate),0.0,1.0),1.0);
}
