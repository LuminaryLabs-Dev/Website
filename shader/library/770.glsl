// Cholesteric Fingerprint — stylized chiral liquid-crystal microscopy.
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float t=uTime*.12;
 vec2 q=rot(.2)*p;float n=fb(q*1.65+vec2(t,-t*.3));
 float phase=38.*q.x+10.*sin(q.y*3.+t)+8.*n+3.*sin(q.x*4.-q.y*2.);float fold=atan(q.y+.25,q.x+.35+1e-6);phase+=2.*sin(fold*3.)*exp(-1.5*dot(q+vec2(.35,.25),q+vec2(.35,.25)));
 float wave=.5+.5*cos(phase);float aa=clamp(fwidth(phase),0.,3.);
 float line=smoothstep(.2,.7,wave);line=mix(line,.5,smoothstep(1.,3.,aa));
 float pitch=.5+.5*sin(q.y*4.+n*5.+t);vec3 c=mix(vec3(.05,.12,.22),mix(vec3(.07,.8,.62),vec3(.98,.48,.08),pitch),line);
 float rimx=(wave-.58)*8.;float rim=exp(-rimx*rimx);c+=rim*vec3(.09,.18,.16);c*=.94+.06*noise2(pixel*.3);float lens=exp(-.17*dot(p,p));c*=.56+.44*lens;c+=vec3(.025,.025,.055)*(1.-lens);color=vec4(c,1.);
}
