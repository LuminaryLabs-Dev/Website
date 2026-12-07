// Original illustrative volumetric supersonic jet shock-cell train, not CFD.
float shockSq(float x){return x*x;}
void mainImage(out vec4 color,in vec2 pixel){vec2 p=uvp(pixel);if(uResolution.y>uResolution.x)p=vec2(p.y,-p.x);p*=.80;float x=p.x+.91;vec3 c=vec3(.0015,.003,.008);float extent=1.7;float t=uTime*.65;
 float nozzle=(1.-smoothstep(.14,.16,abs(p.y)-.10*sat((-p.x-.94)*2.5)))*(1.-smoothstep(-.94,-.92,p.x))*smoothstep(-1.25,-1.23,p.x);
 c=mix(c,vec3(.12,.16,.19)+.22*exp(-shockSq((p.y-.05)*9.))+.08*cos(p.y*46.),nozzle);
 if(x>0.&&x<extent){float stepZ=uQuality>.5?.055:.0733333;float tr=1.;vec3 sum=vec3(0.);float rr=.16+.10*x;float period=.31;float zz=fract(x/period);float shock=exp(-shockSq((abs(zz-.5)-.30)*16.));float diamond=exp(-shockSq((abs(2.*zz-1.)-abs(p.y)/rr)*15.));float env=exp(-x*1.1)*(1.-smoothstep(1.3,extent,x));
 for(int i=0;i<20;i++){int count=uQuality>.5?20:15;if(i>=count)break;float z=(float(i)-.5*float(count-1))*stepZ;float rad=length(vec2(p.y,z));float shell=exp(-shockSq((rad-(rr*(.55+.45*abs(2.*zz-1.))))/ .026));float core=exp(-rad*rad/(rr*rr*.24));float n=.52+.48*noise3(vec3(x*18.-t*9.,p.y*24.,z*18.));float pulse=.75+.25*sin(x*20.-t*6.);float den=env*n*pulse*(core*.38+shell*(.25+.55*shock)+diamond*core*1.8);float a=1.-exp(-den*stepZ*5.);vec3 emit=mix(vec3(.10,.46,2.7),vec3(3.1,.83,.14),max(shock*.55,diamond)*exp(-x*.7));sum+=tr*a*emit;tr*=1.-a;}
 c+=sum;}
 color=vec4(tone(c),1.);}
