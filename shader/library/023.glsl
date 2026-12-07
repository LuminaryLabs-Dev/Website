float density(vec3 p){float a=atan(p.y,p.x),r=length(p.xy);float arcs=exp(-abs(r-(1.0+.25*sin(a*3.+uTime*.22)))*15.);return arcs*exp(-p.z*p.z*4.)*(.4+fb3(p*7.))*2.4;}
vec3 emission(vec3 p,float d){return vec3(2.1,.45,.04)+vec3(.9,.22,.06)*fb3(p*8.);}
void mainImage(out vec4 color,in vec2 px){vec2 q=uvp(px);vec3 ro=vec3(0,0,-2.6),rd=normalize(vec3(q,1.65));vec3 bg=vec3(.005,.009,.026)+star(q*63.)*.28;color=vec4(tone(integrateVolume(ro,rd,bg)),1.);}
