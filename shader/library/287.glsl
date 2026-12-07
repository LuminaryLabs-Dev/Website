float lineMask(vec2 p,vec2 a,vec2 b,float w){return 1.-smoothstep(w,w+.006,seg(p,a,b));}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float angle=.55+.38*sin(uTime*.35);float eta=1.49;
 vec3 c=vec3(.018,.036,.055);c+=vec3(.022,.055,.07)*exp(-dot(p,p));
 float tank=step(abs(p.x),.87)*step(abs(p.y),.74);float surface=1.-smoothstep(.004,.012,abs(p.y));c+=tank*mix(vec3(.035,.075,.105),vec3(.055,.19,.23),step(p.y,0.));float grid=1.-smoothstep(.008,.025,min(abs(fract(p.x*12.)-.5),abs(fract(p.y*12.)-.5)));c+=tank*grid*vec3(.014,.028,.032);c+=tank*surface*vec3(.19,.56,.63);
 vec2 hit=vec2(0.),incident=vec2(-sin(angle),-cos(angle))*.75,reflected=vec2(sin(angle),-cos(angle))*.75;
 float ray=lineMask(p,incident,hit,.009)+.35*exp(-seg(p,incident,hit)*65.);float reflectance=1.;float s=eta*sin(angle);if(s>=1.)c+=tank*vec3(.12,.38,.51)*step(0.,p.y)*exp(-max(p.y,0.)*60.)*exp(-abs(p.x)*7.)*sqrt(max(0.,s*s-1.));
 if(s<1.){float ct=sqrt(max(0.,1.-s*s));float ci=cos(angle);float rs=(eta*ci-ct)/(eta*ci+ct);float rp=(ci-eta*ct)/(ci+eta*ct);reflectance=.5*(rs*rs+rp*rp);vec2 end=vec2(s,ct)*.76;c+=vec3(.35,.85,1.)*(lineMask(p,hit,end,.008)+.5*exp(-seg(p,hit,end)*45.))*(1.-reflectance);}
 ray+=(lineMask(p,hit,reflected,.008)+.5*exp(-seg(p,hit,reflected)*45.))*reflectance;c+=vec3(.25,.80,1.)*ray;
 float normal=1.-smoothstep(.003,.008,abs(p.x));c+=normal*step(abs(p.y),.69)*step(.55,fract(p.y*16.))*vec3(.14,.20,.22);
 float rad=length(p);c+=vec3(.22,.68,.87)*exp(-length(p-incident)*45.);float theta=atan(abs(p.x),-p.y);float arc=(1.-smoothstep(.004,.012,abs(rad-.25)))*step(p.y,0.)*step(theta,angle)*step(p.x,0.);c+=arc*vec3(.95,.50,.16);float critical=asin(1./eta);float marker=1.-smoothstep(.005,.013,seg(p,vec2(-sin(critical),-cos(critical))*.22,vec2(-sin(critical),-cos(critical))*.31));c+=marker*vec3(.95,.65,.21);c+=vec3(.15,.55,.7)*exp(-rad*30.);float rim=1.-smoothstep(.005,.012,abs(max(abs(p.x)/.87,abs(p.y)/.74)-1.));c+=rim*vec3(.18,.31,.36);float inset=1.-smoothstep(.003,.009,abs(max(abs(p.x)/.90,abs(p.y)/.77)-1.));c+=inset*vec3(.045,.08,.10);
 color=vec4(clamp(c,0.,1.),1.);
}
