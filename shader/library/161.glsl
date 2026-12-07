float bellJ0(float x){
    float y=x*x;
    float a=57568490574.0+y*(-13362590354.0+y*(651619640.7+y*(-11214424.18+y*(77392.33017+y*(-184.9052456)))));
    float b=57568490411.0+y*(1029532985.0+y*(9494680.718+y*(59272.64853+y*(267.8532712+y))));
    return a/b;
}
float bellJ1(float x){
    float y=x*x;
    float a=x*(72362614232.0+y*(-7895059235.0+y*(242396853.1+y*(-2972611.439+y*(15704.48260+y*(-30.16036606)))));
    float b=144725228442.0+y*(2300535178.0+y*(18583304.74+y*(99447.43394+y*(376.9991397+y))));
    return a/b;
}
float bellJ2(float x){return x<0.001?0.0:2.0*bellJ1(x)/x-bellJ0(x);}
void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=uvp(pixel);
    float r=length(p),a=r>0.00001?atan(p.y,p.x):0.0;
    const float R=0.76;
    float beatPhase=uTime*uBpm/60.0;
    float phase=6.2831853*beatPhase;
    float strike=exp(-5.0*fract(beatPhase));
    float q=uQuality;
    float x=clamp(r/R,0.0,1.0);

    float radial0=bellJ0(2.4048256*x);
    float radial1=bellJ1(3.8317060*x);
    float radial2=bellJ2(5.1356223*x);
    float mode0=radial0*cos(phase);
    float mode1=radial1*cos(3.0*a+phase*1.35);
    float mode2=radial2*sin(2.0*a-phase*1.7);
    float modal=0.34*mode0+0.62*mode1+0.44*mode2;
    float nodal=exp(-abs(modal)*33.0);
    float nodeFine=exp(-abs(modal)*88.0);

    float latticeA=sin(6.0*a+phase*0.62)*sin(22.0*x-phase*1.28);
    float latticeB=cos(9.0*a-phase*0.37)*sin(34.0*x+phase*1.72);
    float lattice=latticeA+0.42*latticeB;
    float interference=exp(-abs(lattice)*24.0);
    float microLattice=exp(-abs(lattice)*58.0);
    float radialPhase=39.0*r-phase*1.58;
    float traveling=exp(-abs(sin(radialPhase))*20.0)*(1.0-smoothstep(0.87,1.0,x));

    float causticR=0.605+0.017*sin(5.0*a+phase*0.24);
    float causticBand=exp(-abs(r-causticR)*82.0);
    float causticArc=pow(max(0.0,0.5+0.5*cos(14.0*a+phase*0.21)),8.0);
    float innerRing=exp(-abs(r-0.365)*112.0);
    float centerStar=pow(max(0.0,cos(6.0*a+phase*0.36)),10.0)*exp(-r*r*28.0);

    float inside=1.0-smoothstep(R-0.003,R+0.006,r);
    float nz=sqrt(max(0.0001,1.0-x*x));
    float fres=0.04+0.96*pow(1.0-nz,5.0);
    vec3 N=normalize(vec3((p/R)*0.72,nz));
    vec3 V=vec3(0.0,0.0,1.0);
    vec3 L1=normalize(vec3(-0.72,0.48,0.78));
    vec3 L2=normalize(vec3(0.82,-0.32,0.74));
    float spec1=pow(max(0.0,dot(reflect(-L1,N),V)),92.0);
    float diffuse=0.22+0.78*max(0.0,dot(N,normalize(L1+L2)));

    vec3 cyan=vec3(0.075,0.55,0.92);
    vec3 ice=vec3(0.48,0.82,1.0);
    vec3 copper=vec3(1.0,0.31,0.105);
    vec3 pearl=vec3(0.86,0.94,1.0);
    vec3 body=vec3(0.001,0.004,0.014)+vec3(0.0025,0.012,0.031)*exp(-x*x*3.6);
    vec3 c=vec3(0.0015,0.003,0.011)+vec3(0.004,0.014,0.032)*exp(-abs(r-(R+0.052))*16.0);
    c+=inside*body*diffuse;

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
    float glint=pow(max(0.0,cos(a*2.15+0.52)),38.0)+0.58*pow(max(0.0,cos(a*4.6-1.08)),26.0);
    float etch=pow(max(0.0,cos(a*60.0+0.12*sin(phase))),22.0);
    float rimEtch=pow(max(0.0,cos(a*60.0+phase*0.045)),22.0);
    vec3 rimTint=mix(cyan,copper,0.46);
    c+=outerRim*(ice*(0.74+1.48*glint)+copper*(0.16+0.54*glint));
    c+=innerLip*(pearl*(0.34+0.48*glint)+cyan*0.32);
    c+=lowerBevel*rimTint*0.30;
    c+=innerLip*etch*pearl*(0.18*q);
    c+=innerLip*rimEtch*pearl*(0.24*q);
    c+=outerHalo*rimTint*(0.07+0.10*fres);
    c+=inside*spec1*vec3(0.38,0.68,0.98)*0.72;
    c+=inside*fres*mix(cyan,pearl,0.52)*(0.08+0.18*strike);

    color=vec4(tone(c),1.0);
}
