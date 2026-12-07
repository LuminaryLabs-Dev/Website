float density(vec3 p){vec3 q=p*2.6+vec3(0,-uTime*.14,0);vec3 f=fract(q)-.5;float bell=exp(-abs(length(f.xy)-.22)*25.)*exp(-f.z*f.z*22.);return (bell*.7+max(0.,fb3(p*3.)-.52)*.35)*exp(-dot(p,p)*.12);}
vec3 emission(vec3 p,float d){return mix(vec3(.025,.35,.65),vec3(.16,1.3,.65),h3(floor(p*2.6)));}
void mainImage(out vec4 color,in vec2 px){vec2 q=uvp(px);vec3 ro=vec3(0,0,-2.6),rd=normalize(vec3(q,1.65));vec3 bg=vec3(.005,.009,.026)+star(q*63.)*.28;color=vec4(tone(integrateVolume(ro,rd,bg)),1.);}
