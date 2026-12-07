float density(vec3 p){return max(0.,fb3(p*1.8+vec3(uTime*.08,0,0))-.31)*exp(-pow(p.y*.75,2.))*3.7;}
vec3 emission(vec3 p,float d){return vec3(.17,.23,.39)+vec3(.9,1.05,1.4)*sat(1.-d)*sat(p.y*.4+.4)+vec3(.45,.6,1.1)*pow(.5+.5*sin(uTime*1.4),16.)*exp(-dot(p.xz,p.xz)*2.);}
void mainImage(out vec4 color,in vec2 px){vec2 q=uvp(px);vec3 ro=vec3(0,0,-2.6),rd=normalize(vec3(q,1.65));vec3 bg=vec3(.005,.009,.026)+star(q*63.)*.28;color=vec4(tone(integrateVolume(ro,rd,bg)),1.);}
