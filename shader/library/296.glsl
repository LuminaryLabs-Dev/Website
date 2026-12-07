// Waves travel through the curled cochlear membrane.
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel); float t=uTime*.35; float r=length(p),a=atan(p.y,p.x); vec3 c=vec3(.018,.032,.045)+.032*exp(-r*r*2.);
 for(int i=0;i<4;i++){float theta=a+2.*PI*float(i);float R=.10+.043*theta;float d=abs(r-R);float gate=smoothstep(0.,.18,theta)*(1.-smoothstep(18.5,19.,theta));float wave=.5+.5*sin(theta*5.-t*5.);float aa=2./min(uResolution.x,uResolution.y);float rim=1.-smoothstep(.065-aa,.065+aa,d);vec3 ink=mix(vec3(.10,.36,.49),vec3(.92,.48,.12),wave);c=mix(c,ink*(.38+.62*exp(-d*13.)),gate*rim);float fibers=abs(sin(theta*38.))*R*.026;c+=gate*rim*(1.-smoothstep(.003,.007+aa,fibers))*vec3(.23,.28,.19);float edge=exp(-pow((d-.059)/.009,2.));c+=gate*edge*vec3(.055,.105,.12);c+=gate*exp(-d*45.)*pow(wave,8.)*vec3(.75,.30,.08);}
 float ring=abs(r-.94);c+=.012*vec3(.2,.6,1.)*(1.-smoothstep(.001,.004,abs(fract(r*12.)-.5)));float marks=abs(sin(a*36.))*r;c+=vec3(.20,.28,.30)*(1.-smoothstep(.002,.008,marks))*smoothstep(.91,.93,r)*(1.-smoothstep(.965,.98,r));c+=vec3(.09,.14,.17)*(1.-smoothstep(.002,.006,ring));color=vec4(clamp(c,0.,1.),1.);
}
