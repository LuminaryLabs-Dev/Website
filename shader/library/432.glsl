// Syncopated mechanical piston ballet; deterministic beat timing, no audio dependency.
float pbBox(vec2 p,vec2 b){vec2 q=abs(p)-b;return length(max(q,0.))+min(max(q.x,q.y),0.);}
float pbMask(float d,float a){return 1.-smoothstep(-a,a,d);}
void mainImage(out vec4 color,in vec2 pixel){vec2 p=uvp(pixel)*mix(.90,1.02,smoothstep(.8,1.2,uResolution.y/uResolution.x));float a=2./min(uResolution.x,uResolution.y);float time=uTime*uBpm/60.;vec3 c=vec3(.025,.031,.040)+.07*exp(-dot(p,p)); c+=vec3(.035,.047,.055)*pow(.5+.5*cos(p.x*18.),4.)*exp(-p.y*p.y);
 for(int i=0;i<5;i++){float k=float(i),x=(k-2.)*.34;float rhythm=cos(2.*PI*(time/(2.+mod(k,3.))+k*.19));float h=.14+.23*rhythm;vec2 q=p-vec2(x,0.);vec3 hue=mix(vec3(.70,.32,.11),vec3(.25,.70,.71),k*.25);
 float body=pbMask(pbBox(q-vec2(0.,-.47),vec2(.13,.28)),a);c=mix(c,vec3(.13,.16,.19)*(.8+.4*cos(q.x*17.)),body);
 float panel=pbMask(pbBox(q-vec2(0.,-.47),vec2(.105,.225)),a); c=mix(c,vec3(.06,.085,.10),panel*.75); float slots=panel*pbMask(abs(fract((q.y+.7)*16.)-.5)-.07,a*5.); c+=vec3(.13,.16,.18)*slots; float rod=pbMask(pbBox(q-vec2(0.,(h-.28)*.5),vec2(.044,(h+.28)*.5)),a);c=mix(c,vec3(.52,.58,.59)*(.75+.25*cos(q.x*65.)),rod);
 float cap=pbMask(pbBox(q-vec2(0.,h),vec2(.14,.068)),a);c=mix(c,hue*(.78+.22*cos(q.x*18.)),cap);
 float groove=pbMask(abs(q.y-h)-.005,a)*pbMask(abs(q.x)-.125,a);c=mix(c,vec3(.12,.14,.15),groove);
 float screw=pbMask(length(vec2(abs(q.x)-.094,q.y+.66))-.014,a); c=mix(c,vec3(.53,.54,.47),screw); float light=exp(-dot(q-vec2(0.,-.55),q-vec2(0.,-.55))*420.);c+=hue*light*(.2+.5*pow(max(rhythm,0.),4.));}
 float upper=pbMask(abs(p.y-.61)-.007,a)*pbMask(abs(p.x)-.91,a); c=mix(c,vec3(.21,.27,.29),upper*.7); float rail=pbMask(abs(p.y+.77)-.025,a)*pbMask(abs(p.x)-.91,a);c=mix(c,vec3(.30,.33,.34),rail);color=vec4(clamp(c,0.,1.),1.);}
