float density(vec3 p){vec3 q=p;q.x+=.16*sin(p.y*4.-uTime*1.7);q.z+=.12*cos(p.y*5.-uTime);float r=length(q.xz);float w=max(.12,.7-.28*(p.y+1.));return max(0.,1.-r/w)*smoothstep(-1.3,-.7,p.y)*(1.-smoothstep(.6,1.35,p.y))*fb3(q*4.-vec3(0,uTime*.9,0))*5.;}
vec3 emission(vec3 p,float d){return mix(vec3(.07,.4,2.4),vec3(2.4,.38,.025),sat((p.y+1.)*.65));}
void mainImage(out vec4 color,in vec2 px){vec2 q=uvp(px);vec3 ro=vec3(0,0,-2.6),rd=normalize(vec3(q,1.65));vec3 bg=vec3(.005,.009,.026)+star(q*63.)*.28;color=vec4(tone(integrateVolume(ro,rd,bg)),1.);}
