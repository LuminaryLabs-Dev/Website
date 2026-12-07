void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);vec2 axes=vec2(1.36,.73);float aspect=uResolution.x/uResolution.y; if(aspect<1.)p=vec2(p.y,-p.x);float fit=max(1.,1.46/max(aspect,1./aspect));p*=fit;float aa=2.*fit/min(uResolution.x,uResolution.y);
 float e=length(p/axes);vec3 c=mix(vec3(.025,.045,.065),vec3(.012,.020,.028),smoothstep(.97,1.03,e));
 vec2 inv=1./(axes*axes);float phase=uTime*.12;
 for(int k=0;k<9;k++){
  if(uQuality<.5 && k>5)break;
  float a=phase+float(k)*.075;vec2 x=axes*vec2(cos(a),sin(a));vec2 inward=-normalize(x*inv);vec2 v=rot(.52+.14*sin(phase*.8)+.045*(float(k)-4.))*inward;
  for(int j=0;j<7;j++){
   float tt=-2.*dot(x*inv,v)/max(.00001,dot(v*inv,v));vec2 y=x+max(0.,tt)*v;float d=seg(p,x,y);
   float line=1.-smoothstep(aa*.35,aa*1.45,d);float halo=exp(-d*46.);
   vec3 ink=mix(vec3(.10,.62,.86),vec3(.98,.58,.19),float(k)/8.);float pulse=exp(-seg(p,x+v*tt*fract(uTime*.27+float(j)*.13),x+v*tt*fract(uTime*.27+float(j)*.13))*52.);c+=ink*(line*.30+halo*.027+pulse*.16);
   vec2 n=normalize(y*inv);v=reflect(v,n);x=y;
  }
 }
 float tick=1.-smoothstep(.01,.025,abs(sin(atan(p.y/axes.y,p.x/axes.x)*24.)));c+=vec3(.25,.32,.29)*tick*(1.-smoothstep(.012,.04,abs(e-1.05)));
 c+=vec3(.015,.028,.035)*exp(-3.*e*e);
 float rim=1.-smoothstep(.004,.004+aa,abs(e-1.));c+=rim*vec3(.64,.81,.77);
 float f=sqrt(axes.x*axes.x-axes.y*axes.y);float spot=min(length(p-vec2(f,0)),length(p+vec2(f,0)));c+=vec3(.9,.56,.15)*exp(-spot*60.);
 color=vec4(clamp(c,0.,1.),1.);
}
