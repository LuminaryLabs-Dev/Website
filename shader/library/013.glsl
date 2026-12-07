float scene(vec3 p){p.z=mod(p.z+3.,6.)-3.;p.x=abs(p.x)-1.6;float stepZ=floor((p.z+3.)*2.)*.5-2.75;float stairs=sdBox(vec3(p.x,p.y-stepZ*.32,p.z-stepZ),vec3(.75,.12,.26));float pillar=sdBox(vec3(abs(p.x)-.9,p.y,p.z),vec3(.15,2.5,.16));return min(stairs,pillar);}
vec3 surfaceColor(vec3 p,vec3 n,vec3 v){return studio(vec3(.55,.58,.53)*(.65+.55*fb3(p*9.)),.48,.35,n,v);}
void mainImage(out vec4 color,in vec2 px){vec3 ro=vec3(0,1.,-2.7+uTime*.18),rd=camera(ro,vec3(0,.1,3.+uTime*.18),uvp(px),1.9);color=vec4(tone(traceScene(ro,rd,sky(rd)*.4)),1.);}
