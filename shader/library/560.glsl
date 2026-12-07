// Driven Duffing oscillator, explicit RK2 integration and phase-space trails.
vec2 forceD(vec2 s,float t,float drive){return vec2(s.y,s.x-s.x*s.x*s.x-.22*s.y+drive*cos(1.15*t));}
float strokeD(float d,float w,float aa){return 1.-smoothstep(w,w+aa,d);}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float aa=2./min(uResolution.x,uResolution.y);vec2 q=p*vec2(1.7,1.28);float t=uTime*.18;vec3 c=vec3(.019,.032,.047);
 float well=.25*(q.x*q.x-1.)*(q.x*q.x-1.);float potential=abs(q.y+.92-.24*min(well,2.));c+=vec3(.095,.12,.16)*strokeD(potential,.004,aa*1.4)*(1.-smoothstep(1.60,1.68,abs(q.x)));float grid=min(abs(fract(q.x*2.+.5)-.5),abs(fract(q.y*2.+.5)-.5));c+=vec3(.035,.065,.085)*strokeD(grid,.012,aa*2.);c+=vec3(.065,.105,.13)*strokeD(min(abs(q.x),abs(q.y)),.006,aa*2.);
 if(abs(q.x)<1.66 && abs(q.y)<1.10) for(int j=0;j<2;j++){float f=float(j),drive=.26+.12*f;vec2 s=vec2(-1.+f*.22,.03*f);float d=10.;float fade=0.;int steps=uQuality>.5?60:56;float dt=14.4/float(steps);for(int k=0;k<60;k++){if(k>=steps)break;float z=float(k)*dt+t;vec2 a=forceD(s,z,drive);vec2 n=s+dt*forceD(s+.5*dt*a,z+.5*dt,drive);vec2 v=n-s;vec2 rel=q-s;float fseg=clamp(dot(rel,v)/max(dot(v,v),.000001),0.,1.);vec2 delta=rel-v*fseg;float ds=dot(delta,delta);if(ds<d){d=ds;fade=float(k)/float(steps-1);}s=n;}d=sqrt(d);vec3 hue=mix(vec3(.13,.86,.81),vec3(1.,.37,.12),f);c+=hue*(.17*exp(-d*25.)+strokeD(d,.012,aa*2.)*(.35+.65*fade));float h=length(q-s);c+=hue*exp(-h*32.)*.8;float halo=length(q-s);c+=hue*.28*strokeD(abs(halo-.04),.005,aa);}
 float frame=max(abs(q.x)-1.68,abs(q.y)-1.12);c+=vec3(.19,.29,.35)*strokeD(abs(frame),.002,aa);c*=.7+.3*exp(-dot(p,p)*.3);color=vec4(clamp(c,0.,1.),1.);
}
