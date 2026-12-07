float density(vec3 p){float d=fb3(p*2.2+vec3(0,0,uTime*.08));return max(0.,d-.29)*exp(-dot(p,p)*.24)*2.7;}
vec3 emission(vec3 p,float d){return mix(vec3(.16,.045,.5),vec3(1.5,.39,.12),sat(p.y*.4+.5))+pow(sat(d),3.)*vec3(1.5,1.3,1.);}
void mainImage(out vec4 color,in vec2 px){vec2 q=uvp(px);vec3 ro=vec3(0,0,-2.6),rd=normalize(vec3(q,1.65));vec3 bg=vec3(.005,.009,.026)+star(q*63.)*.28;color=vec4(tone(integrateVolume(ro,rd,bg)),1.);}
