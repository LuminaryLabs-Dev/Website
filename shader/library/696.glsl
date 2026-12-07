// Electrophoretic Ink Mosaic — illustrative pixel migration, not a physical simulation.
#define REV 3
float epArt(vec2 p,float t){float a=atan(p.y,p.x+1e-6);float r=length(p);float spiral=sin(9.*a-17.*r+t*.7+1.6*sin(3.*a));float petal=sin(5.*a+t*.28)*.13+.55;return max(1.-smoothstep(.0,.08,abs(r-petal)),smoothstep(.15,.4,spiral)*(1.-smoothstep(.58,.68,r)));}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float t=uTime*.55;vec2 g=p*19.;vec2 cell=floor(g),f=fract(g)-.5;vec2 center=(cell+.5)/19.;float a=epArt(center,t),b=epArt(center,t-1.1);float wave=fract(t*.34-center.x*.28+center.y*.11);float progress=smoothstep(.12,.70,wave);float state=mix(b,a,progress);float radius=length(f);float capsule=1.-smoothstep(.43,.48,radius);float density=smoothstep(state-.12,state+.12,h2(cell+floor(f*8.)*.17));vec3 ink=mix(vec3(.008,.017,.022),vec3(.85,.83,.72),density);
 vec3 c=mix(vec3(.10,.11,.105),ink,capsule);if(REV>=2){float sheen=.63+.37*sqrt(max(0.,1.-pow(radius/.48,2.)));c*=sheen;c+=vec3(.18,.15,.09)*exp(-abs(radius-.435)*55.);float gold=step(.78,a)*step(.80,h2(cell));c=mix(c,c*vec3(1.5,.93,.32),gold*.8);}
 if(REV>=3){float edge=max(abs(p.x)*.85,abs(p.y));float mask=1.-smoothstep(.87,.9,edge);c=mix(vec3(.014,.02,.023)+vec3(.013,.017,.019)*exp(-dot(p,p)),c,mask);c+=vec3(.10,.12,.11)*exp(-abs(edge-.92)*90.);float glare=exp(-pow(abs(p.y+p.x*.34-.3)*5.,2.));c+=mask*glare*.025;float trim=exp(-abs(edge-.95)*180.);c+=trim*vec3(.12,.10,.065);}
 color=vec4(tone(c),1.);
}
