// Dini surface: projected parametric mesh lines, not a solid raymarch.
#define REV 3
vec3 dini(float u,float v){return vec3(.52*cos(u)*sin(v),.52*sin(u)*sin(v),.52*(cos(v)+log(tan(v*.5)))+.078*u);}
vec2 proj(vec3 v,float a){v.z-=.30;v.xy=rot(a)*v.xy;v.yz=rot(-.7)*v.yz;return 1.38*v.xy/(1.3-.25*v.z);}
void mainImage(out vec4 color,in vec2 pixel){vec2 p=uvp(pixel);float a=uTime*.22;float d=10.,g=10.;if(length(p)<1.15)for(int i=0;i<12;i++){float u=float(i)*1.065;for(int j=0;j<8;j++){float v=.20+float(j)*.16;vec2 x=proj(dini(u,v),a);d=min(d,seg(p,x,proj(dini(u+1.065,v),a)));g=min(g,seg(p,x,proj(dini(u,v+.16),a)));}}vec3 c=vec3(.014,.024,.05)+vec3(.04,.21,.28)*exp(-d*65.)+vec3(.58,.28,.09)*exp(-g*150.);c+=vec3(.12,.8,.96)*(1.-smoothstep(.003,.006,d));
#if REV >= 2
c+=vec3(.07,.16,.22)*exp(-dot(p,p)*3.);float r=length(p);c+=vec3(.025,.06,.075)*exp(-abs(r-.82)*135.);
#endif
#if REV >= 3
c+=vec3(.35,.12,.035)*(1.-smoothstep(.002,.004,g));c*=.6+.4*exp(-dot(p,p)*.4);
#endif
color=vec4(tone(c),1.);}
