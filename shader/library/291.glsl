// Deterministic beat envelopes, not an audio input.
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float aa=2./min(uResolution.x,uResolution.y),t=uTime;
 vec3 c=mix(vec3(.035,.025,.025),vec3(.21,.085,.035),exp(-dot(p,p)*.8));
 vec2 q=rot(-.20)*p;float body=max(abs(q.x)-.82,abs(q.y)-.76);
 c=mix(c,vec3(.09,.036,.015)*( .7+.6*noise2(vec2(q.x*37.,q.y*2.))),1.-smoothstep(-aa,aa,body));
 for(int i=0;i<13;i++){float j=float(i),x=(j-6.)*.115;float cycle=t*uBpm/60.+j*.29;float env=exp(-3.4*fract(cycle));float y=clamp(q.y,-.68,.68);float bend=.065*env*sin((y+.68)*PI/1.36)*sin(8.*y+cycle*6.283);float d=length(vec2(q.x-x-bend,max(abs(q.y)-.68,0.)));
 vec3 gold=mix(vec3(.65,.25,.065),vec3(1.4,.98,.44),j/12.);
 c+=gold*(1.-smoothstep(.004,.004+aa,d))*(.28+env*1.15);c+=gold*.25*env*exp(-d*48.);float pulseY=-.68+1.36*fract(cycle);c+=gold*.85*exp(-abs(y-pulseY)*25.-d*160.);
 float pin=min(length(q-vec2(x,.70)),length(q-vec2(x,-.70)));c=mix(c,gold,1.-smoothstep(.014,.014+aa,pin));}
 float rail=abs(abs(q.y)-.72);c=mix(c,vec3(.32,.13,.038), (1.-smoothstep(.032,.032+aa,rail))*(1.-smoothstep(.79,.80,abs(q.x))));
 float side=abs(abs(q.x)-.80);c+=vec3(.26,.12,.03)*(1.-smoothstep(.012,.012+aa,side))*(1.-smoothstep(.73,.75,abs(q.y)));
 float rim=abs(body);c+=vec3(.85,.36,.10)*(1.-smoothstep(.009,.009+aa,rim));
 color=vec4(tone(c),1.);
}
