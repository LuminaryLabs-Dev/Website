float mmLine(float phase,float width){
    float wave=sin(phase);
    float aa=max(fwidth(wave),.0010);
    return 1.-smoothstep(width,width+aa*1.28,abs(wave));
}
float mmRing(float radius,float target,float width){
    float aa=max(fwidth(radius),.00085);
    return 1.-smoothstep(width,width+aa*1.4,abs(radius-target));
}
void mainImage(out vec4 color,in vec2 pixel){
    float aspect=uResolution.x/max(1.,uResolution.y);
    float separation=mix(.36,.50,smoothstep(.62,1.45,aspect));
    vec2 p=uvp(pixel);
    float t=uTime;
    float rotation=.108*sin(t*.098)+.024*sin(t*.245+.35);
    vec2 q=rot(rotation)*p;
    vec2 northPos=q-vec2(-separation,0.);
    vec2 southPos=q-vec2(separation,0.);
    float rn2=max(dot(northPos,northPos),.0004);
    float rs2=max(dot(southPos,southPos),.0004);
    float rn=sqrt(rn2),rs=sqrt(rs2);

    // Complex-potential dipole with a breathing quadrupole and a restrained octupole.
    // Real potential and harmonic conjugate stay paired; their gradient is the field.
    float quad=.040*sin(t*.112+.28);
    float oct=.0055*cos(t*.078-.52);
    float x=q.x,y=q.y;
    float potential=log(rn/rs)+quad*(x*x-y*y)+oct*(x*x*x-3.*x*y*y);
    float stream=atan(northPos.y,northPos.x)-atan(southPos.y,southPos.x)
                +2.*quad*x*y+oct*(3.*x*x*y-y*y*y);
    vec2 field=northPos/rn2-southPos/rs2
              +2.*quad*vec2(x,-y)+3.*oct*vec2(x*x-y*y,-2.*x*y);
    float fieldSquared=dot(field,field);
    float fieldMagnitude=sqrt(max(fieldSquared,.00000001));
    float fieldEnergy=sat(log(1.+fieldMagnitude*.33)*.81);
    float fieldFalloff=1./(1.+.078*dot(q,q));

    // The analytic field Jacobian exposes strain and streamline curvature.
    float rn4=rn2*rn2,rs4=rs2*rs2;
    float jxx=(rn2-2.*northPos.x*northPos.x)/rn4-(rs2-2.*southPos.x*southPos.x)/rs4
              +2.*quad+6.*oct*x;
    float jxy=-2.*northPos.x*northPos.y/rn4+2.*southPos.x*southPos.y/rs4-6.*oct*y;
    float jyy=(rn2-2.*northPos.y*northPos.y)/rn4-(rs2-2.*southPos.y*southPos.y)/rs4
              -2.*quad-6.*oct*x;
    vec2 fieldDerivative=vec2(jxx*field.x+jxy*field.y,jxy*field.x+jyy*field.y);
    float curvature=abs(field.x*fieldDerivative.y-field.y*fieldDerivative.x)
                   /max(fieldSquared*fieldMagnitude,.0005);
    float curvatureEnergy=sat(curvature*.12);
    float strainEnergy=sat((abs(jxx)+abs(jxy)+abs(jyy))*.000055);

    // Streamlines, equipotentials and fine filaments form a coherent magnetic atlas.
    float streamPhase=stream*18.;
    float primary=mmLine(streamPhase,.016+.010*fieldEnergy+.002*curvatureEnergy);
    float secondary=mmLine(stream*9.,.025);
    float filament=mmLine(stream*36.+.075*sin(potential*1.8-t*.12),.027);
    float sheath=exp(-abs(sin(streamPhase))*4.25);
    float potentialFine=mmLine(potential*5.6+.07*sin(t*.16),.023);
    float potentialMajor=mmLine(potential*2.8+.04*sin(t*.11),.019);
    float ribbon=exp(-abs(sin(streamPhase))*2.0)*fieldFalloff;

    float poleBlend=smoothstep(-separation*1.16,separation*1.16,q.x+.018*sin(t*.24+q.y*2.));
    vec3 northColor=vec3(.018,.39,1.0);
    vec3 southColor=vec3(1.0,.30,.075);
    vec3 fluxColor=mix(northColor,southColor,poleBlend);
    vec3 bendColor=mix(fluxColor,vec3(.60,.79,1.0),curvatureEnergy*.34);
    vec3 contourColor=mix(vec3(.10,.46,.88),vec3(.88,.38,.16),poleBlend);
    float shimmer=.92+.08*sin(potential*2.75-stream*1.7-t*.5);

    // A deep observatory background with a restrained magnetopause boundary.
    float radius=length(q),angle=atan(q.y,q.x);
    float vignette=1.-.37*smoothstep(.56,2.35,radius);
    vec3 background=mix(vec3(.0014,.0038,.011),vec3(.009,.020,.039),sat(.10+.10*radius));
    vec2 gridCell=abs(fract(q*3.25+.5)-.5);
    float grid=1.-smoothstep(.010,.025,min(gridCell.x,gridCell.y));
    vec2 fineCell=abs(fract(q*12.4+.5)-.5);
    float fineGrid=1.-smoothstep(.008,.020,min(fineCell.x,fineCell.y));
    float radial=mmRing(radius,.43,.003)+mmRing(radius,.88,.0026);
    float equator=exp(-abs(q.y)*80.)*exp(-abs(q.x)*.66);
    float axis=exp(-abs(q.x)*76.)*exp(-abs(q.y)*.22);
    float boundaryRadius=.99+.042*sin(angle*2.-t*.15)+.014*sin(angle*5.+t*.20);
    float boundaryDistance=abs(radius-boundaryRadius);
    float boundaryGlow=exp(-boundaryDistance*23.);
    float boundaryLine=1.-smoothstep(.0025,.010,boundaryDistance);
    vec3 c=background*vignette;
    c+=grid*vec3(.004,.010,.018)+fineGrid*vec3(.001,.0024,.0048);
    c+=radial*vec3(.0035,.008,.014);
    c+=equator*vec3(.012,.032,.052)+axis*vec3(.002,.006,.012);
    c+=vec3(.025,.105,.19)*boundaryGlow*.10;
    c+=vec3(.08,.25,.39)*boundaryLine*.12;

    // Traveling packets and directional tracers carry energy along the field.
    float packetPhase=6.05*potential-t*2.55+.16*sin(stream*2.6);
    float packetC=max(0.,cos(packetPhase));
    float packetC2=packetC*packetC;
    float packetC4=packetC2*packetC2;
    float packetC8=packetC4*packetC4;
    float packetC16=packetC8*packetC8;
    float packetC32=packetC16*packetC16;
    float packetHalo=packetC8*packetC2*packetC;
    float packetCore=packetC16*packetC8*packetC4*packetC2*packetC;
    float packetSpark=packetC32*packetC32*packetC2;
    float tracerC=max(0.,cos(9.4*potential-t*3.05+stream));
    float tracerC2=tracerC*tracerC;
    float tracerC4=tracerC2*tracerC2;
    float tracerC8=tracerC4*tracerC4;
    float tracerC16=tracerC8*tracerC8;
    float tracer=tracerC16*tracerC8*tracerC2*tracerC*sheath;
    c+=bendColor*ribbon*(.072+.15*fieldEnergy+.045*strainEnergy)*shimmer;
    c+=bendColor*primary*(.49+1.02*fieldEnergy+.18*curvatureEnergy)*fieldFalloff*shimmer;
    c+=fluxColor*secondary*.082*fieldFalloff;
    c+=fluxColor*filament*.038*fieldFalloff;
    c+=mix(vec3(.12,.52,.95),vec3(.94,.40,.16),poleBlend)*potentialFine*.043*fieldFalloff;
    c+=contourColor*potentialMajor*.016*fieldFalloff;
    c+=fluxColor*packetHalo*sheath*fieldFalloff*.22;
    c+=mix(vec3(.30,.82,1.12),vec3(1.12,.50,.19),poleBlend)*packetCore*primary*.74;
    c+=vec3(.70,.91,1.)*packetSpark*primary*.32;
    c+=mix(vec3(.18,.76,1.),vec3(1.,.43,.16),poleBlend)*tracer*.16;

    // Moving auroral arcs sit outside the compact polar cores.
    float angleN=atan(northPos.y,northPos.x),angleS=atan(southPos.y,southPos.x);
    float beltN=.252+.021*sin(angleN*5.-t*.50);
    float beltS=.252+.021*sin(angleS*5.+t*.46);
    float arcCN=max(0.,cos(angleN*3.-t*.48));
    float arcCS=max(0.,cos(angleS*3.+t*.45));
    float arcCN2=arcCN*arcCN,arcCS2=arcCS*arcCS;
    float arcGateN=.24+.76*arcCN2*arcCN2;
    float arcGateS=.24+.76*arcCS2*arcCS2;
    float auroraN=exp(-abs(rn-beltN)*46.)*arcGateN;
    float auroraS=exp(-abs(rs-beltS)*46.)*arcGateS;
    c+=auroraN*vec3(.035,.38,.88)*.23+auroraS*vec3(.82,.24,.065)*.23;

    // Nested corona rings and high-energy cores preserve the original poles.
    float haloN=exp(-rn*5.8),haloS=exp(-rs*5.8);
    float outerN=exp(-abs(rn-.198)*34.),outerS=exp(-abs(rs-.198)*34.);
    float innerN=exp(-abs(rn-.087)*90.),innerS=exp(-abs(rs-.087)*90.);
    float coreN=exp(-rn*33.),coreS=exp(-rs*33.);
    float polePulse=.94+.06*sin(t*1.6);
    c+=haloN*northColor*.125+haloS*southColor*.125;
    c+=outerN*northColor*.105+outerS*southColor*.105;
    c+=innerN*northColor*.29+innerS*southColor*.29;
    c+=coreN*vec3(.18,.60,1.)*polePulse+coreS*vec3(1.,.42,.15)*polePulse;

    c=max(c,vec3(0.));
    c=c/(1.+c*.13);
    color=vec4(clamp(c,0.,1.),1.);
}
