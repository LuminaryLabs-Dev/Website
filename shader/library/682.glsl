// Ternary Valuation Lace — nested base-three rosettes at exact lattice scales.
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float t=uTime*.32,aa=2./min(uResolution.x,uResolution.y);vec2 q=rot(.12*sin(t))*p;
 vec3 c=vec3(.036,.018,.062)*(1.+.4*exp(-dot(p,p)));float vign=exp(-.23*dot(p,p));
 for(int i=0;i<4;i++){float k=float(i),f=pow(3.,k)*.72;vec2 cell=fract(q*f+.5)-.5;float a=atan(cell.y,cell.x+1e-8);float radius=length(cell);float petal=.27+.075*cos(8.*a+t*.55+k*.4);float d=abs(radius-petal)/f;float width=(.012+.009*(1.-k/4.))/f;float m=(1.-smoothstep(width,width+aa,d))*smoothstep(4.,9.,min(uResolution.x,uResolution.y)/f/6.);vec3 hue=mix(vec3(.22,.58,.58),vec3(.93,.67,.30),.5+.5*sin(t+k*1.5));c=mix(c,hue,m*(1.-k*.13));float knot=length(cell)/f;c=mix(c,vec3(.95,.78,.42),(1.-smoothstep(.025/f,.025/f+aa,knot))*(1.-k*.13));}
 float border=abs(max(abs(q.x),abs(q.y))-.92);float inner=1.-smoothstep(.91,.93,max(abs(q.x),abs(q.y)));c=mix(vec3(.026,.017,.044),c,inner);c=mix(c,vec3(.76,.52,.27),exp(-border*180.)*.8);float innerBorder=abs(max(abs(q.x),abs(q.y))-.895);c+=vec3(.15,.09,.025)*exp(-innerBorder*160.);c+=.018*noise2(pixel*.7);color=vec4(clamp(c*vign,0.,1.),1.);
}
