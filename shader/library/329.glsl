// A figure-eight cross-section makes a half twist around the ring.
vec3 kLocal(vec3 p){float a=atan(p.y,p.x);vec2 q=rot(-a*.5)*vec2(length(p.xy)-2.2,p.z);return vec3(q,a);}
float kField(vec3 p){vec2 q=kLocal(p).xy;float x=q.x,y=q.y;return y*y-4.*x*x*(1.-x*x);}
float kDist(vec3 p){vec2 q=kLocal(p).xy;float x=q.x,y=q.y;float f=y*y-4.*x*x*(1.-x*x);vec2 g=vec2(16.*x*x*x-8.*x,2.*y);return abs(f)/max(.35,length(g));}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);vec3 c=vec3(.014,.022,.037)+vec3(.035,.044,.060)*exp(-dot(p,p)*1.55);
 vec3 ro=vec3(0,0,8.4),rd=normalize(vec3(p,-2.1));float a=uTime*.17+.55;ro.yz=rot(-.85)*ro.yz;rd.yz=rot(-.85)*rd.yz;ro.xy=rot(-a)*ro.xy;rd.xy=rot(-a)*rd.xy;
 float b=dot(ro,rd),disc=b*b-dot(ro,ro)+12.8;
 if(disc>0.){float t=max(0.,-b-sqrt(disc)),end=-b+sqrt(disc),prevT=t,prevF=kField(ro+rd*t);bool hit=false;vec3 pos=ro+rd*t;float eps=uQuality>.5?.006:.012;
  for(int i=0;i<104;i++){if(i>(uQuality>.5?100:78)||t>end)break;pos=ro+rd*t;float f=kField(pos),dist=kDist(pos);if(i>0&&f*prevF<0.){float lo=prevT,hi=t;for(int j=0;j<6;j++){float mid=.5*(lo+hi);if(kField(ro+rd*mid)*prevF>0.)lo=mid;else hi=mid;}pos=ro+rd*.5*(lo+hi);hit=true;break;}if(dist<eps&&length(pos.xy)>.75){hit=true;break;}prevT=t;prevF=f;t+=clamp(dist*.58,.009,.30);}
  if(hit){vec2 e=vec2(.003,0.);vec3 g=vec3(kField(pos+e.xyy)-kField(pos-e.xyy),kField(pos+e.yxy)-kField(pos-e.yxy),kField(pos+e.yyx)-kField(pos-e.yyx));vec3 n=length(g)>1e-7?normalize(g):-rd;if(dot(n,-rd)<0.)n=-n;vec3 q=kLocal(pos);float tint=.5+.5*cos(q.z*2.+q.x*q.y*2.);vec3 base=mix(vec3(.045,.27,.31),vec3(.65,.24,.08),smoothstep(.10,.92,tint));float stripe=1.-smoothstep(.03,.13,abs(sin(q.z*12.)));base=mix(base,base*.32,stripe*.55);c=tone(studio(base,.62,.27,n,-rd));}
 }color=vec4(c,1.);
}
