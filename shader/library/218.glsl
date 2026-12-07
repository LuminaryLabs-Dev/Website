// Layered cut-paper apertures open onto a distant sun.
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float t=uTime*.23;
 vec3 c=mix(vec3(.075,.20,.26),vec3(.70,.33,.085),exp(-dot(p,p)*1.6));
 float sun=length(p-vec2(.06*sin(t),.04));c=mix(c,vec3(.98,.78,.39),1.-smoothstep(.135,.145,sun));
 for(int i=0;i<7;i++){
  float j=float(i),s=2.15-j*.25;vec2 q=(p+vec2(.035*sin(t+j*.30),.025*cos(t+j*.30)))*s;
  q=rot(j*.055+.04*sin(t+j*.5))*q;float r=length(q),a=atan(q.y,q.x+1e-7);
  float aperture=.54+.065*cos(a*6.+j*.26)+.018*cos(a*12.);
  float d=r-aperture;float aa=max(.002,fwidth(d));float cut=smoothstep(-aa,aa,d);vec3 paper=mix(vec3(.53,.32,.16),vec3(.075,.22,.29),j/6.);
  float rim=exp(-abs(d)*110.);paper+=rim*vec3(.27,.30,.22);paper*=.89+.11*noise2(q*45.);paper+=vec3(.03,.06,.07)*(.5+.5*sin(a*6.+j*.26))*exp(-max(d,0.)*8.);
  c*=1.-(.26+.20*sat(.5+.5*sin(a+.7)))*exp(-max(-d,0.)*26.)*(1.-cut);c=mix(c,paper,cut);
 }
 c*=1.-.32*sat(dot(p,p)*.22);color=vec4(clamp(c,0.,1.),1.);
}
