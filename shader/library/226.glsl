void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel); float t=uTime*.45, aa=2./min(uResolution.x,uResolution.y);
 vec2 q=p*1.10; float r=length(q),a=atan(q.y,q.x+1e-6);
 float rim=1.-smoothstep(.83-aa,.83+aa,r);
 float ridge=.14+.22*exp(-pow((q.x+.18)*3.,2.))+.09*sin(q.x*8.)+.035*sin(q.x*19.);
 float ridge2=-.11+.14*sin(q.x*4.+1.)+.065*cos(q.x*12.);
 float pine=0.;
 for(int i=0;i<13;i++){float k=float(i);float x=(k-6.)*.123;float h=.17+.16*h2(vec2(k,4.));float y=q.y-ridge2+.02;float w=.052*(1.-sat(y/h));float tree=(1.-smoothstep(w-aa,w+aa,abs(q.x-x)))*step(0.,y)*step(y,h);pine=max(pine,tree);}
 float thickness=.08+.52*(1.-smoothstep(ridge-aa,ridge+aa,q.y))+.56*(1.-smoothstep(ridge2-aa,ridge2+aa,q.y))+.30*pine;
 float moon=1.-smoothstep(.115-aa,.115+aa,length(q-vec2(.29,.43)));thickness-=.13*moon;
 float grain=(noise2(q*90.)-.5)*.035+.023*sin(q.y*240.);float light=.43+.57*exp(-dot(q-vec2(.46*sin(t),.22*cos(t)),q-vec2(.46*sin(t),.22*cos(t)))*3.4);
 vec3 trans=exp(-max(.035,thickness+grain)*vec3(3.8,2.3,1.05))*vec3(1.12,1.85,3.0)*light;
 vec3 c=vec3(.018,.027,.041)+.055*exp(-dot(p,p)*.6);c=mix(c,tone(trans),rim); c+=rim*vec3(.045,.06,.08)*exp(-abs(r-.79)*85.);
 c=mix(c,vec3(.72,.80,.87),exp(-abs(r-.85)*105.)*.65); c+=vec3(.14,.19,.24)*exp(-abs(r-.87)*115.)*(.3+.7*sat(sin(a+1.)));
 color=vec4(c,1.);
}
