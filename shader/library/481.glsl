float sdPad(vec2 p,vec2 b,float r){vec2 q=abs(p)-b+r;return length(max(q,0.))+min(max(q.x,q.y),0.)-r;}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=rot(.25)*uvp(pixel);float aa=2./min(uResolution.x,uResolution.y),t=uTime;vec2 q=p*1.45;vec3 c=vec3(.025,.22,.16)*( .65+.6*noise2(q*65.));
 float body=sdPad(q,vec2(.63,.50),.055);float traces=10.,pads=10.;
 for(int i=0;i<10;i++){float j=float(i),y=(j-4.5)*.091;for(int s=-1;s<=1;s+=2){float side=float(s);vec2 a=vec2(side*.57,y),b=vec2(side*.92,y),d=vec2(side*(1.25+.05*j),y+(j-4.5)*.12);traces=min(traces,min(seg(q,a,b),seg(q,b,d))-.019);pads=min(pads,sdPad(q-vec2(side*.69,y),vec2(.15,.035),.018));}}
 float tm=1.-smoothstep(-aa,aa,traces),pm=1.-smoothstep(-aa,aa,pads);float sheen=.5+.5*sin(q.x*2.+q.y*1.6-t*.5);c=mix(c,vec3(.085,.33,.22),tm);
 vec2 grid=fract((q+vec2(.11,.03))*4.)-.5;float via=length(grid);float viaAllow=step(.57,h2(floor((q+vec2(.11,.03))*4.)))*step(.80,abs(q.x));float ring=(1.-smoothstep(.10,.13,via))*smoothstep(.055,.075,via);float hole=1.-smoothstep(.052,.07,via);c=mix(c,vec3(.68,.53,.20),ring*.85*viaAllow);c=mix(c,vec3(.016,.035,.029),hole*.9*viaAllow);c=mix(c,vec3(.32,.35,.32)+vec3(.44,.43,.31)*sheen,pm);
 for(int k=0;k<4;k++){float x=(float(k)-1.5)*.32;for(int side=-1;side<=1;side+=2){vec2 r=q-vec2(x,float(side)*.83);float cap=1.-smoothstep(-aa,aa,sdPad(r,vec2(.113,.05),.015));float resistor=1.-smoothstep(-aa,aa,sdPad(r,vec2(.075,.052),.012));c=mix(c,vec3(.56,.54,.45)*(.6+.4*sheen),cap);c=mix(c,vec3(.36,.24,.12)+vec3(.10)*sheen,resistor);}}
 float silk=(1.-smoothstep(.005,.012,abs(abs(q.y)-.64)))*(1.-smoothstep(.72,.74,abs(q.x)));c=mix(c,vec3(.55,.62,.49),silk*.72);
 float shadow=1.-smoothstep(.0,.055,sdPad(q-vec2(.025,-.035),vec2(.64,.51),.06));c*=1.-shadow*.55;
 float bm=1.-smoothstep(-aa,aa,body);float bevel=1.-smoothstep(.0,.04,-body);vec3 epoxy=vec3(.065,.074,.077)+noise2(q*140.)*.028+bevel*vec3(.12,.13,.12)*sheen;float stamp=(1.-smoothstep(.004,.009,abs(q.y+.12)))*(1.-smoothstep(.32,.33,abs(q.x)));stamp+=.5*(1.-smoothstep(.006,.012,abs(q.y+.18)))*(1.-smoothstep(.20,.22,abs(q.x)));epoxy+=stamp*.16;c=mix(c,epoxy,bm);
 float dotPin=1.-smoothstep(.046,.049,length(q-vec2(-.48,.35)));c=mix(c,vec3(.64,.63,.55),dotPin);
 c*=1.-.28*sat(dot(p,p)*.26);color=vec4(clamp(c,0.,1.),1.);
}
