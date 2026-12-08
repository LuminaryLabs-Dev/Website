// Flowing chrome folds carry fine ripples across the surface.
float chromeHeight(vec2 p,float t){
    float radius2=dot(p,p);
    float eddy=.17*exp(-radius2*.54)*sin(t*.46+radius2*.20);
    vec2 q=rot(eddy)*p;
    q+=.095*vec2(sin(1.72*p.y+t*.76),cos(1.58*p.x-t*.64));
    float a=2.9*q.x+1.1*sin(2.15*q.y+t*.62);
    float b=3.5*q.y+1.2*sin(1.8*q.x-t*.54);
    float c=5.7*q.x-4.2*q.y+.7*sin(2.8*q.x+1.3*q.y+t*.42);
    vec2 center=q-vec2(.12,-.06);
    float r=sqrt(dot(center,center)+.018);
    float ring=sin(8.4*r-1.35*t+.42*sin(2.5*q.x-1.8*q.y+t*.24));
    return .21*sin(a)+.17*cos(b)+.065*sin(c)+.025*ring;
}
float chromeStrip(vec3 r,vec3 axis,float center,float width){
    float x=dot(r,axis)-center;
    return exp(-x*x/(width*width));
}
void mainImage(out vec4 color,in vec2 px){
    vec2 p=uvp(px);float t=uTime*.34;
    float h=chromeHeight(p,t);
    vec2 slope=vec2(dFdx(h),dFdy(h))*(.5*min(uResolution.x,uResolution.y));
    vec3 n=normalize(vec3(-slope*1.12,1.));
    vec3 v=normalize(vec3(-p*.082,1.));
    vec3 r=reflect(-v,n);
    float detail=clamp(uQuality,0.,1.);
    float rough=.047+.058*(.5+.5*sin(p.x*3.1+p.y*2.3+t*.72))+.016*clamp(length(slope)*.32,0.,1.)+.012*(1.-detail);
    float blur=rough*.34;
    float horizon=smoothstep(-.18,.46,dot(r,normalize(vec3(.18,.92,.34))));
    vec3 env=mix(vec3(.012,.018,.031),vec3(.50,.57,.65),horizon);
    float broad=chromeStrip(r,normalize(vec3(.8,.18,-.35)),.14,.105+blur);
    float tall=chromeStrip(r,normalize(vec3(-.25,.82,.52)),-.12,.074+blur);
    float warm=chromeStrip(r,normalize(vec3(.08,.98,.12)),-.70,.105+blur);
    float edge=chromeStrip(r,normalize(vec3(-.78,.22,.58)),.34,.038+blur*.65);
    float low=chromeStrip(r,normalize(vec3(.48,-.64,.60)),-.20,.15+blur);
    float dark=chromeStrip(r,normalize(vec3(.05,-.10,-.99)),-.02,.17+blur);
    env*=1.-.22*dark;
    env+=vec3(1.45,1.52,1.60)*broad*smoothstep(-.25,.72,r.y);
    env+=vec3(.54,.82,1.12)*tall;
    env+=vec3(.64,.46,.33)*warm;
    env+=vec3(.82,.94,1.08)*edge;
    env+=vec3(.18,.25,.34)*low;
    vec3 base=vec3(.83,.87,.94);
    vec3 key=normalize(vec3(-.55,.55,1.));
    vec3 c=env*fresnel(sat(dot(n,v)),base);
    c+=brdf(base,.985,rough,n,v,key,vec3(.82,.88,.98));
    c+=brdf(base,.985,rough,n,v,normalize(vec3(.72,.18,.68)),vec3(.24,.32,.45));
    float rim=pow(1.-sat(dot(n,v)),4.);
    c+=vec3(.045,.075,.12)*rim;
    float vignette=1.-.10*smoothstep(.72,1.92,length(p));
    c*=vignette;
    color=vec4(tone(c),1.);
}
