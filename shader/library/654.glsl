float dyStroke(float d,float w,float aa){return 1.-smoothstep(w,w+aa,abs(d));}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel); float aa=2./min(uResolution.x,uResolution.y),t=uTime*.23;
 vec3 c=vec3(.024,.041,.055)+.035*exp(-dot(p,p)*1.4);
 vec2 q=p*1.09;float frame=max(abs(q.x),abs(q.y));
 float paper=(1.-smoothstep(.88,.90,frame));
 float shadow=1.-smoothstep(.90,.99,max(abs(q.x-.025),abs(q.y+.035)));c*=1.-.48*shadow;
 c=mix(c,vec3(.018,.078,.095)+vec3(.035,.055,.045)*exp(-dot(q-vec2(-.3,.45),q-vec2(-.3,.45))*2.),paper);
 for(int k=0;k<5;k++){
  float z=exp2(float(k)),w=.024/(1.+.58*float(k));
  vec2 g=q*z,cell=floor(g),f=fract(g)-.5;
  float d=abs(abs(f.x)+abs(f.y)-.47)/z;
  float mask=dyStroke(d,w/z,aa*.55)*paper;
  float relief=dyStroke(d+w/z*.65,w/z*.35,aa*.55)*paper;
  float pulse=.5+.5*cos(t*2.-float(k)*.84+dot(cell,vec2(.43,.29))/z);
  vec3 hue=mix(vec3(.18,.57,.61),vec3(.94,.58,.24),pulse);
  c=mix(c,hue,mask*(.97-.17*float(k)));c+=hue*relief*.12/(1.+float(k));
  float node=length(f)/z; c+=hue*.16*dyStroke(node, .035/z,aa)*paper;
 }
 c=mix(c,vec3(.72,.43,.18),dyStroke(frame-.925,.008,aa));
 c+=vec3(.12,.065,.022)*exp(-abs(frame-.925)*65.);c=mix(c,vec3(.32,.16,.06),dyStroke(frame-.955,.003,aa)); c*=.94+.06*noise2(pixel*.6); color=vec4(clamp(c,0.,1.),1.);
}
