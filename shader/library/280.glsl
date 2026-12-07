// Solar sail: illustrative continuous folded membrane, not flight simulation.
#define REV 3
void mainImage(out vec4 color,in vec2 pixel){vec2 p=uvp(pixel);float t=uTime*.3;vec3 c=vec3(.009,.015,.038)+vec3(.025,.044,.083)*fb(p*3.);c+=vec3(.45,.61,.81)*star(p*31.);float planet=length(p-vec2(-.66,-.67));float disk=1.-smoothstep(.59,.60,planet);c=mix(c,vec3(.018,.07,.16)+vec3(.10,.32,.38)*fb(p*12.),disk);c+=vec3(.12,.32,.64)*exp(-abs(planet-.60)*46.);vec2 q=rot(.35*sin(t))*p;float spread=.71+.16*sin(t*.7);q.x/=spread;q.y/=.79;float edge=abs(q.x)+abs(q.y);float mask=1.-smoothstep(.99,1.01,edge);float fold=sin((abs(q.x)-abs(q.y))*18.+t*2.);float panel=.45+.4*fold;vec3 foil=mix(vec3(.13,.22,.36),vec3(.87,.91,.97),panel);foil+=vec3(.24,.19,.10)*pow(sat(fold),7.);float seam=min(abs(q.x),abs(q.y));foil=mix(foil,vec3(.1,.15,.2),1.-smoothstep(.008,.018,seam));c=mix(c,foil,mask);
#if REV >= 2
float rib=abs(fract(edge*8.)-.5);c=mix(c,vec3(.24,.31,.38),mask*(1.-smoothstep(.025,.07,rib))*.4);c+=vec3(.72,.48,.22)*exp(-abs(edge-1.)*100.);
#endif
#if REV >= 3
float core=length(q);c=mix(c,vec3(.05,.08,.12),1.-smoothstep(.085,.095,core));c+=vec3(.8,.64,.32)*exp(-abs(core-.085)*100.);c*=.65+.35*exp(-dot(p,p)*.35);
#endif
color=vec4(tone(c),1.);}
