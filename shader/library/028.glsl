float scene(vec3 p){float scale=1.;p.xz=rot(uTime*.12)*p.xz;for(int i=0;i<6;i++){p=abs(p);if(p.x<p.y)p.xy=p.yx;if(p.x<p.z)p.xz=p.zx;p=p*1.85-vec3(.85,.62,.55);scale*=1.85;}return sdBox(p,vec3(.24))/scale;}
vec3 surfaceColor(vec3 p,vec3 n,vec3 v){return studio(.15+.52*pal(length(p)*.8+p.y*.15+0.3),.35,.36,n,v);}
void mainImage(out vec4 color,in vec2 px){vec3 ro=vec3(3.1*cos(uTime*.09),1.25,3.1*sin(uTime*.09)),rd=camera(ro,vec3(0),uvp(px),2.1);color=vec4(tone(traceScene(ro,rd,vec3(.008,.014,.035))),1.);}
