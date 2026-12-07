// Original: exact sine-Gordon breather, rendered as a phase-space ribbon instrument.
float sg(float x,float t){float w=.62;float k=sqrt(1.-w*w);return 4.*atan(k*sin(w*t)/(w*cosh(k*x)));}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float aa=2./min(uResolution.x,uResolution.y);float t=uTime*1.6;
 float wide=smoothstep(1.,1.7,uResolution.x/uResolution.y);vec2 v=p/vec2(mix(.92,1.34,wide),1.);
 vec3 c=mix(vec3(.005,.012,.025),vec3(.021,.043,.072),exp(-dot(v,v)*2.2));
 float border=max(abs(v.x)-.94,abs(v.y)-.91);c+=vec3(.017,.034,.047)*exp(-abs(border)*175.);
 for(int j=0;j<25;j++){
  float k=float(j)/24.;float y0=mix(.53,-.53,k);float x=(v.x+.13*(k-.5))*5.1;
  float phase=t-4.8*k+1.4;float y=y0+.092*sg(x,phase);float d=abs(v.y-y);float mask=1.-smoothstep(.70,.93,abs(v.x));
  vec3 ink=mix(vec3(.025,.42,1.1),vec3(1.20,.33,.055),k);float core=1.-smoothstep(aa*.32,aa*1.20,d);
  float bright=.68+.32*cos(phase*.62);c+=mask*ink*bright*(.045*exp(-d*65.)+.95*core);
 }
 float center=sg(v.x*5.1,t+1.4-2.4);float d=abs(v.y-.092*center);float mid=exp(-v.x*v.x*5.);c+=exp(-d*38.)*mid*vec3(.08,.34,.35);
 vec2 g=abs(fract(v*vec2(10.,8.)+.5)-.5);float tick=(1.-smoothstep(.015,.04,g.x))*step(.84,abs(v.y))*step(abs(v.y),.90);c+=vec3(.12,.19,.22)*tick*.4;
 color=vec4(tone(c),1.);
}
