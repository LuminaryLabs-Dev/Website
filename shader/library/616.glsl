// Sarrus-style orthogonal folding chains; equal links enforce vertical motion.
float slH;
float slCaps(vec3 p,vec3 a,vec3 b,float r){vec3 v=b-a;return length(p-a-v*clamp(dot(p-a,v)/dot(v,v),0.,1.))-r;}
vec2 slMap(vec3 p){
 vec2 m=vec2(sdBox(p-vec3(0.,-.06,0.),vec3(.82,.075,.72)),1.);
 float top=sdBox(p-vec3(0.,slH+.06,0.),vec3(.82,.075,.72));if(top<m.x)m=vec2(top,1.);
 float outX=sqrt(max(0.,.78*.78-slH*slH*.25));
 for(int j=0;j<2;j++){
  float k=float(j);vec3 a=mix(vec3(.72,0.,0.),vec3(0.,0.,.62),k),b=a+vec3(0.,slH,0.),h=(a+b)*.5+mix(vec3(outX,0.,0.),vec3(0.,0.,outX),k);
  float d=min(slCaps(p,a,h,.075),slCaps(p,h,b,.075));if(d<m.x)m=vec2(d,2.+k);
  vec3 axis=mix(vec3(0.,0.,1.),vec3(1.,0.,0.),k);
  float dd=min(slCaps(p,a+axis*.20,h+axis*.20,.065),slCaps(p,h+axis*.20,b+axis*.20,.065));if(dd<m.x)m=vec2(dd,2.+k);
  d=min(slCaps(p,h-axis*.10,h+axis*.30,.112),min(slCaps(p,a-axis*.10,a+axis*.30,.105),slCaps(p,b-axis*.10,b+axis*.30,.105)));if(d<m.x)m=vec2(d,4.);
 }
 return m;
}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);slH=.80+.47*sin(uTime*.75);
 float a=.85+.21*sin(uTime*.28);vec3 ro=vec3(3.6*cos(a),2.45,3.6*sin(a)),target=vec3(.06,slH*.52+.06,.06),f=normalize(target-ro),r=normalize(cross(f,vec3(0,1,0))),u=cross(r,f),rd=normalize(f+p.x*r*.40+p.y*u*.40);
 float travel=0.;vec2 m;int lim=int(mix(50.,75.,uQuality));bool hit=false;
 for(int i=0;i<75;i++){if(i>=lim)break;m=slMap(ro+rd*travel);if(m.x<.002){hit=true;break;}travel+=m.x*.9;if(travel>9.)break;}
 vec3 c=mix(vec3(.025,.043,.056),vec3(.14,.20,.23),exp(-dot(p,p)*.7));
 float ft=(-.16-ro.y)/min(-.0001,rd.y); if(ft>0.&&ft<15.){vec3 floorP=ro+rd*ft;float g=exp(-dot(floorP.xz,floorP.xz)*.50);c=mix(c,vec3(.065,.10,.12),g*.7);float lines=min(abs(fract(floorP.x*2.+.5)-.5),abs(fract(floorP.z*2.+.5)-.5));c+=.025*g*(1.-smoothstep(.008,.025,lines));c*=1.-.40*exp(-dot(floorP.xz,floorP.xz)*1.9);}
 if(hit){vec3 x=ro+rd*travel;vec2 e=vec2(.003,0.);vec3 n=normalize(vec3(slMap(x+e.xyy).x-slMap(x-e.xyy).x,slMap(x+e.yxy).x-slMap(x-e.yxy).x,slMap(x+e.yyx).x-slMap(x-e.yyx).x));vec3 base=m.y<1.5?vec3(.19,.27,.30):m.y<2.5?vec3(.85,.36,.075):m.y<3.5?vec3(.08,.49,.62):vec3(.75,.78,.83);if(m.y<1.5&&n.y>.65){float slots=min(abs(abs(x.x)-.61),abs(abs(x.z)-.52));base*=mix(.78,1.,smoothstep(.008,.025,slots));}
 c=tone(studio(base,m.y<1.5?.30:.72,m.y<1.5?.48:.28,n,-rd));}
 color=vec4(c,1.);
}
