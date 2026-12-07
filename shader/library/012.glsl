float scene(vec3 p){p.xy=rot(uTime*.22)*p.xy;float d=100.;for(int i=0;i<4;i++){float f=float(i),r=.48+f*.42;vec3 q=p;q.z-=f*.19-.3;float a=atan(q.y,q.x);float toot=.065*cos(a*(10.+f*8.));d=min(d,length(vec2(length(q.xy)-r-toot,q.z))-.10);}return min(d,sdBox(p,vec3(.24,.24,.65)));}
vec3 surfaceColor(vec3 p,vec3 n,vec3 v){return studio(vec3(.44,.47,.52)*(.65+.55*fb3(p*9.)),.48,.35,n,v);}
void mainImage(out vec4 color,in vec2 px){vec3 ro=vec3(0,1.,5.),rd=camera(ro,vec3(0,0,0),uvp(px),1.9);color=vec4(tone(traceScene(ro,rd,sky(rd)*.4)),1.);}
