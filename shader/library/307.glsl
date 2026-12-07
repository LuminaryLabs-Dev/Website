vec2 phmul(vec2 a,vec2 b){return vec2(a.x*b.x-a.y*b.y,a.x*b.y+a.y*b.x);}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel)*1.42;p=rot(.07*sin(uTime*.14))*p;vec2 z=p,old=vec2(0);vec2 k=vec2(.48+.045*sin(uTime*.21),.035*cos(uTime*.17));float trap=2.,iter=0.,stripe=0.;int limit=uQuality>.5?80:56;
 for(int i=0;i<80;i++){if(i>=limit)break;vec2 next=phmul(z,z)+k-.51*old;old=z;z=next;trap=min(trap,abs(length(z)-.38));stripe=.78*stripe+.22*(.5+.5*cos(3.*atan(z.y,z.x+1e-7)));iter=float(i);if(dot(z,z)>64.)break;}
 float edge=exp(-trap*55.);float f=iter/float(limit);float escape=iter+1.-log2(max(1.,log2(max(length(z),1.01))));float glow=exp(-trap*15.);vec3 c=mix(vec3(.028,.014,.065),vec3(.025,.25,.36),pow(f,.65));c+=edge*vec3(.96,.40,.08)*(.22+.65*f);c+=vec3(.05,.15,.20)*glow*stripe*f; c+=vec3(.12,.035,.13)*(.5+.5*cos(escape*.68))*f; c+=vec3(.01,.012,.028)*exp(-dot(p,p)*.5); color=vec4(clamp(c,0.,1.),1.);
}
