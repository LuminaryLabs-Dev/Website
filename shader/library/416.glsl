#define REV 3
float schField(vec3 p){return sin(p.x)*sin(p.y)-.65*sin(p.z);}
void mainImage(out vec4 color,in vec2 pixel){vec2 p=uvp(pixel);float t=uTime*.18;vec3 ro=vec3(0.,0.,6.2),rd=normalize(vec3(p*.72,-1.));mat2 m=rot(.4+.25*sin(t));ro.xz=m*ro.xz;rd.xz=m*rd.xz;m=rot(.36);ro.yz=m*ro.yz;rd.yz=m*rd.yz;
 vec3 c=vec3(.009,.013,.022)+.04*exp(-dot(p,p));c+=vec3(.013,.023,.031)*exp(-36.*(p.y+.83)*(p.y+.83))*exp(-p.x*p.x*1.7);float dist=0.;bool hit=false;vec3 pos=ro;
 for(int i=0;i<100;i++){if(i>=int(mix(76.,100.,uQuality)))break;pos=ro+rd*dist;float f=schField(pos);float box=sdBox(pos,vec3(2.55,2.55,1.6));float d=max(abs(f)*.44-.024,box);if(d<.004){hit=true;break;}dist+=max(.004,d*.72);if(dist>11.)break;}
 if(hit){vec3 n=normalize(vec3(cos(pos.x)*sin(pos.y),sin(pos.x)*cos(pos.y),-.65*cos(pos.z))+.00001);if(dot(n,rd)>0.)n=-n;vec3 base=mix(vec3(.055,.15,.19),vec3(.75,.28,.075),smoothstep(-.4,.4,pos.z));c=studio(base,.52,.32,n,-rd);float grid=1.-smoothstep(.02,.06,min(abs(sin(pos.x*5.)),abs(sin(pos.y*5.))));c*=1.-grid*.18;
#if REV >= 2
 float edge=smoothstep(2.35,2.55,max(abs(pos.x),abs(pos.y)));c=mix(c,studio(vec3(.54,.37,.14),.7,.31,n,-rd),edge);c+=vec3(.02,.11,.13)*pow(1.-sat(dot(n,-rd)),4.);
#endif
#if REV >= 3
 c*=.83+.17*noise3(pos*28.);c+=vec3(.35,.17,.065)*pow(.5+.5*sin(pos.x*3.+pos.y*4.-t*4.),18.)*.18;
#endif
 c*=exp(-max(0.,dist-3.)*.055);}
 color=vec4(tone(c),1.);}
