// Intersecting plane and radial wavefronts focus light into spectral folds.
// The analytic Hessian supplies a bounded Jacobian-determinant focusing term.
vec2 pcGradient(vec2 p,float t){
    vec2 d0=vec2(.9191,.3939),d1=vec2(-.4472,.8944);
    vec2 d2=vec2(.7071,-.7071),d3=vec2(-.8944,-.4472);
    float a=dot(p,d0)*4.6+t*.56;
    float b=dot(p,d1)*6.1-t*.39+.7;
    float c=dot(p,d2)*8.3+t*.31+1.9;
    float d=dot(p,d3)*10.2-t*.23+3.1;
    vec2 g=.105*4.6*cos(a)*d0+.062*6.1*cos(b)*d1+
           .026*8.3*cos(c)*d2+.014*10.2*cos(d)*d3;
    vec2 v0=p-vec2(-.42,.25);float r0=sqrt(dot(v0,v0)+.0256);vec2 n0=v0/r0;
    float p0=r0*5.4-t*.46;
    g+=.022*5.4*cos(p0)*n0;
    vec2 v1=p-vec2(.58,-.34);float r1=sqrt(dot(v1,v1)+.0361);vec2 n1=v1/r1;
    float p1=r1*4.3+t*.31+1.3;
    g+=.014*4.3*cos(p1)*n1;
    return g;
}
mat2 pcHessian(vec2 p,float t){
    vec2 d0=vec2(.9191,.3939),d1=vec2(-.4472,.8944);
    vec2 d2=vec2(.7071,-.7071),d3=vec2(-.8944,-.4472);
    float a=dot(p,d0)*4.6+t*.56;
    float b=dot(p,d1)*6.1-t*.39+.7;
    float c=dot(p,d2)*8.3+t*.31+1.9;
    float d=dot(p,d3)*10.2-t*.23+3.1;
    mat2 H=-.105*4.6*4.6*sin(a)*outerProduct(d0,d0)
           -.062*6.1*6.1*sin(b)*outerProduct(d1,d1)
           -.026*8.3*8.3*sin(c)*outerProduct(d2,d2)
           -.014*10.2*10.2*sin(d)*outerProduct(d3,d3);
    vec2 v0=p-vec2(-.42,.25);float r0=sqrt(dot(v0,v0)+.0256);vec2 n0=v0/r0;
    float p0=r0*5.4-t*.46;
    H+=-.022*5.4*5.4*sin(p0)*outerProduct(n0,n0)
       +.022*5.4*cos(p0)/r0*(mat2(1.)-outerProduct(n0,n0));
    vec2 v1=p-vec2(.58,-.34);float r1=sqrt(dot(v1,v1)+.0361);vec2 n1=v1/r1;
    float p1=r1*4.3+t*.31+1.3;
    H+=-.014*4.3*4.3*sin(p1)*outerProduct(n1,n1)
       +.014*4.3*cos(p1)/r1*(mat2(1.)-outerProduct(n1,n1));
    return H;
}
float pcField(vec2 q,float t){
    float a=q.x*5.4+.78*sin(q.y*3.1+t*.14)+.18*sin(q.x*1.7+q.y*2.2);
    float b=q.y*5.7+.64*sin(q.x*2.7-t*.11)+.16*cos(q.x*2.1-q.y*1.4);
    return sin(a)+cos(b)+.24*sin((a-b)*.72+t*.12)+.11*sin(a*.62+b*.8);
}
float pcCaustic(vec2 p,float t,float k,vec2 g,mat2 H){
    vec2 q=p+k*g;
    float field=pcField(q,t);
    float quality=clamp(uQuality,0.,1.);
    float width=max(mix(.022,.016,quality),mix(1.45,1.20,quality)*fwidth(field));
    float line=exp(-abs(field)/width);
    float halo=exp(-abs(field)/(width*4.8));
    float detJ=determinant(mat2(1.)+k*H);
    float fold=exp(-2.35*abs(detJ));
    float knot=exp(-3.6*abs(detJ))*exp(-abs(field)/(width*1.65));
    return line*(.18+3.35*fold)+.105*halo+.78*knot;
}
void mainImage(out vec4 color,in vec2 px){
    vec2 p=uvp(px);float t=uTime*.30;
    vec2 drift=vec2(.034*sin(t*.21),.029*cos(t*.18));
    vec2 water=p+drift;
    vec2 g=pcGradient(water,t);mat2 H=pcHessian(water,t);
    float red=pcCaustic(water+vec2(-.030,.014),t,.102,g,H);
    float green=pcCaustic(water,t,.211,g,H);
    float blue=pcCaustic(water+vec2(.030,-.014),t,.318,g,H);
    float core=max(red,max(green,blue));
    vec2 focusUV=(p-vec2(-.22,.10))*vec2(.90,1.10);
    float pool=exp(-.72*dot(focusUV,focusUV));
    float scatter=exp(-.20*dot(focusUV,focusUV));
    float depth=clamp(.19+.28*length(p)+.08*sin(p.y*1.5+p.x*.7),.10,.98);
    vec3 c=vec3(.00035,.0015,.007);
    c+=vec3(.0018,.008,.019)*(.52+.48*fb(p*2.2+vec2(t*.022,-t*.016)));
    c+=vec3(.003,.014,.027)*scatter+vec3(.034,.145,.205)*pow(pool,1.18);
    // Wavelength-dependent map offsets create distinct red, green and blue caustic fringes.
    c+=red*vec3(.78,.14,.055)+green*vec3(.045,.66,.34)+blue*vec3(.095,.27,.92);
    c+=(red+green+blue)*vec3(.075,.12,.17)*(.22+.65*pool);
    c+=pow(core,2.2)*vec3(.72,.96,1.28)*(.48+1.05*pool);
    float warm=max(0.,red-.58*max(green,blue));
    float cool=max(0.,blue-.58*max(red,green));
    c+=warm*vec3(1.02,.34,.12)+cool*vec3(.10,.42,1.12);
    // A rotated, attenuated second optical depth adds a softer refracted layer.
    vec2 deeper=rot(.36)*water*1.5+vec2(1.62,-.86);
    vec2 gd=pcGradient(deeper,-t*.68);mat2 Hd=pcHessian(deeper,-t*.68);
    float deep=pcCaustic(deeper,-t*.68,.17,gd,Hd);
    c+=deep*vec3(.008,.044,.082)*exp(-depth*.82);
    vec2 microUV=rot(-.31)*water*2.25+vec2(.8,1.35);
    float microField=pcField(microUV,t*.72);
    float quality=clamp(uQuality,0.,1.);
    float microWidth=max(mix(.028,.020,quality),mix(1.45,1.25,quality)*fwidth(microField));
    float micro=exp(-abs(microField)/microWidth);
    c+=micro*vec3(.010,.055,.082)*mix(.55,1.,quality)*(1.-.72*core);
    float fold=exp(-2.35*abs(determinant(mat2(1.)+.211*H)));
    c+=fold*pow(core,1.3)*vec3(.085,.18,.24)*(.28+.92*pool);
    vec2 radial=water-vec2(-.42,.25);
    float radius=max(length(radial),.12);
    float radialAngle=atan(radial.y,radial.x+.0001);
    float ringPhase=radius*17.0-t*.46+.28*sin(radialAngle*3.0+t*.16);
    float ringWidth=max(mix(.072,.055,quality),1.2*fwidth(ringPhase));
    float rings=exp(-abs(sin(ringPhase))/ringWidth);
    c+=rings*vec3(.004,.024,.038)*(.25+.75*pool);
    c*=exp(-depth*vec3(.78,.52,.34));
    float vignette=1.-.34*smoothstep(.62,2.15,length(p));
    c*=vignette;
    color=vec4(tone(c),1.);
}
