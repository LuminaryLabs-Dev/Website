// The evolute of an ellipse is its four-cusped locus of curvature centers.
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float aa=2./min(uResolution.x,uResolution.y);float t=uTime*.24;vec2 q=rot(.25*sin(t*.35))*p;
 float a=.77,b=.52+.045*sin(t);float A=(a*a-b*b)/a,B=(a*a-b*b)/b;vec3 c=vec3(.023,.055,.077);c+=vec3(.045,.10,.13)*exp(-dot(p,p)*1.8);float grid=min(abs(fract(q.x*10.+.5)-.5),abs(fract(q.y*10.+.5)-.5));c+=vec3(.025,.055,.064)*(1.-smoothstep(0.,aa*8.,grid));float ang=atan(q.y,q.x);float tick=abs(sin(ang*36.));c+=vec3(.18,.26,.25)*(1.-smoothstep(.035,.08,tick))*smoothstep(.86,.87,length(q))*(1.-smoothstep(.895,.90,length(q)));float rim=abs(length(q)-.90);c+=vec3(.12,.21,.22)*(1.-smoothstep(.002,.002+aa,rim));
 float ed=abs(length(q/vec2(a,b))-1.)*b;c=mix(c,vec3(.18,.49,.55),1.-smoothstep(.004,.004+aa,ed));
 float curve=10.;for(int i=0;i<56;i++){float k=float(i)*2.*PI/56.,l=k+2.*PI/56.;vec2 x=vec2(A*pow(abs(cos(k)),3.)*sign(cos(k)),-B*pow(abs(sin(k)),3.)*sign(sin(k)));vec2 y=vec2(A*pow(abs(cos(l)),3.)*sign(cos(l)),-B*pow(abs(sin(l)),3.)*sign(sin(l)));curve=min(curve,seg(q,x,y));}
 c+=vec3(1.3,.5,.08)*exp(-curve*28.)*.35;c=mix(c,vec3(1.1,.68,.23),1.-smoothstep(.007,.007+aa,curve));
 float k=t*2.;vec2 e=vec2(a*cos(k),b*sin(k));vec2 center=vec2(A*cos(k)*cos(k)*cos(k),-B*sin(k)*sin(k)*sin(k));float r=length(e-center);float circ=abs(length(q-center)-r);c+=vec3(.08,.48,.56)*(1.-smoothstep(.003,.003+aa,circ));c+=vec3(.9,.7,.35)*(1.-smoothstep(.003,.003+aa,seg(q,e,center)));c+=vec3(1.4,.9,.45)*exp(-length(q-center)*65.);c+=vec3(.30,1.1,1.2)*exp(-length(q-e)*90.);
 color=vec4(tone(c),1.);
}
