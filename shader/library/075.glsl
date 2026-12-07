float loomLine(float phase,float thickness){
    float aa=max(fwidth(phase),0.0025);
    return 1.0-smoothstep(thickness-aa,thickness+aa,abs(sin(phase)));
}

void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=uvp(pixel);
    float t=uTime*0.125;
    float r2=dot(p,p);
    float r=sqrt(r2);

    vec2 z2=vec2(p.x*p.x-p.y*p.y,2.0*p.x*p.y)/max(r2,0.0001);
    vec2 z4=vec2(z2.x*z2.x-z2.y*z2.y,2.0*z2.x*z2.y);
    float c8=z4.x*z4.x-z4.y*z4.y;
    float s8=2.0*z4.x*z4.y;
    float harmonic=c8*cos(t*0.18)+s8*sin(t*0.18);

    float turn=0.15+0.055*sin(t*0.22);
    vec2 q=rot(turn)*p;
    float phaseA=q.x*29.0+0.92*sin(q.y*2.55-t*0.31);
    float phaseB=(q.x*0.982+q.y*0.19)*29.55+0.68*sin((q.x*0.17-q.y)*2.35+t*0.22);
    float phaseC=(q.x*0.82-q.y*0.57)*28.4+0.44*sin((q.x+q.y)*2.05-t*0.16);
    float radialPhase=r*27.2+0.58*harmonic;

    float warp=loomLine(phaseA,0.092);
    float weft=loomLine(phaseB,0.092);
    float bias=loomLine(phaseC,0.070);
    float radial=loomLine(radialPhase,0.070);
    float crossings=warp*weft;
    float knots=max(warp*bias,weft*bias);
    float beat=0.5+0.5*cos(phaseA-phaseB);
    float beatC=0.5+0.5*cos(phaseB-phaseC);

    float medallion=1.0-smoothstep(0.84,1.08,r);
    float edgeD=(r-0.86)*104.0;
    float edge=exp(-edgeD*edgeD);
    float innerD=(r-0.17)*48.0;
    float innerRim=exp(-innerD*innerD);
    float petal=0.5+0.5*harmonic;

    vec3 c=vec3(0.003,0.006,0.018);
    float textile=0.18+0.82*medallion;
    c+=warp*vec3(0.022,0.20,0.27)*textile;
    c+=weft*vec3(0.30,0.055,0.15)*textile;
    c+=bias*vec3(0.12,0.18,0.36)*textile;
    c+=crossings*vec3(0.62,0.43,0.23)*(0.30+0.70*medallion);
    c+=knots*vec3(0.075,0.30,0.33)*(0.22+0.78*medallion);
    c+=radial*vec3(0.25,0.17,0.075)*(0.20+0.80*medallion);
    c+=(beat*beat)*vec3(0.024,0.10,0.13)*(0.32+0.68*medallion);
    c+=(beatC*beatC*beatC)*vec3(0.085,0.028,0.09)*(0.22+0.78*medallion);
    c+=edge*vec3(0.30,0.18,0.085)*(0.58+0.42*petal);
    c+=innerRim*vec3(0.045,0.18,0.22);

    float falloff=exp(-0.08*r2);
    c*=0.84+0.16*falloff;
    c+=vec3(0.010,0.018,0.034)*exp(-r2*2.3);
    color=vec4(tone(c),1.0);
}
