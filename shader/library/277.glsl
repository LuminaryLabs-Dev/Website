// Stylized projected flock, deterministic trajectories (not a flock solver).
#define REV 3
void mainImage(out vec4 color,in vec2 pixel){vec2 p=uvp(pixel);float t=uTime*.24;float grad=(p.y+.32)*1.55;vec3 c=mix(vec3(.09,.12,.23),vec3(.92,.49,.27),exp(-grad*grad));c+=vec3(.52,.18,.07)*exp(-dot(p-vec2(.49,-.34),p-vec2(.49,-.34))*9.);float h=-.65+.07*sin(p.x*5.)+.04*sin(p.x*11.);c=mix(c,vec3(.035,.047,.067),1.-smoothstep(h,h+.013,p.y));float d=10.;if(p.y>-.3&&p.y<.95&&abs(p.x)<1.35)for(int i=0;i<72;i++){float f=float(i),a=f*2.399963;float r=sqrt((f+.5)/72.);vec2 q=vec2(cos(a)*r,sin(a)*r);q=rot(.38*sin(t)+.65*q.y)*q;q.x*=.78;q.y*=.42;q+=vec2(.40*sin(t),.18+.20*sin(t+q.x*3.));q.y+=.13*sin(q.x*4.+t);float z=.012+.015*(.5+.5*cos(a));vec2 w=p-q;w=rot(.35*sin(a+t))*w;float flap=.35+.5*sin(uTime*3.2+a);d=min(d,seg(w,vec2(0),vec2(-z,z*flap)));d=min(d,seg(w,vec2(0),vec2(z,z*flap)));}c=mix(c,vec3(.015,.022,.037),1.-smoothstep(.0022,.0058,d));
#if REV >= 2
float ridge=-.81+.085*sin(p.x*3.+1.)+.025*sin(p.x*19.);c=mix(c,vec3(.013,.026,.039),1.-smoothstep(ridge,ridge+.009,p.y));c+=vec3(.08,.035,.014)*fb(p*vec2(2.,10.));
#endif
#if REV >= 3
float sun=length(p-vec2(.52,-.31));c=mix(c,vec3(.99,.73,.42),.6*(1.-smoothstep(.105,.11,sun))*smoothstep(h,h+.013,p.y));c*=.66+.34*exp(-dot(p,p)*.35);
#endif
color=vec4(clamp(c,0.,1.),1.);}
