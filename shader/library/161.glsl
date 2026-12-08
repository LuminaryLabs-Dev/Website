float bellJ0(float x){
    float y=x*x;
    float a=57568490574.0+y*(-13362590354.0+y*(651619640.7+y*(-11214424.18+y*(77392.33017+y*(-184.9052456)))));
    float b=57568490411.0+y*(1029532985.0+y*(9494680.718+y*(59272.64853+y*(267.8532712+y))));
    return a/b;
}
float bellJ1(float x){
    float y=x*x;
    float a=x*(72362614232.0+y*(-7895059235.0+y*(242396853.1+y*(-2972611.439+y*(15704.48260+y*(-30.16036606))))));
    float b=144725228442.0+y*(2300535178.0+y*(18583304.74+y*(99447.43394+y*(376.9991397+y))));
    return a/b;
}
float bellJ2(float x){return x<0.001?0.0:2.0*bellJ1(x)/x-bellJ0(x);}
float bellJ3(float x){return x<0.001?0.0:4.0*bellJ2(x)/x-bellJ1(x);}
void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=uvp(pixel);
    float r=length(p),a=r>0.00001?atan(p.y,p.x):0.0;
    const float R=0.76;
    float beatPhase=uTime*max(uBpm,1.0)/60.0;
    float phase=6.2831853*beatPhase;
    float strike=pow(0.5+0.5*cos(phase),6.0);
    float q=uQuality;
    float x=clamp(r/R,0.0,1.0);

    const float K0=2.4048256;
    const float K1=3.8317060;
    const float K2=5.1356223;
    const float K3=6.3801619;
    float omega1=K1/K0;
    float omega2=K2/K0;
    float omega3=K3/K0;
    float radial0=bellJ0(K0*x);
    float radial1=bellJ1(K1*x);
    float radial2=bellJ2(K2*x);
    float radial3=bellJ3(K3*x);
    float phase1=phase*omega1+0.12;
    float phase2=phase*omega2-0.23;
    float phase3=phase*omega3+0.31;
    float mode0=radial0*cos(phase);
    float mode1=radial1*cos(a+phase1);
    float mode2=radial2*sin(2.0*a-phase2);
    float mode3=radial3*cos(3.0*a+phase3);
    float modal=0.34*mode0+0.43*mode1+0.39*mode2+0.31*mode3;
    float nodal=exp(-abs(modal)*31.0);
    float nodeFine=exp(-abs(modal)*82.0);

    float latticeA=sin(6.0*a+phase1*0.42)*sin(22.0*x-phase2*0.60);
    float latticeB=cos(9.0*a-phase2*0.31)*sin(34.0*x+phase3*0.65);
    float lattice=latticeA+0.42*latticeB;
    float interference=exp(-abs(lattice)*24.0);
    float microLattice=exp(-abs(lattice)*58.0);
    float radialPhase=39.0*r-phase2*0.74;
    float traveling=exp(-abs(sin(radialPhase))*20.0)*(1.0-smoothstep(0.87,1.0,x));

    float causticR=0.605+0.017*sin(5.0*a+phase1*0.13);
    float causticBand=exp(-abs(r-causticR)*82.0);
    float causticArc=pow(max(0.0,0.5+0.5*cos(14.0*a+phase2*0.10)),8.0);
    float innerRing=exp(-abs(r-0.365)*112.0);
    float centerStar=pow(max(0.0,cos(6.0*a+phase*0.36)),10.0)*exp(-r*r*28.0);

    float inside=1.0-smoothstep(R-0.003,R+0.006,r);
    float nz=sqrt(max(0.0001,1.0-x*x));
    float surfaceHeight=0.074*modal+0.014*lattice;
    vec2 slope=vec2(dFdx(surfaceHeight),dFdy(surfaceHeight))*min(uResolution.x,uResolution.y);
    vec3 N=normalize(vec3((p/R)*0.50-slope*0.125,max(0.075,nz)));
    vec3 V=vec3(0.0,0.0,1.0);
    vec3 L1=normalize(vec3(-0.72,0.48,0.78));
    vec3 L2=normalize(vec3(0.82,-0.32,0.74));
    float cosTheta=max(0.0,dot(N,V));
    float fres=0.035+0.965*pow(1.0-cosTheta,5.0);
    float thickness=0.018+0.034*nz+0.008*abs(modal);
    float opticalDepth=thickness/max(0.16,cosTheta);
    vec3 absorption=exp(-vec3(0.82,0.25,0.075)*opticalDepth*2.2);
    vec3 spectralEnv;
    if(q>0.5){
        vec3 refrR=refract(-V,N,1.0/1.475);
        vec3 refrG=refract(-V,N,1.0/1.500);
        vec3 refrB=refract(-V,N,1.0/1.525);
        vec3 envR=sky(refrR),envG=sky(refrG),envB=sky(refrB);
        spectralEnv=vec3(envR.r,envG.g,envB.b);
    }else{
        spectralEnv=sky(refract(-V,N,1.0/1.500));
    }
    vec3 reflectedEnv=sky(reflect(-V,N));
    float spec1=pow(max(0.0,dot(reflect(-L1,N),V)),92.0);
    float spec2=pow(max(0.0,dot(reflect(-L2,N),V)),58.0);
    float diffuse=0.22+0.78*max(0.0,dot(N,normalize(L1+L2)));

    vec3 cyan=vec3(0.075,0.55,0.92);
    vec3 ice=vec3(0.48,0.82,1.0);
    vec3 copper=vec3(1.0,0.31,0.105);
    vec3 pearl=vec3(0.86,0.94,1.0);
    vec3 body=vec3(0.001,0.004,0.014)+vec3(0.0025,0.012,0.031)*exp(-x*x*3.6);
    vec3 c=vec3(0.0015,0.003,0.011)+vec3(0.004,0.014,0.032)*exp(-abs(r-(R+0.052))*16.0);
    c+=inside*body*diffuse*absorption;
    c+=inside*spectralEnv*absorption*vec3(0.48,0.56,0.68)*(0.30+0.70*nz);
    c+=inside*reflectedEnv*vec3(0.19,0.25,0.34)*(0.25+0.75*fres);
    float filmPhase=6.2831853*(opticalDepth*7.5)+phase*0.018;
    vec3 thinFilm=0.5+0.5*cos(filmPhase+vec3(0.0,2.0943951,4.1887902));
    c+=inside*thinFilm*vec3(0.065,0.078,0.105)*(0.20+0.80*fres);

    vec3 modeTint=mix(cyan,copper,0.5+0.5*sin(phase*0.5+modal*4.2));
    c+=inside*nodal*modeTint*(0.58+0.22*strike);
    c+=inside*nodeFine*pearl*(0.22*q);
    c+=inside*interference*mix(cyan,ice,0.55)*(0.30+0.10*strike);
    c+=inside*microLattice*pearl*(0.14*q);
    c+=inside*traveling*mix(ice,cyan,0.38)*(0.13+0.08*strike);
    c+=inside*causticBand*causticArc*mix(cyan,copper,0.22)*(0.40+0.18*q);
    c+=inside*innerRing*ice*(0.055+0.045*q);
    c+=centerStar*mix(cyan,copper,0.5+0.5*sin(phase))*0.34;

    float outerRim=exp(-pow((r-R)/0.0025,2.0));
    float innerLip=exp(-pow((r-(R-0.022))/0.004,2.0));
    float lowerBevel=exp(-abs(r-(R-0.012))*142.0);
    float outerHalo=exp(-abs(r-(R+0.012))*26.0);
    float glint=pow(max(0.0,cos(a*2.15+0.52-phase*0.055)),38.0)+0.58*pow(max(0.0,cos(a*4.6-1.08+phase*0.032)),26.0);
    float etch=pow(max(0.0,cos(a*60.0+0.12*sin(phase))),22.0);
    float rimEtch=pow(max(0.0,cos(a*60.0+phase*0.045)),22.0);
    vec3 rimTint=mix(cyan,copper,0.46);
    c+=outerRim*(ice*(0.74+1.48*glint)+copper*(0.16+0.54*glint));
    c+=innerLip*(pearl*(0.34+0.48*glint)+cyan*0.32);
    c+=lowerBevel*rimTint*0.30;
    c+=innerLip*etch*pearl*(0.18*q);
    c+=innerLip*rimEtch*pearl*(0.24*q);
    c+=outerHalo*rimTint*(0.07+0.10*fres);
    float edgeR=exp(-abs(r-(R-0.002))*190.0);
    float edgeG=exp(-abs(r-(R-0.006))*190.0);
    float edgeB=exp(-abs(r-(R-0.010))*190.0);
    c+=vec3(edgeR*0.10,edgeG*0.14,edgeB*0.21);
    c+=inside*spec1*vec3(0.38,0.68,0.98)*0.72;
    c+=inside*spec2*vec3(0.20,0.37,0.58)*0.28;
    c+=inside*fres*mix(cyan,pearl,0.52)*(0.12+0.25*strike);

    // A soft resonant wave leaves the glass edge and fades into the dark field.
    float outside=smoothstep(R+0.002,R+0.018,r);
    float waveDistance=max(0.0,r-R);
    float waveA=exp(-pow(sin(waveDistance*76.0-phase*0.68)*4.5,2.0))*exp(-waveDistance*7.0);
    float waveB=exp(-pow(sin(waveDistance*43.0-phase*0.37+0.8)*3.8,2.0))*exp(-waveDistance*4.5);
    c+=outside*(waveA*0.050+waveB*0.022)*vec3(0.18,0.58,1.0)*(0.35+0.65*strike);

    // Fine calibration marks make the circular resonator read as an instrument.
    float turns=a/6.2831853+0.5;
    float tickCoord=turns*48.0;
    float sector=floor(tickCoord+0.5);
    float angularOffset=abs(fract(tickCoord+0.5)-0.5)*6.2831853*(R+0.045);
    float majorTick=1.0-step(0.5,mod(sector,4.0));
    float tickLength=mix(0.008,0.021,majorTick);
    float tickRadius=R+0.026+tickLength*0.5;
    float tick=exp(-pow((r-tickRadius)/0.0024,2.0))*(1.0-smoothstep(0.0018,0.0042,angularOffset));
    float track=exp(-abs(r-(R+0.032))*170.0)+0.42*exp(-abs(r-(R+0.069))*92.0);
    c+=tick*vec3(0.20,0.34,0.48);
    c+=track*vec3(0.020,0.052,0.084);

    // A restrained central striker lens anchors the modal field.
    float bossFill=1.0-smoothstep(0.038,0.098,r);
    float bossRim=exp(-abs(r-0.094)*170.0);
    float bossCore=exp(-abs(r-0.043)*230.0);
    float bossStar=pow(max(0.0,cos(8.0*a+phase*0.32)),12.0)*exp(-r*r*175.0);
    c+=inside*bossFill*vec3(0.004,0.013,0.026);
    c+=inside*bossRim*vec3(0.075,0.22,0.34);
    c+=inside*bossCore*vec3(0.065,0.14,0.22);
    c+=bossStar*vec3(0.24,0.48,0.72)*(0.12+0.12*strike);

    // A slow radial pulse travels through the glass without resetting at a beat boundary.
    float pulseRadius=0.34+0.25*(0.5+0.5*sin(phase*0.5-0.7));
    float pulseRing=exp(-pow((r-pulseRadius)/0.013,2.0));
    c+=inside*pulseRing*mix(ice,cyan,0.35)*(0.060+0.105*strike);

    color=vec4(tone(c),1.0);
}
