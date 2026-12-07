float inkMask(float d,float aa){return 1.-smoothstep(0.,aa,d);}
float inkBox(vec2 p,vec2 b,float r){vec2 q=abs(p)-b+r;return length(max(q,0.))+min(max(q.x,q.y),0.)-r;}
float inkLeaf(vec2 p,vec2 a,vec2 b,float w){vec2 d=b-a;float h=clamp(dot(p-a,d)/max(dot(d,d),.0001),0.,1.);return length(p-a-d*h)-w*sin(PI*h);}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float aa=2./min(uResolution.x,uResolution.y);float phase=fract(uTime/max(uDuration,1.));
 vec3 c=vec3(.145,.085,.048)+.052*noise2(vec2(p.x*3.,p.y*45.));
 vec2 q=p-vec2(.18,.01);float shadow=inkMask(inkBox(q-vec2(.035,-.04),vec2(.64,.79),.04),aa*3.);c*=1.-.4*shadow;
 float paper=inkMask(inkBox(q,vec2(.62,.77),.025),aa);c=mix(c,vec3(.90,.84,.69)+.035*(noise2(pixel*.65)-.5)-.045*abs(q.y),paper);
 vec2 s=p-vec2(-.64,-.43);float stone=inkMask(inkBox(s,vec2(.22,.25),.055),aa);c=mix(c,vec3(.10,.115,.125)+.035*noise2(s*38.),stone);
 float r=length(s*vec2(1.,1.22));c=mix(c,vec3(.23,.26,.26),inkMask(abs(r-.146)-.012,aa)*stone);float well=inkMask(r-.135,aa);c=mix(c,vec3(.018,.026,.03)+vec3(.045,.07,.08)*exp(-abs(r-.07)*40.)*(.5+.5*sin(32.*r-phase*6.2831853*15.)),well);
 float reveal=smoothstep(.10,.68,phase),fade=1.-smoothstep(.88,1.,phase);float grain=.85+.15*noise2(q*115.);
 vec3 ink=vec3(.045,.06,.045);
 for(int i=0;i<3;i++){
  float j=float(i);vec2 A=vec2(-.25+.20*j,-.58),B=vec2(-.38+.29*j,.52-.10*j);float pr=clamp(reveal*1.6-j*.15,0.,1.);
  float d=seg(q,A,mix(A,B,pr));float stemH=sat(dot(q-A,B-A)/dot(B-A,B-A));float nodes=.85+.15*cos(stemH*31.4);float stroke=inkMask(d-(.021-.004*j)*(1.-.50*stemH)*nodes,aa)*step(.001,pr)*fade*paper;
  c=mix(c,ink,stroke*grain);
  for(int k=0;k<4;k++){float m=float(k);vec2 a=mix(A,B,.28+.18*m);float leafProg=clamp(reveal*2.-.44-.2*m-.14*j,0.,1.);float side=mod(m+j,2.)*2.-1.;vec2 b=a+vec2(side*(.20+.025*m),.10+.032*m);float leaf=inkMask(inkLeaf(q,a,mix(a,b,leafProg),.037)-.001,aa)*step(.001,leafProg)*fade*paper;c=mix(c,mix(ink,vec3(.14,.19,.12),m*.11),leaf*grain);c=mix(c,vec3(.32,.36,.24),inkMask(seg(q,a,mix(a,b,leafProg))-.002,aa)*leaf*.40);}
 }
 float seal=inkMask(inkBox(q-vec2(.43,-.55),vec2(.075),.004),aa)*smoothstep(.68,.81,phase)*fade*paper;c=mix(c,vec3(.67,.12,.08),seal);float marks=step(.50,fract((q.x+q.y)*38.))*step(.42,fract(q.y*30.));c=mix(c,vec3(.90,.74,.56),seal*marks*.82);
 vec2 B=mix(vec2(-.64,-.40),vec2(-.03,.36),smoothstep(.03,.26,phase));B=mix(B,vec2(.57,.62),smoothstep(.40,.72,phase));B=mix(B,vec2(-.64,-.40),smoothstep(.88,1.,phase));vec2 A=B+vec2(-.27,.46);float brush=inkMask(seg(p,A,B)-.019,aa);c=mix(c,vec3(.43,.26,.10)+.1*noise2(p*100.),brush);c=mix(c,vec3(.72,.51,.22),inkMask(seg(p,mix(A,B,.82),mix(A,B,.96))-.020,aa));c=mix(c,vec3(.075,.05,.038),inkMask(seg(p,B,B+vec2(.027,-.065))-.016,aa));
 color=vec4(clamp(c,0.,1.),1.);
}
