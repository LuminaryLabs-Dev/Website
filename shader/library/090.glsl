float roundBox90(vec2 p,vec2 b,float r){vec2 d=abs(p)-b+r;return length(max(d,0.))+min(max(d.x,d.y),0.)-r;}
float screen90(vec2 p,mat2 plate,float density,float frequency){vec2 cell=fract(plate*p*frequency)-.5;float d=length(cell);float radius=.468*sqrt(clamp(density,0.,1.));float aa=max(2.*frequency/max(1.,min(uResolution.x,uResolution.y)),.004);return (1.-smoothstep(radius-aa,radius+aa,d))*step(.012,density);}
float register90(vec2 p,float size){vec2 v=p-vec2(.79);float d=length(v);float ring=1.-smoothstep(.003,.008,abs(d-size));float crossX=1.-smoothstep(.0025,.0055,abs(v.y));crossX*=1.-smoothstep(size*1.35,size*1.55,abs(v.x));float crossY=1.-smoothstep(.0025,.0055,abs(v.x));crossY*=1.-smoothstep(size*1.35,size*1.55,abs(v.y));return max(ring,max(crossX,crossY));}
float ribbon90(vec2 p,float halfLength,float halfWidth){vec2 d=vec2(abs(p.x)-halfLength,abs(p.y)-halfWidth);return length(max(d,0.))+min(max(d.x,d.y),0.);}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float aspect=uResolution.x/uResolution.y;vec2 q=p*vec2(min(1.,1./aspect),min(1.,aspect));float t=uTime;float pressure=.5+.5*sin(t*.48+.7);
 float grainA=noise2(pixel*.24);vec3 paper=vec3(.949,.916,.831);paper*=.989+.035*(grainA-.5);
 float page=roundBox90(q,vec2(.875),.018);paper*=1.-.032*exp(-max(page,0.)*30.);float frame=1.-smoothstep(.002,.007,abs(page));paper=mix(paper,vec3(.40,.34,.25),frame*.30);
 vec2 c=rot(.255+.026*sin(t*.17))*(q-vec2(.155,.125)-vec2(.070*sin(t*.24),.032*cos(t*.19)));float ca=atan(c.y,c.x);float cr=length(vec2(c.x*.94,c.y*1.09));float cR=.478+.020*sin(3.*ca+.35)+.010*sin(7.*c.x+1.4*c.y);float cd=abs(cr-cR)-.105;
 vec2 m=rot(-.345+.022*sin(t*.14+1.1))*(q-vec2(-.18,-.075)-vec2(-.055*cos(t*.21+1.2),.050*sin(t*.18)));float ma=atan(m.y,m.x);float mr=length(m);float mR=.452+.049*cos(5.*ma+.026*sin(t*.18))+.012*cos(10.*ma);float md=mr-mR;
 vec2 y=rot(.075+.018*cos(t*.18+2.))*(q-vec2(.035,-.235)-vec2(.035*sin(t*.17+2.2),-.040*cos(t*.22)));float yc=.071*sin(3.05*y.x+.34)+.021*sin(6.2*y.x-1.8*y.x);float yd=ribbon90(vec2(y.x,y.y-yc),.535,.142);
 float shapeAA=2./max(1.,min(uResolution.x,uResolution.y));float ac=shapeAA,am=shapeAA,ay=shapeAA;float cm=1.-smoothstep(-ac,ac,cd);float mm=1.-smoothstep(-am,am,md);float ym=1.-smoothstep(-ay,ay,yd);
 float dc=cm*(.77+.13*sin(7.*c.x+3.*c.y))*(.90+.10*pressure);float dm=mm*(.76+.14*cos(7.*ma+mr*8.))*(.90+.10*pressure);float dy=ym*(.77+.13*sin(8.*y.x+4.*y.y))*(.90+.10*pressure);
 const mat2 plateC=mat2(.9659258,.2588190,-.2588190,.9659258);const mat2 plateM=mat2(.5,.8660254,-.8660254,.5);const mat2 plateY=mat2(.9998477,.0174524,-.0174524,.9998477);float frequency=mix(39.,49.,uQuality);
 float inkC=screen90(p,plateC,dc,frequency);float inkM=screen90(p,plateM,dm,frequency);float inkY=screen90(p,plateY,dy,frequency);
 vec3 absorption=inkC*vec3(1.30,.15,.055)+inkM*vec3(.075,1.25,.16)+inkY*vec3(.095,.17,1.22);vec3 printColor=paper*exp(-absorption);
 float cLine=1.-smoothstep(.003,.010,abs(cd+.055));float mLine=1.-smoothstep(.003,.010,abs(md+.085));float yLine=1.-smoothstep(.003,.010,abs(yd+.065));printColor=mix(printColor,vec3(.055,.34,.39),cLine*.13);printColor=mix(printColor,vec3(.43,.07,.20),mLine*.12);printColor=mix(printColor,vec3(.57,.34,.035),yLine*.12);
 float edge=1.-smoothstep(.002,.007,abs(max(abs(q.x),abs(q.y))-.835));printColor=mix(printColor,vec3(.27,.23,.17),edge*.58);
 vec2 aq=abs(q);float reg=register90(aq,.022);printColor=mix(printColor,vec3(.16,.15,.13),reg*.76);

 color=vec4(clamp(printColor,0.,1.),1.);
}
