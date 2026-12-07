float scene(vec3 p){vec3 q=p;q.z=mod(q.z+3.,6.)-3.;float gy=abs(dot(sin(q*2.3),cos(q.zxy*2.3)))-.27;float shell=abs(length(q.xy)-2.25)-.72;return max(gy*.25,shell);}
vec3 surfaceColor(vec3 p,vec3 n,vec3 v){return studio(vec3(.44,.30,.16)*(.65+.55*fb3(p*9.)),.48,.35,n,v);}
void mainImage(out vec4 color,in vec2 px){vec3 ro=vec3(0,0,-2.+uTime*.22),rd=camera(ro,vec3(0,.1,4.+uTime*.22),uvp(px),1.9);color=vec4(tone(traceScene(ro,rd,sky(rd)*.4)),1.);}
