// An illustrated laundromat after closing time; the drum rotation is procedural.
float laBox(vec2 p,vec2 c,vec2 b){vec2 q=abs(p-c)-b;return length(max(q,0.))+min(max(q.x,q.y),0.);}
float laMask(float d,float aa){return 1.-smoothstep(-aa,aa,d);}
vec3 laWasher(vec3 c,vec2 p,vec2 pos,float sz,float seed,float t){
 vec2 q=(p-pos)/sz;float aa=2./min(uResolution.x,uResolution.y)/sz;
 if(abs(q.x)>.57||abs(q.y)>.77)return c;
 c=mix(c,vec3(.07,.10,.13),laMask(laBox(q,vec2(.035,-.03),vec2(.48,.69))-.025,aa));
 vec3 shell=mix(vec3(.31,.43,.46),vec3(.84,.87,.79),smoothstep(-.65,.65,q.y));shell*=.94+.06*sin(seed*2.);
 c=mix(c,shell,laMask(laBox(q,vec2(0.),vec2(.46,.66))-.025,aa));
 c=mix(c,vec3(.12,.22,.26),laMask(laBox(q,vec2(0.,.47),vec2(.40,.11)),aa));
 c=mix(c,vec3(.91,.64,.24),laMask(laBox(q,vec2(-.25,.47),vec2(.11,.035)),aa));
 float leds=laMask(laBox(q,vec2(-.25,.47),vec2(.093,.024)),aa)*(1.-smoothstep(.025,.045,abs(fract((q.x+.25)*30.)-.5)));c=mix(c,vec3(.98,.83,.40),leds);
 c=mix(c,vec3(.7,.78,.74),laMask(length(q-vec2(.24,.47))-.064,aa));c=mix(c,vec3(.19,.25,.28),laMask(laBox(rot(seed*.7)*(q-vec2(.24,.47)),vec2(0.,.037),vec2(.012,.024)),aa));
 vec2 z=q-vec2(0.,-.09);float r=length(z);c=mix(c,vec3(.13,.19,.21),laMask(r-.38,aa));
 c=mix(c,vec3(.74,.81,.76),laMask(r-.33,aa));
 c=mix(c,vec3(.04,.10,.16),laMask(r-.28,aa));
 vec2 w=rot(t*(.9+seed*.35)+seed)*z;float a=atan(w.y,w.x);float lumps=noise2(w*15.+seed*3.)*.7+noise2(w*31.-seed*2.)*.3;vec3 cloth=mix(vec3(.11,.39,.48),vec3(.78,.39,.25),smoothstep(.36,.65,lumps+.12*sin(a*3.+r*9.)));
 c=mix(c,cloth,laMask(r-.235,aa));
 c=mix(c,vec3(.64,.86,.88),.30*laMask(r-.28,aa)*smoothstep(.03,.13,z.y));
 float spec=exp(-pow((z.x+.10)/.035,2.))*smoothstep(-.19,-.10,z.y)*(1.-smoothstep(.11,.18,z.y));c+=vec3(.21,.29,.30)*spec*laMask(r-.28,aa);
 return c;
}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float t=uTime*.5,aa=2./min(uResolution.x,uResolution.y);
 vec3 c=mix(vec3(.08,.15,.19),vec3(.27,.35,.33),smoothstep(-.55,.90,p.y));
 float tile=min(abs(fract(p.x*4.+.5)-.5),abs(fract(p.y*4.+.5)-.5));c*=.86+.14*smoothstep(.02,.05,tile);
 float floorMask=1.-smoothstep(-.47-aa,-.47+aa,p.y);float dep=max(.14,-p.y-.34);vec2 fp=vec2(p.x/dep,1./dep);float checker=mod(floor(fp.x*.45)+floor(fp.y*.65),2.);vec3 floorC=mix(vec3(.14,.22,.24),vec3(.32,.39,.35),mix(checker,.5,smoothstep(.35,.75,fwidth(fp.y))));c=mix(c,floorC,floorMask);
 float win=laMask(laBox(p,vec2(0.,.54),vec2(.82,.25)),aa);vec3 glass=mix(vec3(.055,.12,.23),vec3(.19,.33,.44),smoothstep(.30,.75,p.y));c=mix(c,glass,win);
 vec2 rainP=vec2(p.x*27.+p.y*2.,p.y*9.-t*1.6);vec2 ri=floor(rainP);float drop=exp(-pow((fract(rainP.x)-h2(ri))/.075,2.))*smoothstep(.04,.30,fract(rainP.y))*(1.-smoothstep(.45,.95,fract(rainP.y)));c+=vec3(.17,.25,.29)*drop*win;
 float bars=min(abs(p.x),abs(p.y-.54));c=mix(c,vec3(.09,.16,.18),win*(1.-smoothstep(.014,.025,bars)));
 c+=vec3(.09,.075,.035)*floorMask*exp(-dot(p-vec2(0.,-.73),p-vec2(0.,-.73))*5.);
 for(int i=-2;i<=2;i++){float k=float(i);c=laWasher(c,p,vec2(k*.60,-.08),.55,k+3.,t);}
 float trim=laMask(laBox(p,vec2(0.,-.49),vec2(3.,.025)),aa);c=mix(c,vec3(.07,.12,.15),trim);
 float signPanel=laMask(laBox(p,vec2(-1.35,.55),vec2(.26,.13)),aa);c=mix(c,vec3(.09,.15,.18),signPanel);float signDot=laMask(length(p-vec2(-1.47,.55))-.055,aa);c=mix(c,vec3(.81,.50,.20),signDot);
 for(int j=0;j<3;j++){float k=float(j);float line=laMask(laBox(p,vec2(-1.25,.60-k*.045),vec2(.10-.013*k,.010)),aa);c=mix(c,vec3(.58,.65,.61),line*signPanel);}
 float bench=laMask(laBox(p,vec2(1.55,-.27),vec2(.18,.025)),aa);c=mix(c,vec3(.50,.33,.17),bench);
 float legs=laMask(laBox(p,vec2(1.43,-.37),vec2(.015,.10)),aa)+laMask(laBox(p,vec2(1.67,-.37),vec2(.015,.10)),aa);c=mix(c,vec3(.11,.16,.16),sat(legs));
 float light=laMask(laBox(p,vec2(0.,.91),vec2(.52,.034)),aa);c=mix(c,vec3(.96,.87,.60),light);
 c+=vec3(.15,.12,.05)*exp(-dot(p-vec2(0.,.82),p-vec2(0.,.82))*3.);c+=vec3(.09,.07,.025)*floorMask*exp(-pow(p.x/.55,2.)-pow((p.y+.82)/.23,2.));c*=1.-.20*smoothstep(.45,1.9,length(p));c*=.97+.03*noise2(pixel*.7);color=vec4(c,1.);
}
