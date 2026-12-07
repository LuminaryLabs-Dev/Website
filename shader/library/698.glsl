// Viscous Burgers traveling-wave profiles, composed as an animated print.
float shock(float x,float v,float nu){return v*tanh(-v*x/(2.*nu));}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float aspect=uResolution.x/uResolution.y; p.x/=max(1.,aspect);float aa=2./min(uResolution.x,uResolution.y);float t=uTime*.28;
 vec3 c=vec3(.035,.058,.082);float border=1.-smoothstep(.0,aa*1.5,abs(max(abs(p.x),abs(p.y))-.91));c+=border*vec3(.19,.29,.30);
 for(int i=0;i<7;i++){float k=float(i),y=-.72+k*.24;float x0=.34*sin(t+k*.63);float v=.65+.12*sin(k*1.4);float nu=.044+.027*k;float f=shock(p.x-x0,v,nu);float d=abs(p.y-y-f*.105);float line=(1.-smoothstep(aa*.5,aa*2.,d))*step(abs(p.x),.88);float band=(1.-smoothstep(.86,.88,abs(p.x)))*exp(-pow(abs(p.y-y)/.105,4.));vec3 ink=mix(vec3(.04,.44,.52),vec3(.98,.42,.16),smoothstep(-.7,.7,f));c=mix(c,ink*.43,band*.8);c+=ink*line*.9;float steep=1.-pow(abs(tanh(v*(p.x-x0)/(2.*nu))),2.);c+=vec3(.95,.76,.35)*steep*band*.29;float d2=abs(p.y-y-f*.105-.012);c+=ink*.22*exp(-d2*140.)*step(abs(p.x),.88);}
 float grid=(1.-smoothstep(.003,.009,abs(fract(p.x*10.+.5)-.5)))*step(abs(p.x),.88)*step(abs(p.y),.88);c+=vec3(.11,.15,.16)*grid;float tick=(1.-smoothstep(.04,.12,abs(fract(p.x*10.+.5)-.5)))*(1.-smoothstep(.014,.028,abs(abs(p.y)-.90)));c+=tick*vec3(.50,.65,.63);c+=.013*noise2(pixel*.7);c*=.82+.18*exp(-dot(p,p)*.5);color=vec4(clamp(c,0.,1.),1.);
}
