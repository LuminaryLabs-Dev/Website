// Paleomagnetic Reversal Core — illustrative polarity stratigraphy, not measured data.
float pmMask(float d,float aa){return 1.-smoothstep(-aa,aa,d);}
float pmPol(float y){float s=sin(16.*y+1.5*sin(4.*y))+.42*sin(39.*y+1.);return step(0.,s);}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float aa=2./min(uResolution.x,uResolution.y);float t=uTime*.28;
 vec3 c=vec3(.12,.105,.084)+.12*exp(-dot(p,p)*1.5); float paper=noise2(p*115.);c+=.012*(paper-.5);
 vec2 q=p-vec2(-.22,0.);float r=abs(q.x)/.43;float mask=pmMask(max(abs(q.x)-.43,abs(q.y)-.80),aa);
 float z=q.y+.016*sin(q.x*11.)+.012*fb(q*12.);float layers=.5+.5*sin(z*85.+fb(q*14.)*3.);
 float strata=fb(vec2(q.x*5.,z*24.));float fleck=noise2(q*160.);float pol=pmPol(q.y);
 vec3 rock=mix(vec3(.17,.23,.24),vec3(.70,.47,.25),smoothstep(.19,.70,strata));rock=mix(rock,vec3(.67,.60,.46),layers*.21);rock*=.78+.4*fleck; rock=mix(rock,rock*vec3(.78,1.16,1.25),1.-pol);
 vec3 n=normalize(vec3(q.x/.43,0.,sqrt(max(.001,1.-r*r))));vec3 l=normalize(vec3(.65*sin(t)-.35,.4,1.));rock*=.42+.78*max(dot(n,l),0.);
 c=mix(c,rock,mask);c+=vec3(.34,.25,.13)*exp(-abs(max(abs(q.x)-.43,abs(q.y)-.80))*110.);
 float strip=pmMask(max(abs(p.x-.36)-.092,abs(p.y)-.80),aa);c=mix(c,mix(vec3(.09,.22,.25),vec3(.89,.70,.37),pmPol(p.y)),strip);
 {float y=clamp(floor((p.y+.8)*10.)*.1-.75,-.75,.75);float polarity=pmPol(y)*2.-1.;vec2 a=vec2(.36,y-.022*polarity),b=vec2(.36,y+.022*polarity);float arrow=min(seg(p,a,b),min(seg(p,b,b+vec2(.018,-.018*polarity)),seg(p,b,b+vec2(-.018,-.018*polarity))));c=mix(c,pmPol(y)>.5?vec3(.18,.14,.09):vec3(.69,.88,.83),1.-smoothstep(.003,.003+aa,arrow));}
 float scan=.72*sin(t);c+=vec3(.16,.43,.37)*exp(-abs(p.y-scan)*85.)*pmMask(abs(p.x-.10)-.67,aa);
 {float y=clamp(floor((p.y+.85)*10.)*.1-.8,-.8,.8);c+=vec3(.57,.53,.43)*pmMask(abs(p.y-y)-.002,aa)*pmMask(abs(p.x-.57)-.035,aa);}
 float panel=abs(max(abs(p.x-.02)-.67,abs(p.y)-.90));c+=vec3(.32,.26,.17)*exp(-panel*170.)*.35; color=vec4(clamp(c,0.,1.),1.);
}
