float scene(vec3 p){vec4 z=vec4(p,0),c=vec4(-.52,.54+.06*sin(uTime*.17),.22,-.08);float dr=1.,r=0.;for(int i=0;i<11;i++){r=length(z);if(r>3.)break;dr=max(.0001,2.*r*dr);z=vec4(2.*z.w*z.xyz,z.w*z.w-dot(z.xyz,z.xyz))+c;}return max(.0004,.5*log(max(r,.0001))*r/dr);}
vec3 surfaceColor(vec3 p,vec3 n,vec3 v){return studio(.15+.52*pal(length(p)*.8+p.y*.15+0.15),.35,.36,n,v);}
void mainImage(out vec4 color,in vec2 px){vec3 ro=vec3(3.1*cos(uTime*.09),1.25,3.1*sin(uTime*.09)),rd=camera(ro,vec3(0),uvp(px),2.1);color=vec4(tone(traceScene(ro,rd,vec3(.008,.014,.035))),1.);}
