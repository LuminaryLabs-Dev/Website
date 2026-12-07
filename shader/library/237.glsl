// Centrifugal Governor — animated projected flyball governor linkage, not a dynamics solver.
float govRod(vec2 p,vec2 a,vec2 b,float w){return 1.-smoothstep(w,w+.009,seg(p,a,b));}
void mainImage(out vec4 color,in vec2 px){
 vec2 p=uvp(px)*.94;float t=uTime*.55;float speed=.5+.5*sin(t*.37);float ang=.35+.65*speed;float radial=.61*sin(ang),height=.61*cos(ang);vec3 c=vec3(.021,.027,.036)+vec3(.06,.075,.08)*exp(-dot(p,p)*.9);
 float grid=min(abs(fract(p.x*5.+.5)-.5),abs(fract(p.y*5.+.5)-.5));c+=vec3(.035,.045,.048)*exp(-grid*75.);vec3 bronze=vec3(.67,.42,.15);
 c=mix(c,bronze,govRod(p,vec2(0,-.77),vec2(0,.78),.025));c+=vec3(.22,.16,.07)*govRod(p,vec2(-.012,-.77),vec2(-.012,.78),.006);
 vec2 pivot=vec2(0,.59),sleeve=vec2(0,.59-2.*height);float a=t*2.4+.4*sin(t);float ring=abs(length(vec2(p.x/max(radial,.06),(p.y-.59+height)/.09))-1.);c+=vec3(.32,.23,.10)*exp(-ring*20.)*(.5+.5*cos(p.x*75.));for(int i=0;i<2;i++){float theta=a+(float(i)+step(0.,sin(a)))*PI;vec2 b=vec2(radial*cos(theta),.59-height+.09*sin(theta));float depth=.5+.5*sin(theta);vec3 metal=bronze*(.6+.4*depth);c=mix(c,metal,govRod(p,pivot,b,.018));c=mix(c,metal,govRod(p,sleeve,b,.013));float r=.135;vec2 q=(p-b)/r;float rr=dot(q,q);if(rr<1.){vec3 n=vec3(q,sqrt(max(0.,1.-rr)));c=tone(studio(vec3(.57,.32,.105),.8,.28,n,vec3(0,0,1)))*(.7+.3*depth);}}
 c+=vec3(.05,.034,.012)*govRod(p,vec2(.018,-.70),vec2(.018,.72),.005);float collar=max(abs(p.x)-.12,abs(p.y-sleeve.y)-.055);c=mix(c,bronze*(.72+.28*cos(p.x*25.)),1.-smoothstep(0.,.01,collar));float base=max(abs(p.x)-.37,abs(p.y+.78)-.07);c=mix(c,vec3(.27,.29,.28)*(1.+.2*cos(p.x*31.)),1.-smoothstep(0.,.012,base));color=vec4(clamp(c,0.,1.),1.);
}
