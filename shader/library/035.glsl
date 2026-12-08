// Beneath the Surface — spectral caustics, rising silt and broken sunlight in deep water.
vec2 bsSlope(vec2 p,float t){
    vec2 k1=vec2(3.6,1.7),k2=vec2(-1.8,4.1),k3=vec2(5.3,-3.2),k4=vec2(8.2,2.7);
    return .073*k1*cos(dot(k1,p)+t*.72)
         +.056*k2*cos(dot(k2,p)-t*.59)
         +.022*k3*cos(dot(k3,p)+t*.38)
         +.014*k4*cos(dot(k4,p)-t*.31);
}
mat2 bsHessian(vec2 p,float t){
    vec2 k1=vec2(3.6,1.7),k2=vec2(-1.8,4.1),k3=vec2(5.3,-3.2),k4=vec2(8.2,2.7);
    return -.073*sin(dot(k1,p)+t*.72)*outerProduct(k1,k1)
           -.056*sin(dot(k2,p)-t*.59)*outerProduct(k2,k2)
           -.022*sin(dot(k3,p)+t*.38)*outerProduct(k3,k3)
           -.014*sin(dot(k4,p)-t*.31)*outerProduct(k4,k4);
}
vec2 bsRefractedMap(vec2 p,vec2 slope){
    vec3 n=normalize(vec3(-slope,1.));
    vec3 ray=refract(normalize(vec3(.13,-.19,-1.)),n,.7502);
    return p+ray.xy*.88;
}
float bsCaustic(vec2 p,vec2 slope,float t){
    vec2 q=bsRefractedMap(p,slope);
    float a=sin(8.9*q.x+1.25*sin(3.8*q.y+t*.34));
    float b=cos(9.3*q.y+1.10*sin(4.2*q.x-t*.28));
    float f=a+b+.18*sin(dot(q,vec2(3.2,-4.9))+t*.21);
    float width=max(.014,.72*fwidth(f));
    float core=exp(-abs(f)/(width+.014));
    float halo=exp(-abs(f)/(.12+width));
    return .86*core+.14*halo;
}
float bsFocus(mat2 hessian){
    float jacobian=determinant(mat2(1.)+.88*hessian);
    return clamp(1./(.16+abs(jacobian)),0.,2.4);
}
float bsBeamField(vec2 p,float y,float t){
    float d=1.-y,width=.046+.082*d;
    float a=exp(-pow((p.x+.66+.18*d+.045*sin(t*.16+d*1.8))/width,2.));
    float b=exp(-pow((p.x-.24+.34*d+.035*sin(t*.13+d*2.1+1.1))/(width*1.3),2.));
    return (a*.92+b*.66)*(.88+.12*cos(6.4*p.x+2.8*d+t*.18));
}
float bsSuspendedParticles(vec2 uv,float t){
    float cell=floor(uv.x*27.);
    float seed=h2(vec2(cell,17.3));
    float y=fract(seed+t*.026);
    vec2 d=vec2((fract(uv.x*27.)-.5)*1.3,(uv.y-y)*15.);
    float d2=dot(d,d);
    return exp(-d2*720.)*.62+exp(-d2*150.)*.10;
}
void mainImage(out vec4 color,in vec2 px){
    vec2 uv=px/uResolution,p=uvp(px);
    float t=uTime*.34;
    float floorY=.285+.022*sin(p.x*2.15+t*.15)+.010*sin(p.x*5.4-t*.11);
    float floorMask=1.-smoothstep(floorY-.018,floorY+.026,uv.y);
    float depth=.48+3.55*pow(1.-uv.y,1.22);
    vec2 floorP=vec2(p.x*(.70+1.18*(1.-uv.y)),(floorY-uv.y)/(.17+uv.y)*.72);
    vec2 slope=bsSlope(floorP,t);
    mat2 hessian=bsHessian(floorP,t);
    float caustic=bsCaustic(floorP,slope,t);
    float focus=bsFocus(hessian);
    float causticEnergy=caustic*(.50+.62*focus);
    float beams=bsBeamField(p,uv.y,t);
    float surfaceHeight=.925+.012*sin(p.x*3.3+t*.22);
    float surfaceD=uv.y-surfaceHeight;
    float surfaceLine=exp(-surfaceD*surfaceD*2250.);
    float surfaceGlint=surfaceLine*(.26+.74*pow(.5+.5*cos(14.*p.x+t*.27),6.));
    vec2 sunP=vec2(p.x+.64,(uv.y-.936)*2.8);
    float sunWindow=exp(-dot(sunP,sunP)*5.2);
    float hazeNoise=.5+.5*sin(p.x*1.8+t*.035)*cos(uv.y*3.2-t*.025);
    float particles=bsSuspendedParticles(uv,t);
    float grain=.5+.5*sin(floorP.x*2.3+floorP.y*1.1+t*.018);
    vec3 trans=exp(-vec3(.76,.30,.155)*depth);
    vec3 deep=mix(vec3(.002,.013,.032),vec3(.009,.068,.092),smoothstep(.10,.98,uv.y));
    vec3 scatter=vec3(.017,.135,.17)*(1.-trans)*(.58+.12*(hazeNoise-.5));
    vec3 shaft=vec3(.17,.64,.73)*beams*exp(-.42*depth);
    vec3 shaftCore=vec3(.21,.72,.77)*pow(clamp(beams,0.,1.),2.)*exp(-.56*depth);
    vec3 sand=vec3(.052,.091,.078)+vec3(.035,.027,.014)*(grain-.5);
    vec3 causticLight=vec3(.44,.94,.84)*causticEnergy+vec3(.17,.25,.17)*caustic*focus*.18;
    vec3 seabed=trans*sand+trans*causticLight*1.42;
    vec3 surface=vec3(.025,.14,.18)*surfaceLine+vec3(.18,.52,.57)*surfaceGlint+vec3(.20,.55,.62)*sunWindow;
    vec3 water=deep+scatter+shaft+shaftCore+vec3(.24,.62,.67)*particles*exp(-.32*depth);
    color=vec4(tone(water+surface+floorMask*seabed),1.);
}
