// A two-mirror corner returns parallel rays toward their source.
float rayGlow(vec2 p,vec2 a,vec2 b,float w){return exp(-pow(seg(p,a,b)/w,2.));}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);p.x*=max(1.,1.3*uResolution.y/uResolution.x);float t=uTime*.41;
 vec3 c=vec3(.015,.025,.04)+.04*exp(-dot(p,p));float grid=min(abs(fract(p.x*8.)-.5),abs(fract(p.y*8.)-.5));c+=vec3(.018,.025,.035)*(1.-smoothstep(.008,.04,grid));
 vec2 v=vec2(.64,0.),m1=vec2(-.1,.74),m2=vec2(-.1,-.74);float shell=min(seg(p,m1+vec2(.045,.045),v+vec2(.045,0)),seg(p,v+vec2(.045,0),m2+vec2(.045,-.045)));c+=vec3(.18,.25,.32)*(1.-smoothstep(.015,.023,shell));
 c+=rayGlow(p,m1,v,.018)*vec3(.55,.72,.85);c+=rayGlow(p,v,m2,.018)*vec3(.55,.72,.85);
 for(int i=0;i<4;i++){float a=.10+.13*float(i);vec2 start=vec2(-1.3,a),hit1=vec2(.64-a,a),hit2=vec2(.64-a,-a),end=vec2(-1.3,-a);float dash=.55+.45*sin(9.*(p.x-t));
 c+=rayGlow(p,start,hit1,.010)*vec3(.25,.85,1.)*dash;c+=rayGlow(p,hit1,hit2,.010)*vec3(.8,.85,.4);c+=rayGlow(p,hit2,end,.010)*vec3(1.,.48,.12)*(.55+.45*sin(9.*(p.x+t)));c+=.07*rayGlow(p,start,hit1,.036)*vec3(.25,.85,1.);c+=.07*rayGlow(p,hit2,end,.036)*vec3(1.,.48,.12);c+=vec3(.75,.85,.90)*exp(-dot(p-hit1,p-hit1)*16000.);c+=vec3(.95,.70,.35)*exp(-dot(p-hit2,p-hit2)*16000.);}
 float aperture=abs(p.x+1.30);c+=vec3(.09,.16,.21)*(1.-smoothstep(.008,.015,aperture))*step(abs(p.y),.63);color=vec4(clamp(c,0.,1.),1.);
}
