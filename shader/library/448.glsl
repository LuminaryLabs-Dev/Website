// A staged domino cascade crosses a dark lacquer tabletop and resets in a loop.
float dmHit(vec3 ro,vec3 rd,vec3 b,out vec3 n){
 vec3 inv=1./(sign(rd+vec3(1e-8))*max(abs(rd),vec3(1e-6)));vec3 a=(-b-ro)*inv,z=(b-ro)*inv;
 vec3 mn=min(a,z),mx=max(a,z);float t=max(mn.x,max(mn.y,mn.z));float farT=min(mx.x,min(mx.y,mx.z));
 n=-sign(rd)*step(mn.yzx,mn)*step(mn.zxy,mn);return t>0.&&farT>=t?t:1e5;
}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float ph=fract(uTime/max(uDuration,1.));
 vec3 ro=vec3(1.5,1.15,3.6),target=vec3(0,.24,0),fw=normalize(target-ro),rt=normalize(cross(fw,vec3(0,1,0))),up=cross(rt,fw);vec3 rd=normalize(fw*mix(2.85,4.0,smoothstep(.75,1.45,uResolution.x/uResolution.y))+p.x*rt+p.y*up);
 vec3 c=vec3(.004,.012,.019)+vec3(.014,.04,.05)*exp(-dot(p,p));float best=1e5;
 if(rd.y<-.001){float t=-ro.y/rd.y;vec3 q=ro+t*rd;best=t;float grain=fb(q.xz*vec2(2.,22.));c=vec3(.022,.037,.038)*(1.+grain*.24);c+=vec3(.10,.12,.11)*exp(-dot(q.xz,q.xz)*1.05); c=mix(c,vec3(.006,.016,.023),smoothstep(3.,12.,t)); float sh=0.; for(int j=0;j<11;j++){float k=float(j),x=(k-5.)*.19;float a=1.0*smoothstep(.07+k*.032,.155+k*.032,ph)*(1.-smoothstep(.8,.99,ph));vec2 center=vec2(x+.22*sin(a),.035);vec2 z=q.xz-center;sh=max(sh,exp(-dot(z,z*vec2(4.,1.))*26.));}c*=1.-.63*sh;}
 for(int i=10;i>=0;i--){float k=float(i),x=(k-5.)*.19;
 float a=1.0*smoothstep(.07+k*.032,.155+k*.032,ph)*(1.-smoothstep(.8,.99,ph));
 vec3 o=ro-vec3(x,.035,0),r=rd;o.xy=rot(a)*o.xy;r.xy=rot(a)*r.xy;o.y-=.245;
 vec3 n;float t=dmHit(o,r,vec3(.045,.245,.145),n);
 if(t<best){best=t;vec3 q=o+t*r;vec3 base=mix(vec3(.80,.69,.48),vec3(.52,.019,.012),mod(k,3.)==0.?1.:0.);
 if(abs(n.z)>.5){float line=abs(q.y);float pip=min(length(q.xy-vec2(0,.12)),length(q.xy+vec2(0,.12)));base=mix(base,vec3(.015,.02,.017),max(1.-smoothstep(.006,.01,line),1.-smoothstep(.013,.018,pip)));}
 n.xy=rot(-a)*n.xy;c=studio(base,.02,.37,n,-rd)+base*.035;float bevel=1.-smoothstep(.006,.025,min(abs(abs(q.y)-.245),abs(abs(q.z)-.145)));c*=1.-.09*bevel;}}
 color=vec4(tone(c),1.);
}
