// Original: three railway semaphore block signals, animated by a BPM clock.
float rsMask(float d,float a){return 1.-smoothstep(0.,a,d);}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float fit=mix(1.18,1.,smoothstep(.8,1.25,uResolution.x/uResolution.y));p*=fit;float aa=2.*fit/min(uResolution.x,uResolution.y);float bt=uTime*uBpm/60.;
 vec3 c=mix(vec3(.025,.065,.10),vec3(.13,.21,.25),exp(-dot(p,p)*.7));
 float grid=rsMask(abs(fract(p.x*5.)-.5)-.005,aa)+rsMask(abs(fract(p.y*5.)-.5)-.005,aa);c+=vec3(.023,.035,.035)*grid*exp(-dot(p,p)*.8);float bed=rsMask(abs(p.y+.69)-.13,aa);c=mix(c,vec3(.13,.18,.19),bed);float sleeper=rsMask(abs(fract(p.x*8.)-.5)-.13,aa)*bed;c=mix(c,vec3(.25,.27,.24),sleeper);float rails=rsMask(abs(abs(p.y+.69)-.065)-.012,aa);c=mix(c,vec3(.60,.65,.62),rails);
 for(int i=0;i<3;i++){
  float k=float(i);vec2 q=p-vec2((k-1.)*.61,-.02);float clock=bt+k;float n=floor(clock);float a=mix(mod(n,4.)<2.?0.:.78,mod(n+1.,4.)<2.?0.:.78,smoothstep(.55,1.,fract(clock)));
  float foundation=rsMask(max(abs(q.x+.16)-.115,abs(q.y+.58)-.055),aa);c=mix(c,vec3(.22,.26,.25),foundation);float ladder=rsMask(abs(q.x+.095)-.006,aa)*step(-.53,q.y)*step(q.y,.22);float rung=rsMask(abs(fract((q.y+.53)*15.)-.5)-.08,aa)*step(abs(q.x+.125),.04)*step(-.53,q.y)*step(q.y,.22);c=mix(c,vec3(.53,.55,.50),max(ladder,rung));float post=rsMask(seg(q,vec2(-.16,-.62),vec2(-.16,.45))-.022,aa);c=mix(c,vec3(.46,.51,.49),post);
  vec2 r=rot(-a)*(q-vec2(-.16,.30));float arm=rsMask(max(abs(r.x-.23)-.23,abs(r.y)-.065),aa);vec3 paint=mix(vec3(.66,.10,.06),vec3(.90,.84,.63),step(.29,r.x)*step(r.x,.36));paint*=.80+.20*smoothstep(-.065,.065,r.y);c=mix(c,paint,arm);c=mix(c,vec3(.14,.18,.18),rsMask(abs(max(abs(r.x-.23)-.23,abs(r.y)-.065))-.002,aa)*.6);
  float pivot=rsMask(length(r)-.035,aa);c=mix(c,vec3(.15,.18,.17),pivot);c=mix(c,vec3(.65,.65,.53),rsMask(length(r)-.013,aa));float rod=rsMask(seg(q,vec2(-.16,-.5),vec2(-.16,.30)+rot(a)*vec2(.12,-.05))-.004,aa);c=mix(c,vec3(.56,.50,.35),rod*.72);
  float ld=length(q-vec2(-.16,.14));vec3 lampCol=mix(vec3(.84,.10,.04),vec3(.28,.88,.37),smoothstep(.5,.7,a));c=mix(c,vec3(.04,.055,.05),rsMask(ld-.061,aa));c+=lampCol*.2*exp(-ld*17.);c=mix(c,lampCol,rsMask(ld-.041,aa));c+=lampCol*.35*exp(-length(q-vec2(-.174,.157))*65.);float block=rsMask(max(abs(q.x-.08)-.22,abs(q.y+.88)-.032),aa);float linePhase=fract(clock*.25);c=mix(c,vec3(.12,.20,.21),block);c=mix(c,lampCol*.75,block*step(q.x,-.14+.44*linePhase));
 }
 c*=.97+.03*noise2(pixel*.3);color=vec4(c,1.);
}
