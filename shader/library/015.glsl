float scene(vec3 p){p.xz=rot(uTime*.18)*p.xz;float a=sdTorus(p,vec2(.72,.24));float b=length(p-vec3(.55*sin(uTime*.3),.3,0))-.63;float k=.26+.20*sin(uTime*.6);float h=sat(.5+.5*(b-a)/k);return mix(b,a,h)-k*h*(1.-h);}
vec3 surfaceColor(vec3 p,vec3 n,vec3 v){return studio(vec3(.28,.48,.64)*(.65+.55*fb3(p*9.)),.48,.35,n,v);}
void mainImage(out vec4 color,in vec2 px){vec3 ro=vec3(1.9,1.4,4.),rd=camera(ro,vec3(0),uvp(px),1.9);color=vec4(tone(traceScene(ro,rd,sky(rd)*.4)),1.);}
