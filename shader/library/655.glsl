float clMask(float d,float aa){return 1.-smoothstep(0.,aa,d);}
float clBox(vec2 p,vec2 b){vec2 q=abs(p)-b;return length(max(q,0.))+min(max(q.x,q.y),0.);}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float aa=2./min(uResolution.x,uResolution.y),t=uTime*uBpm/60.;
 vec3 c=vec3(.021,.019,.025)+.045*exp(-dot(p,p)*1.1);float shadow=clMask(clBox(p-vec2(.045,-.045),vec2(.89,.77)),aa*4.);c*=1.-.5*shadow;float caseMask=clMask(clBox(p,vec2(.86,.74)),aa);c=mix(c,vec3(.22,.095,.048)+.07*noise2(vec2(p.x*6.,p.y*90.))+.07*exp(-abs(p.y-.69)*22.),caseMask);
 float soundboard=clMask(clBox(p-vec2(0.,.18),vec2(.77,.49)),aa);c=mix(c,vec3(.13,.061,.028)+.065*noise2(vec2(p.x*40.,p.y*2.)),soundboard);
 c=mix(c,vec3(.57,.34,.12),clMask(abs(clBox(p,vec2(.815,.695)))-.004,aa));c=mix(c,vec3(.28,.12,.045),clMask(abs(clBox(p,vec2(.837,.718)))-.004,aa));
 float lane=floor(p.x/.21+3.5);
 for(int i=-1;i<=1;i++){
  float j=lane+float(i);if(j<0.||j>6.)continue;float x=(j-3.)*.21;float strike=pow(.5+.5*cos(6.28318*(t*(1.+mod(j,3.))*.25-j/7.)),10.);
  vec2 q=p-vec2(x,-.47-.035*strike);float key=clMask(clBox(q,vec2(.095,.21)),aa);vec3 ivory=vec3(.89,.80,.64)-.13*strike;float bevel=1.-smoothstep(.006,.022,-clBox(q,vec2(.095,.21)));c=mix(c,ivory*(1.-.32*bevel)+.025*noise2(q*80.)+.035*exp(-abs(q.x+.07)*60.),key);c=mix(c,ivory*.62,clMask(clBox(q+vec2(0.,.19),vec2(.095,.022)),aa));
  vec2 a=vec2(x,-.16),b=vec2(x,.53);vec2 pin=vec2(x,.55);c=mix(c,vec3(.60,.36,.13),clMask(length(p-pin)-.024,aa));c+=vec3(.37,.23,.12)*clMask(length(p-pin-vec2(-.006,.007))-.009,aa);float wave=.018*strike*sin(22.*p.y-t*10.+j)*sin(PI*clamp((p.y+.16)/.69,0.,1.));float string=clMask(seg(p,vec2(a.x+wave-.010,a.y),vec2(b.x+wave-.010,b.y))-.0035,aa);float string2=clMask(seg(p,vec2(a.x-wave+.010,a.y),vec2(b.x-wave+.010,b.y))-.0035,aa);c=mix(c,vec3(.77,.47,.21)+strike*.20,string);c=mix(c,vec3(.59,.36,.18)+strike*.30,string2);c+=vec3(.16,.21,.20)*strike*exp(-abs(p.x-x)*45.)*smoothstep(-.16,-.09,p.y)*(1.-smoothstep(.5,.57,p.y));
  vec2 tip=vec2(x,-.22+.10*strike);c=mix(c,vec3(.33,.18,.09),clMask(seg(p,vec2(x,-.32-.035*strike),tip)-.021,aa));float tang=clMask(clBox(p-tip,vec2(.026,.07)),aa);c=mix(c,vec3(.50,.23,.075)+vec3(.40,.24,.10)*exp(-abs(p.x-x+.010)*75.),tang);c+=vec3(.22,.15,.06)*tang*(1.-smoothstep(.007,.018,abs(p.y-tip.y-.055)));c+=vec3(.45,.25,.08)*strike*exp(-length(p-tip)*26.);
 }
 color=vec4(clamp(c,0.,1.),1.);
}
