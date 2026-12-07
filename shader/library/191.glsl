// Uniform inviscid flow around an impermeable circular obstacle.
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float a=.36,r=max(length(p),.001),theta=atan(p.y,p.x+.000001);
 float psi=p.y*(1.-a*a/max(r*r,a*a));float phi=p.x*(1.+a*a/max(r*r,a*a));
 float q=psi*13.,aa=clamp(fwidth(q),.015,.35);float line=1.-smoothstep(.04,.04+aa,abs(fract(q+.5)-.5));
 float flow=.5+.5*cos(2.*PI*(phi*2.4-uTime*.73));float speed=length(vec2(1.-a*a/(r*r)*cos(2.*theta),-a*a/(r*r)*sin(2.*theta)));
 vec3 c=mix(vec3(.006,.018,.045),vec3(.025,.12,.17),sat(speed*.6));float grid=min(abs(fract(p.x*5.+.5)-.5),abs(fract(p.y*5.+.5)-.5));c+=.009*(1.-smoothstep(.01,.045,grid));c+=line*mix(vec3(.08,.55,.7),vec3(1.1,.65,.22),pow(flow,4.));
 float disk=1.-smoothstep(a-.004,a+.004,r);vec3 metal=vec3(.10,.12,.17)*(.28+.72*sat(dot(vec3(p/a,sqrt(max(0.,1.-dot(p,p)/(a*a)))),normalize(vec3(-.6,.8,1.)))));metal+=vec3(.55,.36,.14)*exp(-abs(r-a+.018)*90.);
 c=mix(c,metal,disk);c+=vec3(.3,.55,.6)*exp(-abs(r-a)*160.);color=vec4(tone(c),1.);
}
