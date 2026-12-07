float taperedWing(vec2 p,vec2 a,vec2 b,float ra,float rb){vec2 v=b-a;float h=sat(dot(p-a,v)/max(dot(v,v),.00001));return length(p-a-v*h)-mix(ra,rb,h);}
float bird(vec2 q,float phase){float lift=.032+.064*sin(phase);float d=length((q-vec2(.012,0.))*vec2(2.05,.84))-.014;d=min(d,length(q-vec2(.048,.002))-.010);d=min(d,taperedWing(q,vec2(.055,.002),vec2(.081,.004),.004,.001));for(int j=0;j<2;j++){float side=float(j)*2.-1.;vec2 a=vec2(side*.004,0.),b=vec2(side*.075,.022+lift*.38),c=vec2(side*.18,.012+lift);d=min(d,taperedWing(q,a,b,.018,.009));d=min(d,taperedWing(q,b,c,.009,.001));}return d;}
float ridge(float x,float phase){return -.795+.039*sin(x*1.52+phase)+.016*sin(x*4.0-phase*.7);}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float t=uTime,aa=1.65/min(uResolution.x,uResolution.y),aspect=uResolution.x/uResolution.y;
 vec3 low=vec3(.285,.14,.23),mid=vec3(.285,.18,.335),high=vec3(.036,.058,.145);
 vec3 c=mix(low,mid,smoothstep(-.96,.18,p.y));c=mix(c,high,smoothstep(.02,.94,p.y));
 float hy=(p.y+.47)/.30,hx=p.x*.35;float horizonGlow=exp(-hy*hy-hx*hx);c+=horizonGlow*vec3(.235,.09,.052);
 float cloudNoise=noise2(vec2(p.x*1.48+t*.013,p.y*3.35+sin(p.x*1.5)*.30));
 float cloudWave=.5+.5*sin(p.y*13.2+p.x*1.85+t*.016+cloudNoise*3.1);
 float cloudMask=smoothstep(.405,.625,cloudNoise+.14*(cloudWave-.5))*smoothstep(-.87,-.13,p.y)*(1.-smoothstep(.10,.47,p.y));
 c=mix(c,vec3(.51,.29,.405),cloudMask*.39);
 float cirrus=smoothstep(.58,.76,cloudNoise+.10*(cloudWave-.5))*smoothstep(-.08,.77,p.y);
 c=mix(c,vec3(.205,.22,.39),cirrus*.15);
 float hazeBreak=.82+.18*sin(p.x*3.2+t*.012+p.y*2.1);
 float hazeA=exp(-pow((p.y+.405+.046*sin(p.x*1.42+t*.017))/.103,2.))*hazeBreak;
 float hazeB=exp(-pow((p.y+.585+.025*sin(p.x*1.9))/.071,2.));
 c=mix(c,vec3(.69,.375,.395),hazeA*.30);c=mix(c,vec3(.49,.305,.405),hazeB*.20);
 float farRidge=ridge(p.x*1.0,.25),nearRidge=farRidge-.105;
 c=mix(c,vec3(.12,.108,.195),1.-smoothstep(-aa,aa,p.y-farRidge));
 c=mix(c,vec3(.066,.075,.148),1.-smoothstep(-aa,aa,p.y-nearRidge));
 vec2 moonPos=vec2(.35,.48),m=p-moonPos;float outer=length(m)-.212,inner=length(m-vec2(.094,.035))-.198;float crescent=max(outer,-inner);
 float moonRadius=length(m);float halo=(1.-smoothstep(0.,.52,moonRadius))+.32*(1.-smoothstep(.018,.075,abs(moonRadius-.273)));c+=vec3(.25,.18,.135)*halo*.23;
 vec3 moonColor=mix(vec3(.865,.775,.70),vec3(1.,.95,.835),smoothstep(-.16,.20,m.x+.06*m.y));
 float moonMask=1.-smoothstep(-aa,aa,crescent);c=mix(c,moonColor,moonMask);
 float crater=(1.-smoothstep(.018,.032,length(m-vec2(-.095,.045))))+.72*(1.-smoothstep(.014,.026,length(m-vec2(-.13,-.055))));c-=moonMask*crater*.032;
 vec2 starCell=floor(p*vec2(31.,23.)),starLocal=fract(p*vec2(31.,23.))-.5;float starHash=h2(starCell);
 float stars=step(.975,starHash)*exp(-dot(starLocal,starLocal)*95.);float twinkle=.73+.27*sin(t*1.22+starHash*6.28318);
 c+=vec3(.69,.74,.95)*stars*twinkle*smoothstep(-.10,.55,p.y);
 float span=aspect+.48,travel=t*.12+span*.52,formation=clamp(aspect/1.2,.72,1.),birdScale=clamp(aspect,.56,1.);
 for(int i=0;i<7;i++){float fi=float(i),rank=ceil(fi*.5),side=mod(fi,2.)*2.-1.;float row=fi==0.?0.:rank;vec2 offset=vec2(-row*.225,side*row*.112)*formation;float size=birdScale*(1.-row*.055);float x=mod(travel+offset.x,2.*span)-span;vec2 center=vec2(x,.13+.025*sin(t*.19)+offset.y);vec2 q=(p-center)/size;float silhouette=0.;if(abs(q.x)<.24&&abs(q.y)<.16){float d=bird(q,t*3.65-rank*.60+side*.28);silhouette=1.-smoothstep(-aa,aa,d);}float edgeFade=smoothstep(-aspect-.12,-aspect+.18,x)*(1.-smoothstep(aspect-.18,aspect+.12,x));silhouette*=edgeFade;c=mix(c,vec3(.014,.022,.05),silhouette);}
 color=vec4(clamp(c,0.,1.),1.);
}