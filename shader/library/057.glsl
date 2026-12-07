void mainImage(out vec4 color,in vec2 pixel){
    float aspect=uResolution.x/max(1.,uResolution.y);
    float separation=mix(.35,.48,smoothstep(.58,1.25,aspect));
    vec2 p=uvp(pixel);
    float rotation=.13*sin(uTime*.13)+.022*sin(uTime*.29+.4);
    vec2 q=rot(rotation)*p;
    vec2 northPos=q-vec2(-separation,0.),southPos=q-vec2(separation,0.);
    float rn=max(length(northPos),.012),rs=max(length(southPos),.012);

    // The 2D logarithmic potential and its harmonic conjugate form
    // orthogonal coordinates for the source-sink field.
    float potential=log(rn/rs);
    float stream=atan(northPos.y,northPos.x)-atan(southPos.y,southPos.x);
    vec2 field=northPos/(rn*rn)-southPos/(rs*rs);
    float fieldMagnitude=length(field);
    float fieldEnergy=sat(log(1.+fieldMagnitude*.31)*.78);

    float phaseWave=sin(stream*22.);
    float aa=max(fwidth(phaseWave),.0018);
    float lineWidth=mix(.016,.024,fieldEnergy);
    float fieldLine=1.-smoothstep(lineWidth,lineWidth+aa*1.35,abs(phaseWave));
    float fineWave=sin(stream*44.+.11*sin(potential*1.8-uTime*.12));
    float fineAA=max(fwidth(fineWave),.002);
    float fineLine=1.-smoothstep(.031,.031+fineAA,abs(fineWave));
    float lineSheath=exp(-abs(phaseWave)*4.6);

    float poleBlend=smoothstep(-separation*1.25,separation*1.25,q.x);
    vec3 northColor=vec3(.025,.36,.88);
    vec3 southColor=vec3(.92,.245,.055);
    vec3 fluxColor=mix(northColor,southColor,poleBlend);
    float fieldFalloff=1./(1.+.095*dot(q,q));
    float shimmer=.91+.09*sin(potential*2.6-stream*1.5-uTime*.42);

    // Deep instrument-like background with restrained meridian grid.
    float radius=length(q);
    float vignette=1.-.32*smoothstep(.62,2.35,radius);
    vec3 background=mix(vec3(.0025,.005,.012),vec3(.012,.022,.040),sat(.12+.10*radius));
    vec2 gridCell=abs(fract(q*3.3+.5)-.5);
    float grid=1.-smoothstep(.010,.024,min(gridCell.x,gridCell.y));
    vec2 fineCell=abs(fract(q*12.5+.5)-.5);
    float fineGrid=1.-smoothstep(.008,.019,min(fineCell.x,fineCell.y));
    float meridianAxis=exp(-abs(q.y)*92.)*exp(-abs(q.x)*.72);
    float equatorialHaze=exp(-abs(q.y)*10.)*exp(-abs(q.x)*.58);
    vec3 c=background*vignette;
    c+=grid*vec3(.0045,.011,.020)+fineGrid*vec3(.0012,.003,.006);
    c+=meridianAxis*vec3(.012,.032,.052);
    c+=equatorialHaze*vec3(.006,.014,.025);

    // Traveling energy packets move along the potential coordinate
    // while remaining constrained to the analytic streamlines.
    float travel=5.7*potential-uTime*1.72;
    float packetHalo=pow(max(0.,cos(travel)),8.);
    float packetCore=pow(max(0.,cos(travel)),28.);
    float packetSpark=pow(max(0.,cos(travel)),64.);
    float packetMask=lineSheath*fieldFalloff;

    float glow=lineSheath*(.085+.19*fieldEnergy)*fieldFalloff;
    float aura=exp(-abs(phaseWave)*2.15)*fieldFalloff;
    c+=fluxColor*glow*shimmer;
    c+=fluxColor*aura*(.018+.052*fieldEnergy)*shimmer;
    c+=fluxColor*fieldLine*(.43+1.12*fieldEnergy)*fieldFalloff*shimmer;
    c+=fluxColor*fineLine*.055*fieldFalloff;
    c+=fluxColor*packetHalo*packetMask*.16;
    c+=mix(vec3(.26,.74,1.05),vec3(1.05,.48,.18),poleBlend)*packetCore*fieldLine*.78;
    c+=vec3(.62,.86,1.)*packetSpark*fieldLine*.38;

    // Distinct but restrained pole cores, concentric field rings and corona.
    float haloN=exp(-rn*6.4),haloS=exp(-rs*6.4);
    float outerRingN=exp(-abs(rn-.17)*32.),outerRingS=exp(-abs(rs-.17)*32.);
    float innerRingN=exp(-abs(rn-.078)*88.),innerRingS=exp(-abs(rs-.078)*88.);
    float coreN=exp(-rn*34.),coreS=exp(-rs*34.);
    c+=haloN*northColor*.12+haloS*southColor*.12;
    c+=outerRingN*northColor*.085+outerRingS*southColor*.085;
    c+=innerRingN*northColor*.24+innerRingS*southColor*.24;
    c+=coreN*vec3(.16,.52,1.)+coreS*vec3(.95,.36,.12);

    // Soft highlight roll-off without lifting the dark field chamber.
    c=max(c,vec3(0.));
    c=c/(1.+c*.13);
    color=vec4(clamp(c,0.,1.),1.);
}
