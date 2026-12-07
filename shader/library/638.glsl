float field(vec3 p){return p.x*p.x+p.y*p.y+p.z*p.z+2.*p.x*p.y*p.z-1.;}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);vec3 ro=vec3(0,0,-3.5),rd=normalize(vec3(p*.49,1.));float a=.65+uTime*.16;ro.xz=rot(a)*ro.xz;rd.xz=rot(a)*rd.xz;ro.yz=rot(.45)*ro.yz;rd.yz=rot(.45)*rd.yz;vec3 c=mix(vec3(.008,.015,.024),vec3(.065,.11,.14),exp(-dot(p,p)*1.4));float b=dot(ro,rd),h=b*b-dot(ro,ro)+3.01;
 if(h>0.){float lo=-b-sqrt(h),hi=-b+sqrt(h),old=field(ro+rd*lo);for(int i=1;i<=96;i++){float t=mix(lo,hi,float(i)/96.);vec3 x=ro+rd*t;float f=field(x);if(f*old<0.){float dt=(hi-lo)/96.;float l=t-dt,r=t;for(int j=0;j<7;j++){float mid=(l+r)*.5;if(field(ro+rd*mid)*old>0.)l=mid;else r=mid;}x=ro+rd*(l+r)*.5;if(max(abs(x.x),max(abs(x.y),abs(x.z)))>1.001){old=f;continue;}vec3 n=normalize(2.*(x+x.yzx*x.zxy)+vec3(.00001));if(dot(n,rd)>0.)n=-n;float seam=pow(max(abs(x.x),max(abs(x.y),abs(x.z))),14.);c=studio(mix(vec3(.22,.52,.48),vec3(.92,.65,.25),seam),.62,.32,n,-rd);break;}old=f;}}
 color=vec4(tone(c),1.);
}
