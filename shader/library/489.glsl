float pgM(float d,float a){return 1.-smoothstep(-a,a,d);}
float pgBox(vec2 q,vec2 b){vec2 d=abs(q)-b;return length(max(d,0.))+min(max(d.x,d.y),0.);}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float aa=2./min(uResolution.x,uResolution.y);float t=uTime;
 vec3 c=vec3(.027,.021,.035);float floor=step(p.y,-.32);c=mix(c,vec3(.13,.08,.055)*(.65+.35*cos(p.x*22./max(.16,-p.y+.12))),floor);
 c+=vec3(.15,.09,.045)*exp(-pow(abs((p.y+.32)/.015),2.))*exp(-p.x*p.x*2.);float stage=pgM(pgBox(p,vec2(.83,.83)),aa);c=mix(c,vec3(.12,.033,.052),stage*(1.-floor));float curtain=pow(abs(.5+.5*cos(p.x*31.)),2.);c+=vec3(.23,.032,.045)*curtain*stage*(1.-floor)*smoothstep(.40,.83,abs(p.x));
 float beam=exp(-pow(abs((p.x-.16*p.y)/max(.06,.26+.12*(.7-p.y))),2.))*smoothstep(-.7,.65,p.y);c+=vec3(.12,.08,.055)*beam;
 vec2 q=p-vec2(.08*sin(t*.4),.13+.035*sin(t*.7));q=rot(.1*sin(t*.6))*q;
 float head=length(q*vec2(1.,.91))-.21;float hair=length((q-vec2(0,.085))*vec2(.96,1.25))-.20;head=min(head,hair);float neck=pgBox(q+vec2(0,.25),vec2(.065,.10));float body=length((q+vec2(0,.47))*vec2(.78,1.22))-.29;float silhouette=min(head,min(neck,body));float ghost=pgM(silhouette,aa);float edge=exp(-abs(silhouette)*45.);float eyes=exp(-length((vec2(abs(q.x),q.y)-vec2(.075,.025))*vec2(1.,2.6))*46.);float nose=exp(-dot((q-vec2(.008,-.032))*vec2(23.,12.),(q-vec2(.008,-.032))*vec2(23.,12.)));float mouth=exp(-length((q+vec2(0,.103))*vec2(.7,3.))*48.);float fold=.6+.4*cos(q.x*27.+3.*sin(q.y*9.));fold=mix(fold,.75+.25*cos(q.x*34.+q.y*12.),smoothstep(-.25,.0,q.y));float g=ghost*(.20+.30*exp(-dot(q,q)*12.)+.15*fold)+.42*edge;
 c+=vec3(.17,.76,.77)*g*(.76+.2*sin(t*1.1));c-=vec3(.045,.15,.16)*(eyes+.7*mouth)*ghost;c+=vec3(.10,.34,.33)*nose*ghost;
 float glass=pgM(pgBox(vec2(p.x+.24*p.y,p.y),vec2(.48,.65)),aa);float frame=pgM(abs(pgBox(vec2(p.x+.24*p.y,p.y),vec2(.48,.65)))-.004,aa);c+=vec3(.015,.038,.043)*glass+vec3(.20,.28,.30)*frame*.24;float flare=exp(-pow(abs((p.x+.24*p.y+.38)/.018),2.))*glass;c+=vec3(.06,.12,.13)*flare;float foot=exp(-pow(abs((p.y+.70)/.035),2.))*exp(-pow(abs(p.x/.55),4.));c+=vec3(.22,.13,.045)*foot;
 color=vec4(clamp(c,0.,1.),1.);
}
