// Discrete predator-prey cellular dynamics with local stochastic transitions.
ivec2 rrWrap(ivec2 p){return (p+128)%128;}
float rrRead(ivec2 p){return texelFetch(uState,rrWrap(p)*2,0).r;}
vec4 stepState(vec2 uv){
 ivec2 p=ivec2(uv*128.);vec2 q=(vec2(p)+.5)/128.-.5;float r=h2(vec2(p)+71.);float s=rrRead(p);if(uStep==0){float colony=step(min(length(q-vec2(.19,.13)),length(q+vec2(.19,.13))),.17);float hunter=step(min(length(q-vec2(.09,-.10)),length(q+vec2(.09,-.10))),.095);float n=hunter>0.&&r<.44?1.:(colony>0.&&r>.26?.5:0.);return vec4(n,float(n==.5),float(n==1.),1);}
 float prey=0.,pred=0.;for(int i=0;i<4;i++){ivec2 d=i<2?ivec2(i*2-1,0):ivec2(0,(i-2)*2-1);float v=rrRead(p+d);prey+=float(v==.5);pred+=float(v==1.);}
 float rand=h2(vec2(p)+vec2(float(uStep)*13.71,float(uStep)*.73));float n=s;if(s==0.&&rand<.075*prey)n=.5;else if(s==.5&&rand<.085*pred)n=1.;else if(s==1.&&rand<.085)n=0.;return vec4(n,float(n==.5),float(n==1.),1);
}
void mainImage(out vec4 color,in vec2 pixel){vec2 p=uvp(pixel);vec3 c=vec3(.018,.035,.045)+vec3(.02,.045,.04)*exp(-dot(p,p));float edge=max(abs(p.x),abs(p.y));if(edge<.96){vec2 g=(p/.96*.5+.5)*128.;ivec2 k=ivec2(g);vec2 f=fract(g)-.5;float s=rrRead(k);float near=rrRead(k+ivec2(1,0))+rrRead(k-ivec2(1,0))+rrRead(k+ivec2(0,1))+rrRead(k-ivec2(0,1));float tile=1.-smoothstep(.32,.52,max(abs(f.x),abs(f.y)));vec3 ink=s==1.?vec3(.98,.53,.19):vec3(.12,.72,.61);c+=ink*float(s>0.)*(.35+.6*tile);c+=vec3(.025,.08,.075)*near*.25;float rim=abs(near-4.*s)*.25;c+=ink*float(s>0.)*.21*rim;}c+=vec3(.14,.31,.27)*exp(-abs(edge-.96)*170.);float marks=exp(-abs(fract((p.x+p.y)*16.)-.5)*55.);c+=vec3(.09,.18,.15)*marks*exp(-abs(edge-.98)*180.);color=vec4(clamp(c,0.,1.),1.);}
