void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float tick=uTime*uBpm/60.;vec3 c=vec3(.018,.021,.038)+vec3(.035,.035,.06)*exp(-dot(p,p)*1.5);float aa=2./min(uResolution.x,uResolution.y);float base=step(abs(p.x),.78)*step(-.66,p.y)*step(p.y,-.53);c=mix(c,vec3(.10,.066,.042)+vec3(.19,.12,.06)*exp(-abs(p.y+.56)*30.),base);
 for(int i=0;i<7;i++){
  float j=float(i),x=(j-3.)*.22;float h=.63-.065*j;vec2 q=p-vec2(x,-.53);float width=.075;
  float box=max(abs(q.x)-width,max(-q.y,q.y-h*2.));float mask=1.-smoothstep(0.,aa,box);
  float phase=fract(tick*.5+j*.19);float amp=exp(-4.*phase);float u=q.y/max(.01,h*2.);
  float standing=pow(.5+.5*cos(PI*u*(2.+mod(j,3.))*2.),2.);float pulse=amp*standing*(.6+.4*sin(tick*6.28318+j));
  vec3 metal=mix(vec3(.19,.12,.055),vec3(.72,.46,.17),exp(-dot(vec2(q.x/width*1.9,0.),vec2(q.x/width*1.9,0.))));
  float slit=1.-smoothstep(.016,.025,abs(q.y-.18));metal=mix(metal,vec3(.045,.04,.035),slit);
  float band=1.-smoothstep(.012,.024,abs(q.y-.06));metal+=band*vec3(.18,.12,.04);c=mix(c,metal+vec3(.80,.37,.12)*pulse*.7,mask);float opening=step(abs(q.x),width*.64)*step(.12,q.y)*step(q.y,.24);float wave=sin(u*PI*(2.+mod(j,3.))*2.)*sin(tick*6.28318+j);c=mix(c,vec3(.018,.035,.055)+vec3(.10,.55,.85)*amp*(.25+.75*abs(wave)),opening);
  float air=exp(-dot(vec2(q.x/(width*.65),0.),vec2(q.x/(width*.65),0.)))*exp(-max(0.,q.y-h*2.)*9.)*step(h*2.,q.y);c+=vec3(.24,.61,.88)*air*amp*.75;float ring=abs(length(vec2(q.x,(q.y-h*2.)*.65))-(.02+.13*phase));c+=vec3(.14,.38,.58)*exp(-ring*80.)*amp*step(h*2.,q.y);float wavefront=abs(length(vec2(q.x,(q.y-h*2.)*.65))-(.04+.24*phase));c+=vec3(.10,.34,.56)*exp(-wavefront*70.)*exp(-2.8*phase)*step(h*2.,q.y);
 }
 color=vec4(clamp(c,0.,1.),1.);
}
