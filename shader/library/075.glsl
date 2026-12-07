// Moire Loom — warped grating interference, analytic filament coverage.
float loomIntegral(float x,float width){
    return floor(x)*(2.0*width)+clamp(fract(x),0.0,2.0*width);
}
float loomThread(float phase,float width){
    float x=phase/PI+width;
    float aa=max(0.5*fwidth(x),0.0005);
    return clamp((loomIntegral(x+aa,width)-loomIntegral(x-aa,width))/(2.0*aa),0.0,1.0);
}
float loomRim(float r,float center,float width){
    float d=abs(r-center);
    float aa=max(0.5*fwidth(r),0.0005);
    return 1.0-smoothstep(max(0.0,width-aa),width+aa,d);
}
void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=uvp(pixel);
    float t=2.0*PI*fract(uTime/96.0);
    float r2=dot(p,p),r=sqrt(r2);
    vec2 z2=vec2(p.x*p.x-p.y*p.y,2.0*p.x*p.y)/max(r2,0.0001);
    vec2 z4=vec2(z2.x*z2.x-z2.y*z2.y,2.0*z2.x*z2.y);
    float h=z4.x*z4.x-z4.y*z4.y;
    float s=2.0*z4.x*z4.y;
    float rose=h*cos(t)+s*sin(t);
    float turn=0.14+0.10*sin(t);
    vec2 q=rot(turn)*p;
    float warpPhase=49.0*q.x+5.8*sin(3.2*q.y+1.0*sin(t))+2.6*sin(3.4*q.x+1.8*q.y);
    float weftPhase=49.7*(q.x*0.979+q.y*0.203)-4.0*sin(3.05*q.y-0.55*sin(t+0.7))+2.3*sin(3.4*q.x+1.8*q.y+0.3);
    float biasPhase=46.0*(0.72*q.x-0.694*q.y)+3.6*sin(2.5*q.x+2.8*q.y-0.55*sin(t+1.2));
    float radialPhase=40.0*r+2.8*rose*smoothstep(0.04,0.20,r)+1.1*sin(6.0*r-t);
    float a=loomThread(warpPhase,0.070),b=loomThread(weftPhase,0.070),c=loomThread(biasPhase,0.047),d=loomThread(radialPhase,0.041);
    float beatAB=0.5+0.5*cos(2.0*(warpPhase-weftPhase));
    float beatBC=0.5+0.5*cos(2.0*(weftPhase-biasPhase));
    float disk=1.0-smoothstep(0.84,0.98,r);
    float focal=0.035+0.965*disk;
    float petals=0.5+0.5*rose;
    float petalR=0.53+0.19*rose;
    float petalBand=exp(-((r-petalR)*4.7)*((r-petalR)*4.7));
    float annulus=smoothstep(0.14,0.32,r)*(1.0-smoothstep(0.74,0.86,r));
    float silk=0.28+0.72*petalBand;
    float envelope=0.5+0.5*cos(warpPhase-weftPhase);
    float sweep=0.5+0.5*cos(7.0*r-t+2.0*rose);
    // Phase parity swaps the upper filament at successive crossings.
    float over=0.5+0.5*cos(warpPhase)*cos(weftPhase);
    float relief=0.70+0.30*cos(2.0*radialPhase);
    float stitch=loomThread(70.0*r+3.0*rose,0.075);
    float border=smoothstep(0.77,0.81,r)*(1.0-smoothstep(0.85,0.88,r));
    vec3 ink=vec3(0.0015,0.003,0.008);
    ink+=disk*vec3(0.006,0.014,0.024)*(0.4+0.6*petalBand);
    ink+=focal*(a*(1.0-0.55*b*(1.0-over))*mix(vec3(0.014,0.065,0.12),vec3(0.025,0.64,0.72),silk*envelope)*relief+b*(1.0-0.55*a*over)*mix(vec3(0.14,0.016,0.06),vec3(0.78,0.08,0.23),silk*(1.0-envelope))*relief+c*vec3(0.045,0.085,0.22)*silk);
    ink+=a*b*vec3(1.45,0.68,0.19)*focal*(0.25+0.75*petalBand);
    ink+=d*mix(vec3(0.04,0.09,0.15),vec3(0.69,0.29,0.065),petals)*disk*(0.2+0.8*annulus);
    ink+=beatAB*beatAB*vec3(0.008,0.10,0.12)*focal*silk;
    ink+=beatBC*beatBC*vec3(0.043,0.008,0.048)*focal*silk;
    ink+=petalBand*annulus*mix(vec3(0.025,0.010,0.030),vec3(0.013,0.11,0.13),envelope)*(0.35+0.65*sweep);
    ink+=border*stitch*vec3(0.50,0.24,0.06)*(0.5+0.5*petals);
    ink+=loomRim(r,0.86,0.006)*vec3(0.95,0.45,0.10)*(0.55+0.45*petals);
    ink+=loomRim(r,0.89,0.002)*vec3(0.23,0.095,0.03);
    ink+=loomRim(r,0.81,0.0025)*vec3(0.22,0.12,0.055);
    ink+=loomRim(r,0.17,0.005)*vec3(0.08,0.40,0.46);
    ink+=loomRim(r,0.20,0.0025)*vec3(0.40,0.17,0.04);
    ink*=0.64+0.36*exp(-0.40*r2);
    color=vec4(tone(ink),1.0);
}
