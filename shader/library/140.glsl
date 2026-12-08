// Polymetric Dial — Pass 03: refined guilloche, optimized shading and final chronometer balance
float pdRing(float r,float center,float halfWidth,float aaR){
    float d=abs(r-center);
    return 1.-smoothstep(halfWidth-aaR,halfWidth+aaR,d);
}
float pdStroke(float d,float halfWidth,float aaD){
    return 1.-smoothstep(halfWidth-aaD,halfWidth+aaD,abs(d));
}
vec3 pdInk(float k){
    if(k<.5)return vec3(1.00,.53,.30);
    if(k<1.5)return vec3(1.00,.39,.57);
    if(k<2.5)return vec3(.70,.51,1.00);
    if(k<3.5)return vec3(.24,.73,1.00);
    return vec3(.30,.91,.70);
}
void mainImage(out vec4 color,in vec2 pixel){
    const float TAU=6.28318530718;
    vec2 p=uvp(pixel);
    float r=length(p);
    float a=fract(atan(p.y,p.x+1e-6)/TAU+.5);
    float beatCount=uTime*uBpm/60.;
    float aaR=max(fwidth(r),.00065);

    // Quiet instrument-field etching extends the composition beyond the bezel.
    vec3 c=vec3(.0045,.009,.018)+vec3(.020,.032,.050)*exp(-r*r*1.45);
    float fieldD=(r-1.16)/.19;
    float fieldRadius=exp(-fieldD*fieldD);
    float fieldWave=.5+.5*cos(TAU*(a*72.+r*7.5+fract(beatCount/45045.)));
    c+=vec3(.014,.027,.047)*fieldRadius*(.36+.64*fieldWave);
    c+=vec3(.034,.052,.079)*pdRing(r,1.075,.0008,aaR);
    c+=vec3(.020,.032,.051)*pdRing(r,1.19,.0007,aaR);
    float fieldIndex=floor(a*72.);
    float fieldCell=abs(fract(a*72.)-.5);
    float fieldMajor=1.-step(.5,mod(fieldIndex,6.));
    float fieldOuter=mix(1.052,1.038,fieldMajor);
    float fieldInner=1.020;
    float fieldBand=max(fieldInner-r,r-fieldOuter);
    float fieldTick=(1.-smoothstep(.0015,.0032,fieldBand))*(1.-smoothstep(.055,.14,fieldCell));
    c+=fieldTick*mix(vec3(.050,.078,.11),vec3(.29,.23,.16),fieldMajor);

    // Multi-lip bezel with a darker recessed plate and a restrained metal glint.
    float plate=1.-smoothstep(.925,.946,r);
    c=mix(c,vec3(.012,.022,.037),plate*.82);
    c+=vec3(.34,.43,.55)*pdRing(r,.932,.0025,aaR);
    c+=vec3(.075,.12,.17)*pdRing(r,.918,.0014,aaR);
    c+=vec3(.22,.30,.39)*pdRing(r,.905,.0009,aaR);
    c+=vec3(.075,.11,.15)*(1.-smoothstep(.002,.010,abs(r-.938)));
    c+=vec3(.12,.18,.24)*pdRing(r,.952,.00065,aaR);

    // Five true prime-meter trains: one cell per beat, one revolution per meter.
    for(int j=0;j<5;j++){
        float k=float(j);
        float steps=5.+2.*k;
        float rad=.225+.134*k;
        float phase=fract(fract(beatCount/steps)+.083*k);
        float cell=fract(a*steps);
        float edge=min(cell,1.-cell);
        float segment=smoothstep(.026,.073,edge);
        float seam=1.-smoothstep(.009,.030,edge);
        float seamLip=1.-smoothstep(.035,.14,abs(edge-.092));
        float signedDelta=fract(a-phase+.5)-.5;
        float headDistance=abs(signedDelta);
        float head=1.-smoothstep(.028/steps,.092/steps,headDistance);
        float trailDistance=fract(phase-a);
        float trail=1.-smoothstep(0.,3.1/steps,trailDistance);
        float trailEnergy=trail*trail;
        float beatPulse=1.-smoothstep(0.,.28,fract(fract(beatCount)+.11*k));

        float bandU=clamp((r-(rad-.041))/.082,0.,1.);
        float radialFace=.86+.14*(1.-abs(2.*bandU-1.));
        float bevelTop=1.-smoothstep(.06,.24,abs(bandU-.13));
        float bevelBottom=1.-smoothstep(.06,.25,abs(bandU-.87));
        float body=pdRing(r,rad,.041,aaR)*segment;
        vec3 ink=pdInk(k);
        float face=.22+.14*trailEnergy+.34*head+.12*beatPulse;
        c+=body*ink*face*radialFace;
        c+=body*vec3(.62,.73,.86)*bevelTop*.22;
        c-=body*vec3(.022,.033,.050)*bevelBottom*.38;
        c+=pdRing(r,rad-.033,.0009,aaR)*segment*vec3(.18,.25,.34);
        c-=pdRing(r,rad,.034,aaR)*seam*vec3(.009,.014,.023);
        c+=pdRing(r,rad,.036,aaR)*seamLip*vec3(.018,.027,.038);

        // Phase-locked cursor jewel, luminous trail and an independent outer halo.
        float jewelDist=length(vec2(signedDelta*TAU*rad,r-rad));
        float jewelAA=max(fwidth(jewelDist),.0007);
        float jewelHalo=(1.-smoothstep(.012-jewelAA,.060+jewelAA,jewelDist))*head;
        float jewelCore=(1.-smoothstep(.002-jewelAA,.008+jewelAA,jewelDist))*head;
        float jewelRim=(1.-smoothstep(.007-jewelAA,.015+jewelAA,abs(jewelDist-.009)))*head;
        c+=ink*jewelHalo*(.18+.16*trailEnergy);
        c+=vec3(.96,.98,1.)*jewelRim*.35;
        c+=vec3(1.,.96,.86)*jewelCore;
        c+=ink*pdRing(r,rad,.0014,aaR)*trailEnergy*.20;
        c+=vec3(.42,.51,.63)*pdRing(r,rad-.047,.0012,aaR);
        c+=vec3(.085,.13,.19)*pdRing(r,rad+.047,.0012,aaR);
        c+=vec3(.15,.22,.30)*pdRing(r,rad-.055,.0007,aaR);

        if(uQuality>.75){
            float micro=.5+.5*cos(TAU*(a*steps*2.+bandU*.22+k*.11));
            float microBand=1.-smoothstep(.16,.40,abs(bandU-.50));
            c+=body*ink*micro*microBand*.018;
        }
    }

    // 120 outer calibration marks and a twelve-part crown index.
    float index120=floor(a*120.);
    float indexCell=abs(fract(a*120.)-.5);
    float indexMajor=1.-step(.5,mod(index120,10.));
    float indexInner=mix(.887,.869,indexMajor);
    float indexOutside=max(indexInner-r,r-.896);
    float indexAngle=1.-smoothstep(.06,.12,indexCell);
    float indexMark=(1.-smoothstep(.001,.003,indexOutside))*indexAngle;
    c+=indexMark*mix(vec3(.12,.18,.25),vec3(.90,.72,.48),indexMajor);
    float crownCell=abs(fract(a*12.)-.5);
    float crownRad=max(.842-r,r-.861);
    float crown=(1.-smoothstep(.003,.006,crownRad))*(1.-smoothstep(.075,.15,crownCell));
    c+=crown*vec3(.88,.66,.39);

    // A 48-tooth escapement ring separates the five meters from the bearing.
    float gearCell=abs(fract(a*48.)-.5);
    float gearRad=max(.181-r,r-.190);
    float gear=(1.-smoothstep(.0015,.003,gearRad))*(1.-smoothstep(.055,.14,gearCell));
    float gearMajor=1.-step(.5,mod(floor(a*48.),4.));
    c+=gear*mix(vec3(.20,.29,.39),vec3(.35,.28,.20),gearMajor);
    c+=vec3(.12,.18,.25)*pdRing(r,.174,.0008,aaR);

    float hubCell=abs(fract(a*24.)-.5);
    float hubRad=max(.103-r,r-.114);
    float hubTicks=(1.-smoothstep(.0015,.0035,hubRad))*(1.-smoothstep(.07,.16,hubCell));
    c+=hubTicks*vec3(.38,.48,.59);

    // Layered bearing, two prime-meter hands and a beat-responsive pivot.
    float hub=1.-smoothstep(.151,.158,r);
    c=mix(c,vec3(.010,.021,.036),hub);
    float hubDisk=1.-smoothstep(.137,.148,r);
    float hubLight=exp(-r*r*330.);
    c+=hubDisk*vec3(.035,.055,.077)*(1.-r*.9);
    c+=vec3(.78,.59,.38)*pdRing(r,.160,.0022,aaR);
    c+=vec3(.19,.29,.39)*pdRing(r,.139,.0010,aaR);
    c+=vec3(.55,.40,.27)*pdRing(r,.116,.0011,aaR);
    c+=vec3(.18,.10,.055)*hubLight;
    float handA=TAU*fract(fract(beatCount/5.)+.02);
    float handB=TAU*fract(fract(beatCount/13.)+.31);
    vec2 dirA=vec2(cos(handA),sin(handA));
    vec2 dirB=vec2(cos(handB),sin(handB));
    float hand1=pdStroke(seg(p,vec2(0),dirA*.125),.0019,aaR);
    float hand2=pdStroke(seg(p,-dirB*.018,dirB*.095),.0027,aaR);
    c+=vec3(1.,.82,.56)*hand1*.95+vec3(.31,.84,.91)*hand2*.84;
    float hubBeat=beat(uBpm,1.);
    float hubGlow=1.-smoothstep(.035,.155,r);
    c+=vec3(1.,.58,.29)*hubGlow*(.10+.34*hubBeat);
    float pin=1.-smoothstep(.009,.013,r);
    c=mix(c,vec3(1.,.84,.58),pin);
    c+=vec3(1.,.70,.43)*pdRing(r,.020,.0012,aaR);

    // Brushed-metal grain is coherent with the dial's radial machining.
    float sheen=.5+.5*cos(TAU*(a*96.));
    float brushD=(r-.852)/.020;
    float brushed=exp(-brushD*brushD);
    c+=vec3(.018,.027,.039)*sheen*brushed;
    c*=1.-.19*smoothstep(.73,1.36,r);
    color=vec4(clamp(c,0.,1.),1.);
}
