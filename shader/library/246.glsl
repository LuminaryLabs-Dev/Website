// Stylized gel electrophoresis: molecular-weight bands separate at different speeds.
void mainImage(out vec4 color,in vec2 px){
 vec2 p=uvp(px),q=p/vec2(1.04,.93);float a=2./min(uResolution.x,uResolution.y),t=fract(uTime/24.);
 vec3 c=vec3(.015,.022,.038)+.026*exp(-dot(p,p));
 float plate=1.-smoothstep(0.,a,max(abs(q.x)-.92,abs(q.y)-.94));
 c=mix(c,vec3(.025,.055,.09)+.022*fb(q*5.),plate);
 float x=(q.x+.88)*5.1,lane=floor(x),u=fract(x)-.5;
 float well=(1.-smoothstep(.28,.31,abs(u)))*(1.-smoothstep(.045,.05,abs(q.y-.79)));
 float band=0.;for(int i=0;i<6;i++){float k=float(i),seed=h2(vec2(lane,k+19.));float y=.70-(.16+.145*k)*(.42+1.26*t)-.035*k+.055*seed;float w=.011+.014*seed+.007*t;float strength=lane==0.?1.:.18+.82*seed;band+=exp(-pow(abs(q.y-y)/w,2.))*strength;}
 band*=smoothstep(0.,.07,t)*(1.-smoothstep(.90,1.,t));band*=exp(-pow(abs(u)/.27,6.))*step(0.,lane)*step(lane,8.);
 c+=plate*(vec3(.10,.65,.98)*band+vec3(.4,.75,1.)*well*.26);
 c+=plate*.014*noise2(q*160.);float scan=exp(-abs(q.y-(.85-1.7*t))*55.);c+=plate*vec3(.012,.055,.075)*scan;float guide=1.-smoothstep(.001,.004,abs(fract(q.y*5.)-.5)/5.);c+=plate*vec3(.018,.035,.046)*guide;float edge=abs(max(abs(q.x)-.92,abs(q.y)-.94));c+=vec3(.10,.22,.29)*exp(-edge*110.);
 color=vec4(clamp(c,0.,1.),1.);
}
