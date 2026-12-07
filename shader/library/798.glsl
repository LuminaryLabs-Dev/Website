// Cassegrain optical-bench illustration; confocal hyperbolic secondary and parabolic primary.
float csLine(vec2 p,vec2 a,vec2 b,float w,float aa){return 1.-smoothstep(w,w+aa,seg(p,a,b));}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);p*=1.10;float aa=2./min(uResolution.x,uResolution.y);float f=.55;
 vec3 c=vec3(.012,.035,.055)+.045*exp(-dot(p,p));
 float grid=min(abs(fract(p.x*8.+.5)-.5),abs(fract(p.y*8.+.5)-.5));c+=.012*(1.-smoothstep(0.,aa*3.,grid));c+=vec3(.04,.075,.085)*csLine(p,vec2(-.96,0),vec2(.91,0),.001,aa);
 float rim=abs(p.x-(.58-p.y*p.y/(4.*f)));c+=vec3(.85,.65,.35)*(1.-smoothstep(.009,.009+aa,rim))*step(abs(p.y),.65)*step(.10,abs(p.y));
 float ac=.255,mid=.415,bc=sqrt(.385*.385-ac*ac);float sec=abs(p.x-(mid-ac*sqrt(1.+p.y*p.y/(bc*bc))));c+=vec3(.80,.68,.42)*(1.-smoothstep(.008,.008+aa,sec))*step(abs(p.y),.165);
 vec2 focus=vec2(.80,0.);
 for(int i=0;i<12;i++){float y=sign(float(i)-5.5)*(.19+mod(float(i),6.)*.084);vec2 a=vec2(-.90,y),b=vec2(.58-y*y/(4.*f),y),F=vec2(.03,0.);vec2 ray=normalize(b-F);float D=.77;float rr=(D*D-4.*ac*ac)/(2.*D*ray.x+4.*ac);vec2 d=F+ray*rr;
 float z=min(seg(p,a,b),min(seg(p,b,d),seg(p,d,focus)));c+=vec3(.035,.23,.46)*exp(-z*180.)+vec3(.025,.09,.14)*exp(-z*40.);
 float l1=length(b-a),l2=length(d-b),l3=length(focus-d);float u=fract(uTime*.30+float(i)*.074)*(l1+l2+l3);vec2 s=u<l1?mix(a,b,u/l1):u<l1+l2?mix(b,d,(u-l1)/l2):mix(d,focus,(u-l1-l2)/l3);c+=vec3(.9,.58,.13)*exp(-length(p-s)*85.);}
 c+=vec3(1.,.65,.22)*exp(-length(p-focus)*40.);color=vec4(tone(c),1.);
}
