// Interference Laboratory — wavelength-dependent optical path differences.
float ilFringe(float phase){
    float w=fwidth(phase);
    return .5+.5*cos(phase)*exp(-w*w/24.);
}
vec3 ilSpectrum(float path,float t,float contrast){
    float a=ilFringe(42.*path/.67+t),b=ilFringe(42.*path/.60+t);
    float c=ilFringe(42.*path/.54+t),d=ilFringe(42.*path/.48+t),e=ilFringe(42.*path/.43+t);
    vec3 s=(a*a*vec3(1.,.06,.015)+b*b*vec3(.8,.36,.015)+c*c*vec3(.035,1.,.13)+d*d*vec3(.015,.45,1.)+e*e*vec3(.19,.035,1.))/vec3(2.04,1.905,2.16);
    return mix(vec3(.23),s,contrast);
}
void mainImage(out vec4 color,in vec2 px){
    vec2 p=uvp(px); float t=uTime*.32;
    float scan=sin(t*.47);
    p=rot(.045*sin(t*.37))*p;
    float a=.48+.045*sin(t*.6);
    vec2 l=p+vec2(a,0.),r=p-vec2(a,0.);
    float dl=sqrt(dot(l,l)+.018),dr=sqrt(dot(r,r)+.018);
    // Smooth differential phase plate; bounded modulation retains the two foci.
    float path=dr-dl+.075*sin(p.y*4.2+t)+.040*sin(3.*p.x-2.*p.y+t*.7)
        +.045*scan*p.y*exp(-.6*dot(p,p));
    float al=1./sqrt(.18+dl),ar=1./sqrt(.18+dr);
    float contrast=2.*al*ar/(al*al+ar*ar);
    vec3 s=ilSpectrum(path,t+.8*sin(t*.53),contrast);
    // Apodized illumination with a softly breathing central overlap.
    vec2 pp=p*vec2(.72,.83);
    float aperture=exp(-dot(pp,pp)*1.25);
    float overlap=exp(-.9*(dl+dr-1.0)*(dl+dr-1.0));
    vec3 c=vec3(.001,.003,.007)+3.1*s*s*s*(.06+.94*aperture)*(.62+.38*overlap);
    // Faint concentric wavefronts are a visual annotation, not extra sources.
    float rings=.5*(ilFringe(29.*dl-1.2*t)+ilFringe(29.*dr-1.2*t));
    float dark=1.-max(max(s.r,s.g),s.b);
    c+=vec3(.016,.045,.075)*rings*rings*dark*dark*aperture;
    float focus=exp(-35.*dot(l,l))+exp(-35.*dot(r,r));
    c+=vec3(.06,.09,.13)*focus*dark;
    color=vec4(tone(c),1.);
}
