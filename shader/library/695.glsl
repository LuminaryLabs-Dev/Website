// Flagellar Bundle — stylized microscopy, projected helical filaments and capsule.
#define REV 4
vec2 flPoint(float s,float k,float t){float ph=s*22.-t*4.+k*2.094;float env=.08+.10*sin(s*PI);return vec2(-.32-s*1.08,.11*sin(s*4.-t)+env*sin(ph));}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float t=uTime*.7;vec2 q=rot(-.38-.11*sin(t*.3))*p; q*=mix(.97,1.29,1.-smoothstep(.85,1.15,uResolution.x/uResolution.y));q.x-=.20;float aa=3./min(uResolution.x,uResolution.y);vec3 c=vec3(.008,.028,.039)+vec3(.025,.052,.052)*exp(-dot(p,p)*1.8);
 float body=seg(q,vec2(-.24,0),vec2(.68,0));float mask=1.-smoothstep(.21-aa,.21+aa,body);
 float fil=0.;vec3 fc=vec3(0);for(int k=0;k<3;k++){float d=9.;float guess=clamp((-q.x-.32)/1.08,0.,1.);float j0=floor(guess*48.);for(int j=-5;j<=5;j++){float a0=clamp((j0+float(j))/48.,0.,1.),a1=clamp(a0+1./48.,0.,1.);d=min(d,seg(q,flPoint(a0,float(k),t),flPoint(a1,float(k),t)));}float line=1.-smoothstep(.008-aa*.5,.012+aa*.5,d);vec3 hue=mix(vec3(.09,.75,.72),vec3(.75,.90,.34),float(k)*.5);fc+=hue*(line+exp(-d*55.)*.28);fil=max(fil,line);}
 c+=fc;float z=sqrt(max(0.,1.-pow(body/.21,2.)));vec3 base=mix(vec3(.045,.21,.16),vec3(.19,.66,.24),z);float wall=exp(-abs(body-.185)*65.);base+=vec3(.16,.54,.37)*wall;
 if(REV>=2){float gran=noise2(q*36.);base*=.35+.95*gran;float nu=exp(-pow(abs((q.x-.17)*3.5),2.)-pow(abs((q.y+.02)*12.),2.));base+=nu*vec3(.28,.32,.06);}
 c=mix(c,base,mask);if(REV>=3){c+=vec3(.03,.14,.18)*exp(-abs(body-.22)*40.)*(1.-mask);float vign=exp(-dot(p,p)*1.1);c+=vec3(.02,.09,.075)*pow(noise2(p*24.+vec2(t*.06,0.)),9.)*vign*(1.-mask);float rings=abs(sin(length(p)*22.));c+=vec3(.008,.016,.022)*exp(-rings*14.)*.4;}
 color=vec4(tone(c),1.);
}
