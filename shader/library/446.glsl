// A perforated bronze toroidal shell turns in a dark display case.
float rrField(vec3 p){
 float ring=length(p.xz);vec2 q=vec2(ring-.57,p.y);float r=length(q);
 float a=atan(p.z,p.x),b=atan(q.y,q.x);
 vec2 cell=vec2(a*12./PI,b*5./PI);cell.x+=.5*mod(floor(cell.y),2.);
 vec2 f=fract(cell)-.5;f.x*=mix(.72,1.,.5+.5*cos(b));
 float hole=(length(f)-.34)*.15;
 return max(abs(r-.285)-.027,-hole);
}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);vec3 ro=vec3(0,0,3.4),rd=normalize(vec3(p,-3.25));
 ro.yz=rot(.78+.12*sin(uTime*.23))*ro.yz;rd.yz=rot(.78+.12*sin(uTime*.23))*rd.yz;
 ro.xz=rot(uTime*.24)*ro.xz;rd.xz=rot(uTime*.24)*rd.xz;
 vec3 c=vec3(.005,.012,.019)+vec3(.026,.049,.058)*exp(-dot(p,p)*.95);
 float t=sphereHit(ro,rd,.90);bool hit=false;
 if(t>0.){float end=-2.*dot(ro,rd)-t;for(int i=0;i<138;i++){if(i>104&&uQuality<.5)break;float d=rrField(ro+rd*t);if(d<.0012){hit=true;break;}t+=max(.0015,d*.65);if(t>end)break;}}
 if(hit){vec3 q=ro+rd*t;vec2 e=vec2(.0018,0);vec3 n=normalize(vec3(rrField(q+e.xyy)-rrField(q-e.xyy),rrField(q+e.yxy)-rrField(q-e.yxy),rrField(q+e.yyx)-rrField(q-e.yyx))+vec3(.00001));
 float grain=noise3(q*40.);float depth=length(vec2(length(q.xz)-.57,q.y));vec3 base=mix(vec3(.25,.075,.018),vec3(.84,.46,.16),smoothstep(.25,.31,depth));base*=.86+.24*grain;
 c=studio(base,.76,.35,n,-rd)+base*.08;c*=mix(.48,1.,smoothstep(.26,.31,depth));c+=vec3(.02,.065,.09)*pow(1.-sat(dot(n,-rd)),3.);}
 color=vec4(tone(c),1.);
}
