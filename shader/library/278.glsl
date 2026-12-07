// Wrought copper dendritic relief: procedural height field and studio BRDF.
#define REV 3
float dend(vec2 p){float v=0.;for(int j=0;j<5;j++){float a=float(j)*1.256637;vec2 q=rot(a)*p;float stem=abs(q.x+.06*sin(q.y*11.));float branches=abs(fract(q.y*5.+abs(q.x)*3.)-.5);float mask=smoothstep(-.05,.06,q.y)*(1.-smoothstep(.42,.78,q.y));float b=exp(-stem*46.)+.65*exp(-branches*22.)*exp(-abs(q.x)*9.);v=max(v,b*mask);}return v;}
float ht(vec2 p){return .048*dend(p)+.007*fb(p*21.)+.0015*noise2(p*85.);}
void mainImage(out vec4 color,in vec2 pixel){vec2 p=uvp(pixel);float r=length(p);vec2 q=rot(.15*sin(uTime*.22))*p;float e=.003;float h=ht(q);vec3 n=normalize(vec3((h-ht(q+vec2(e,0)))/e,(h-ht(q+vec2(0,e)))/e,1.));float d=dend(q);vec3 base=mix(vec3(.10,.33,.26),vec3(.85,.36,.12),smoothstep(.08,.6,d));float rough=mix(.55,.26,sat(d));vec3 c=studio(base,.78,rough,n,vec3(0,0,1));
#if REV >= 2
float rim=exp(-abs(r-.79)*100.);c+=vec3(.8,.34,.08)*rim;c*=.55+.45*exp(-r*r*.9);
#endif
#if REV >= 3
float grain=noise2(q*180.);c*=.84+.25*grain;float mask=1.-smoothstep(.805,.84,r);c=mix(vec3(.008,.017,.021)+.025*fb(p*6.),c,mask);
#endif
color=vec4(tone(c),1.);}
