// Original gallery effect. Recursive generalized Koch/Cesaro curve.
float ccCurve(vec2 p, float angle){
 float scale=1.; float ratio=1./(2.+2.*cos(angle));
 vec2 a=vec2(0), b=vec2(ratio,0), c=b+ratio*vec2(cos(angle),sin(angle)), d=vec2(1.-ratio,0), e=vec2(1,0);
 for(int k=0;k<5;k++){
  if(k==4 && uQuality<.5)break;
  float best=seg(p,a,b);vec2 l=a,r=b;float v=seg(p,b,c);if(v<best){best=v;l=b;r=c;}v=seg(p,c,d);if(v<best){best=v;l=c;r=d;}v=seg(p,d,e);if(v<best){l=d;r=e;}
  vec2 axis=(r-l)/ratio, z=p-l; p=vec2(dot(z,axis),dot(z,vec2(-axis.y,axis.x)))/ratio;scale*=ratio;
 }
 return scale*seg(p,vec2(0),vec2(1,0));
}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel); float t=uTime*.18, r=length(p); float angle=.96+.13*sin(t);
 vec2 q=rot(.12*sin(t*.6))*p*.84;float best=10.;
 for(int j=0;j<3;j++){float a=float(j)*2.*PI/3.;vec2 x=rot(a)*q; x=(x-vec2(-.63,-.365))/1.26;best=min(best,ccCurve(x,angle)*1.26);}
 float aa=2./min(uResolution.x,uResolution.y); float core=1.-smoothstep(aa*.45,aa*1.5,best);
 vec3 c=mix(vec3(.018,.035,.066),vec3(.055,.115,.15),exp(-r*r*1.4));
 float halo=exp(-best*21.); c+=halo*vec3(.045,.25,.43);
 float ring=abs(r-.87); c+=vec3(.10,.16,.18)*exp(-ring*180.);
 float spokes=pow(abs(sin(atan(p.y,p.x+1e-8)*18.)),24.);c+=vec3(.10,.18,.22)*spokes*exp(-pow((r-.91)/.025,2.));c+=vec3(.35,.17,.035)*exp(-pow((best-aa*2.5)/(aa*1.5),2.));c=mix(c,vec3(1.,.83,.43),core);
 c+=vec3(.07,.095,.10)*exp(-abs(r-.96)*220.);c+=.012*(noise2(pixel*.38)-.5);color=vec4(clamp(c,0.,1.),1.);
}
