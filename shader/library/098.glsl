// Quasicrystal Lantern — a tenfold faceted shell illuminated by golden-ratio wave interference.
const float PHI=1.61803398875;
float bandCos(float c,float width){
    float d=sqrt(max(0.0,1.0-c));
    float aa=max(fwidth(d),0.0012);
    return 1.0-smoothstep(width-aa,width+aa,d);
}
float softRim(float d,float width,float aa){
    return 1.0-smoothstep(width-aa,width+aa,abs(d));
}
void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=uvp(pixel);
    float t=uTime;
    float r=length(p);
    float theta=atan(p.y,p.x);

    // A true decagonal outline keeps the lantern architectural rather than floral.
    float sector=6.28318530718/10.0;
    float localAngle=mod(theta-1.57079632679+0.5*sector+PI,sector)-0.5*sector;
    float apothem=0.745+0.0035*sin(t*0.20);
    float shell=apothem/max(cos(localAngle),0.90);
    float innerApothem=0.652+0.0025*sin(t*0.20+0.4);
    float innerShell=innerApothem/max(cos(localAngle),0.90);
    float aa=max(fwidth(r),0.0015);
    float body=1.0-smoothstep(shell-aa,shell+aa,r);
    float innerBody=1.0-smoothstep(innerShell-aa,innerShell+aa,r);
    float outerRim=softRim(r-shell,0.0045,aa);
    float innerRim=softRim(r-innerShell,0.0035,aa);

    // The incommensurate wave field turns inside a stable ten-sided metal frame.
    vec2 lattice=rot(0.045*t)*p;
    lattice*=1.0+0.008*sin(0.58*t);
    float waveA=0.0,waveB=0.0,linesA=0.0,linesB=0.0;
    for(int i=0;i<5;i++){
        float a=PI*float(i)/5.0;
        vec2 n=vec2(cos(a),sin(a));
        float phase=17.0*dot(lattice,n)+0.56*sin(0.62*t+float(i)*1.256637);
        float fine=PHI*phase;
        float baseWave=cos(phase);
        float fineWave=cos(fine);
        waveA+=baseWave;
        waveB+=fineWave;
        linesA+=bandCos(baseWave,0.047);
        linesB+=bandCos(fineWave,0.039);
    }
    float field=waveA+0.32*waveB;
    float facet=0.5+0.5*cos(1.22*field+0.24*waveB);
    float contours=1.0-smoothstep(0.035,0.13,abs(sin(1.38*field)));
    float intersections=sat((linesA-1.05)*0.50)*sat((linesB-0.95)*0.55);

    // Ten narrow struts, a double gallery ring and a connected crown define the lantern.
    float ribDistance=abs(sin(5.0*theta))*r;
    float ribs=(1.0-smoothstep(0.005-aa,0.005+aa,ribDistance))*body*smoothstep(0.12,0.22,r);
    float ringA=softRim(r-0.245-0.012*cos(10.0*theta),0.0032,aa);
    float ringB=softRim(r-0.475+0.014*cos(10.0*theta+0.3),0.0028,aa);
    float ringC=softRim(r-0.585-0.010*cos(10.0*theta-0.2),0.0025,aa);
    float topY=apothem+0.006;
    float bottomY=-apothem-0.006;
    float topCap=softRim(p.y-topY,0.0055,aa)*(1.0-smoothstep(0.20,0.245,abs(p.x)));
    float bottomCap=softRim(p.y-bottomY,0.0055,aa)*(1.0-smoothstep(0.20,0.245,abs(p.x)));
    float handleY=apothem+0.105;
    float handle=softRim(length(vec2(p.x,p.y-handleY))-0.064,0.0045,aa)*step(handleY,p.y);
    float handleLegL=softRim(seg(p,vec2(-0.034,topY),vec2(-0.034,handleY-0.058)),0.0038,aa);
    float handleLegR=softRim(seg(p,vec2(0.034,topY),vec2(0.034,handleY-0.058)),0.0038,aa);
    float handleStem=softRim(p.y-(apothem+0.018),0.004,aa)*(1.0-smoothstep(0.012,0.022,abs(p.x)));
    float finial=softRim(length(vec2(p.x,p.y+apothem+0.055))-0.031,0.004,aa);
    float bottomStem=softRim(p.y-(-apothem-0.020),0.0035,aa)*(1.0-smoothstep(0.010,0.018,abs(p.x)));

    // Face normals give each glass panel a stable, directional studio response.
    float faceAngle=theta-localAngle;
    vec2 faceNormal=vec2(cos(faceAngle),sin(faceAngle));
    float faceLight=0.52+0.48*max(dot(faceNormal,normalize(vec2(-0.45,0.70))),0.0);
    float height=0.017*field+0.018*facet+0.008*cos(24.0*r+0.28*waveA);
    vec3 normal=normalize(vec3(-dFdx(height)*4.0,-dFdy(height)*4.0,1.0));
    vec3 lightDir=normalize(vec3(-0.48,0.62,0.62));
    float diffuse=0.40+0.60*max(dot(normal,lightDir),0.0);
    float specular=pow(max(dot(normal,normalize(lightDir+vec3(0.0,0.0,1.0))),0.0),26.0);

    float pulse=0.5+0.5*sin(0.78*t+0.25);
    float core=exp(-r*r*112.0);
    float coreHalo=exp(-r*r*14.0);
    float coreRing=softRim(r-(0.155+0.009*sin(0.50*t)),0.0035,aa);
    float movingFacet=0.5+0.5*cos(10.0*theta-0.62*t+0.35*field);
    float glint=pow(sat(0.5+0.5*cos(theta-0.42*t)),20.0)*outerRim;

    vec3 bg=vec3(0.0025,0.006,0.015)+vec3(0.004,0.014,0.024)*exp(-r*r*1.7);
    float aura=exp(-pow(max(r-shell,0.0)*13.0,2.0));
    bg+=aura*vec3(0.012,0.045,0.070);
    bg+=star(p*31.0)*vec3(0.012,0.035,0.050);

    vec3 glass=mix(vec3(0.004,0.018,0.043),vec3(0.026,0.19,0.23),smoothstep(-2.9,2.9,field));
    glass=mix(glass,vec3(0.075,0.18,0.25),facet*0.36);
    glass*=diffuse*faceLight*(0.82+0.18*innerBody)*(0.90+0.10*movingFacet);
    glass+=contours*vec3(0.022,0.12,0.16);
    glass+=linesA*vec3(0.018,0.105,0.16)+linesB*vec3(0.070,0.032,0.12);
    glass+=intersections*vec3(0.78,0.38,0.105);
    glass+=specular*vec3(0.38,0.60,0.72);
    glass+=coreHalo*vec3(0.035,0.15,0.21)*(0.72+0.28*pulse);
    glass+=movingFacet*vec3(0.008,0.025,0.038)*body;

    vec3 frame=vec3(0.0);
    frame+=ribs*vec3(0.34,0.20,0.095);
    frame+=innerRim*vec3(0.55,0.30,0.12);
    frame+=outerRim*vec3(1.05,0.59,0.23);
    frame+=(ringA*vec3(0.50,0.29,0.13)+ringB*vec3(0.34,0.20,0.095)+ringC*vec3(0.27,0.14,0.065))*body;
    frame+=(topCap+bottomCap+handle+handleLegL+handleLegR+handleStem+finial+bottomStem)*vec3(0.88,0.49,0.19);
    frame+=coreRing*vec3(0.20,0.70,0.76)*(0.55+0.45*pulse);
    frame+=core*vec3(0.82,0.62,0.30)*(0.72+0.28*pulse);
    frame+=glint*vec3(0.72,0.82,0.90);

    vec3 c=mix(bg,glass,body);
    c+=frame;
    c+=exp(-abs(r-shell)*17.0)*vec3(0.025,0.11,0.17);
    color=vec4(tone(c),1.0);
}
