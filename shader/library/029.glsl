float scene(vec3 p){float bound=length(p)-1.25;float scale=1.;for(int i=0;i<6;i++){p=mod(p+1.,2.)-1.;float k=1.38/max(dot(p,p),.18);p*=k;scale*=k;}return max(bound,(length(p)-.73)/max(scale,.001));}
vec3 surfaceColor(vec3 p,vec3 n,vec3 v){return studio(.15+.52*pal(length(p)*.8+p.y*.15+0.44999999999999996),.35,.36,n,v);}
void mainImage(out vec4 color,in vec2 px){vec3 ro=vec3(3.1*cos(uTime*.09),1.25,3.1*sin(uTime*.09)),rd=camera(ro,vec3(0),uvp(px),2.1);color=vec4(tone(traceScene(ro,rd,vec3(.008,.014,.035))),1.);}
