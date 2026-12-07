// Original: twelve-second macro ignition, flame, smoke and cooling ember vignette.
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float aa=2./min(uResolution.x,uResolution.y);float dur=max(uDuration,12.);float t=mod(uTime,dur)*12./dur;float burn=smoothstep(.65,1.7,t)*(1.-smoothstep(7.3,9.0,t));float ember=smoothstep(.65,1.7,t)*(1.-smoothstep(9.,11.1,t));float spent=smoothstep(1.,3.4,t);float cut=1.-smoothstep(11.1,12.,t);float intro=smoothstep(0.,.28,t);
 vec2 a=vec2(-.64,-.91),b=vec2(.06,-.19);vec2 dir=normalize(b-a),perp=vec2(dir.y,-dir.x);vec2 q=vec2(dot(p-a,dir),dot(p-a,perp));float l=length(b-a);
 vec3 c=vec3(.004,.005,.008)+vec3(.064,.024,.010)*exp(-dot(p-vec2(.06,.04),p-vec2(.06,.04))*1.9)*(.15+burn);
 float wood=1.-smoothstep(.050-aa,.050+aa,abs(q.y));wood*=smoothstep(-aa,aa,q.x)*(1.-smoothstep(l-aa,l+aa,q.x));
 float grain=fb(vec2(q.x*23.,q.y*320.));float shade=.32+.68*sqrt(max(0.,1.-pow(abs(q.y)/.050,2.)));vec3 base=mix(vec3(.14,.047,.012),vec3(.85,.52,.22),grain)*shade;float charred=smoothstep(l-.24,l-.05,q.x)*spent;base=mix(base,vec3(.025,.014,.012)*(.7+grain),charred*.97);c=mix(c,base,wood);
 vec2 h=(p-b)*vec2(1.,.82);float r=length(h);float head=1.-smoothstep(.092-aa,.092+aa,r);float speck=noise2(p*260.);vec3 hc=mix(vec3(.24,.025,.012),vec3(.86,.17,.045),speck)*(.43+.57*sqrt(max(0.,1.-pow(r/.092,2.))));hc=mix(hc,vec3(.028,.021,.018)+vec3(.8,.09,.005)*pow(speck,4.)*ember,spent);c=mix(c,hc,head);
 vec2 f=p-b-vec2(0.,.025);float height=.66*burn;float y=f.y/max(height,.01);float wind=.054*sin(y*5.-t*6.)+.027*sin(y*13.+t*8.);float w=.15*sqrt(max(0.,sin(PI*clamp(y,0.,1.))))+.014;float tex=fb(vec2(f.x*22.,f.y*19.-t*3.));float ratio=abs(f.x-wind*y)/w;float flame=(1.-smoothstep(.65,1.06,ratio+.16*(tex-.5)))*smoothstep(-.025,.05,y)*(1.-smoothstep(.84,1.02,y))*burn;
 float hot=exp(-pow(abs(f.x-wind*y)/max(.01,w*.43),2.))*flame;vec3 fc=mix(vec3(2.2,.18,.006),vec3(5.,2.1,.23),hot)*(.7+.4*tex)+vec3(.08,.35,1.6)*exp(-y*y*65.)*flame;c=mix(c,fc,flame);c+=burn*exp(-length(f-vec2(0.,.22))*4.)*vec3(.28,.07,.009);
 float smoke=smoothstep(6.8,8.7,t)*(1.-smoothstep(10.6,11.7,t));float sy=f.y-.12;float sx=f.x-.11*sin(sy*6.-t*1.7)-.08*sy;float mist=exp(-pow(abs(sx)/max(.025,.035+sy*.13),2.))*smoothstep(0.,.15,sy)*(1.-smoothstep(.85,1.24,sy));c+=smoke*mist*vec3(.07,.075,.087)*fb(vec2(sx*19.,sy*16.-t*1.6));c+=ember*head*vec3(.11,.009,.001);
 color=vec4(tone(c*cut*mix(.55,1.,intro)),1.);
}
