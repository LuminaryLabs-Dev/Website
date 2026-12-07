// Analytic wave gradients, wavelength-dependent displacement and filtered ridges.
vec2 pcGradient(vec2 p,float t){
    vec3 a=vec3(dot(p,vec2(5.,2.))+t,6.*p.y-1.3*t,dot(p,vec2(7.,-3.))+.7*t);
    return .12*cos(a.x)*vec2(5.,2.)-.1*sin(a.y)*vec2(0.,6.)+.055*cos(a.z)*vec2(7.,-3.);
}
float pcRidge(vec2 q,float t,float width){
    float a=q.x*5.4+sin(q.y*3.1+t),b=q.y*5.2+sin(q.x*2.9-t);
    float v=sin(a)+cos(b);
    float w=max(width,.65*fwidth(v));
    return exp(-abs(v)/w);
}
vec3 pcSpectrum(vec2 p,float t,float scale,float width){
    vec2 g=pcGradient(p,t);
    return vec3(pcRidge(p+g*(scale-.016),t,width),pcRidge(p+g*scale,t,width),pcRidge(p+g*(scale+.016),t,width));
}
// Local ray-map compression (a bounded, optical approximation, not a ray trace).
float pcCompression(vec2 p,float t,float k){
    vec3 a=vec3(dot(p,vec2(5.,2.))+t,6.*p.y-1.3*t,dot(p,vec2(7.,-3.))+.7*t);
    vec2 d=vec2(5.,2.),e=vec2(0.,6.),f=vec2(7.,-3.);
    mat2 H=-.12*sin(a.x)*outerProduct(d,d)-.1*cos(a.y)*outerProduct(e,e)-.055*sin(a.z)*outerProduct(f,f);
    float j=abs(determinant(mat2(1.)+k*H));
    return 1./(1.+.28*j);
}
void mainImage(out vec4 color,in vec2 px){
    vec2 p=uvp(px);float t=uTime*.28;
    // Continuous low-frequency drift shared by both depths; no time resets.
    vec2 drift=vec2(.09*sin(t*.31),.065*cos(t*.27));
    vec2 water=p+drift+.045*vec2(sin(p.y*3.2-t*.65),sin(p.x*2.8+t*.52));
    float depth=.25+.32*length(p)+.13*sin(p.y*1.5+p.x*.65);
    float key=exp(-.45*dot(p-vec2(-.18,.23),p-vec2(-.18,.23)));
    vec3 c=vec3(.004,.021,.047)*(1.+.7*fb(p*5.))+key*vec3(.005,.017,.021);
    float width=mix(.085,.060,clamp(uQuality,0.,1.));
    vec3 a=pcSpectrum(water,t,.205,width);
    vec2 deeper=rot(.18)*water*1.64+vec2(2.3,.7);
    vec3 b=pcSpectrum(deeper,-t*.72,.13,.115);
    float focus=pcCompression(water,t,.205);
    c+=a*vec3(.64,1.22,1.48)*(.63+.72*focus)*(.7+.55*key);
    c+=b*vec3(.035,.15,.25)*exp(-depth*.55);
    // Broad focal envelope and a fine correlated glint field, subordinate to the primary network.
    float shimmer=.78+.22*sin(dot(water,vec2(7.1,-4.5))+t*.88);
    float glint=pcRidge(rot(-.27)*water*2.4+vec2(.8,1.4),t*.61,.13);
    c+=glint*vec3(.018,.072,.11)*(.3+.7*key)*(1.-.65*max(a.r,max(a.g,a.b)));
    c+=pow(a,vec3(3.))*vec3(.80,1.05,.92)*focus*shimmer;
    c*=exp(-depth*vec3(.60,.32,.22));
    color=vec4(tone(c),1.);
}
