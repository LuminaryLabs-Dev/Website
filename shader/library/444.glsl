// Ink Gesture: original nonlinguistic calligraphic strokes on warm paper.
const float inkGrain=.055,inkBleed=.006,inkAccent=.45;
vec2 inkCurve(vec2 a,vec2 b,vec2 c,vec2 d,float t){float s=1.-t;return s*s*s*a+3.*s*s*t*b+3.*s*t*t*c+t*t*t*d;}
float inkStroke(vec2 p,vec2 a,vec2 b,vec2 c,vec2 d,float reveal,float width){vec2 lo=min(min(a,b),min(c,d))-width-.04,hi=max(max(a,b),max(c,d))+width+.04;if(any(lessThan(p,lo))||any(greaterThan(p,hi)))return 10.;float best=10.;vec2 last=a;int steps=uQuality>.5?20:14;for(int i=1;i<=20;i++){if(i>steps)break;float t=min(float(i)/float(steps),reveal);vec2 v=inkCurve(a,b,c,d,t);float w=width*(.13+.87*sqrt(max(0.,sin(PI*t))));best=min(best,seg(p,last,v)-w);last=v;if(t>=reveal)break;}return best;}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float aa=2./min(uResolution.x,uResolution.y);vec2 q=rot(-.12)*p;float cycle=.5+.5*cos(uTime*.25);float t=.12+.88*cycle;
 vec2 jitter=vec2(noise2(q*43.),noise2(q*41.+9.))-.5;q+=jitter*inkBleed;
 float d=inkStroke(q,vec2(-.62,.68),vec2(.29,.91),vec2(.63,.34),vec2(-.33,.12),1.,.11);
 d=min(d,inkStroke(q,vec2(-.36,.49),vec2(-.82,-.06),vec2(.04,-.22),vec2(.45,.09),1.,.095));
 d=min(d,inkStroke(q,vec2(.20,.38),vec2(.57,-.04),vec2(-.68,-.65),vec2(.57,-.69),t,.105));
 d=min(d,inkStroke(q,vec2(-.02,-.25),vec2(.18,-.46),vec2(.7,-.37),vec2(.65,-.10),t,.055));
 float grain=noise2(p*160.);vec3 paper=vec3(.91,.86,.73)+(grain-.5)*inkGrain+(.08*(fb(p*5.)-.5));float halo=exp(-max(d,0.)*95.)*.11;vec3 c=mix(paper,vec3(.29,.21,.14),halo);float dry=smoothstep(.32,.78,noise2(vec2(q.x*115.+q.y*26.,q.y*22.)));vec3 pigment=mix(vec3(.045,.06,.065),vec3(.21,.24,.22),dry*.36);c=mix(c,pigment,1.-smoothstep(-aa,aa,d));
 vec2 seal=p-vec2(.66,-.63);float s=max(abs(seal.x),abs(seal.y))-.09;float stamp=1.-smoothstep(-aa,aa,s);float motif=1.-smoothstep(.006,.014,min(abs(seal.x+.025*sin(seal.y*35.)),abs(seal.y+.025*sin(seal.x*35.))));c=mix(c,vec3(.61,.16,.095),stamp*(.55+inkAccent*motif));color=vec4(clamp(c,0.,1.),1.);
}
