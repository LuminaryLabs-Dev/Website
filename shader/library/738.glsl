// A luminous map of frequency locking in a driven circle map.
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel),a=p; if(uResolution.y>uResolution.x)a=vec2(p.y,-p.x);
 vec2 uv=a/vec2(1.65,.82)*.5+.5;
 float f=clamp(uv.x,0.,1.),k=clamp(uv.y,0.,1.)*1.25, x=.17, drift=0.;
 for(int i=0;i<80;i++){float d=f-k*sin(2.*PI*x)/(2.*PI);x=fract(x+d);if(i>=24)drift+=d;}
 float rate=drift/56.,best=1.,order=1.;
 for(int n=1;n<=9;n++){float den=float(n),e=abs(rate-round(rate*den)/den);if(e<best-.0003){best=e;order=den;}}
 float lock=exp(-best*270.);vec3 ink=mix(vec3(.035,.10,.17),mix(vec3(.10,.73,.80),vec3(.98,.37,.12),clamp(rate,0.,1.))*.8+.08,lock);
 ink*=.28+.72/(1.+.22*(order-1.));float grid=pow(.5+.5*cos(uv.x*2.*PI*10.),80.)+pow(.5+.5*cos(uv.y*2.*PI*5.),80.);
 ink+=.045*grid;float scan=exp(-pow(abs(uv.y-.5-.4*sin(uTime*.23))*45.,2.));ink+=scan*vec3(.045,.15,.18);
 float border=1.-smoothstep(.001,.005,min(min(uv.x,1.-uv.x),min(uv.y,1.-uv.y)));ink=mix(ink,vec3(.42,.53,.57),border*.65);float m=step(0.,uv.x)*step(uv.x,1.)*step(0.,uv.y)*step(uv.y,1.);vec3 bg=vec3(.019,.028,.041)+.025*exp(-dot(p,p));color=vec4(mix(bg,ink,m),1.);
}
