// Spectral stress fringes spread from two compression points as load varies.
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float aa=2./min(uResolution.x,uResolution.y),t=uTime*.6;
 vec2 q=p/vec2(.88,.68);float plate=max(abs(q.x),abs(q.y))-1.;
 vec3 c=vec3(.024,.041,.053)*(1.+.7*exp(-dot(p,p)));float stress=0.;vec2 axis=vec2(0.,.52);
 for(int i=0;i<2;i++){vec2 d=p-axis*float(2*i-1);float r2=dot(d,d)+.025;stress+=abs(2.*d.x*d.y)/pow(r2,1.5);}
 float load=1.65+.48*sin(t*.75);float phase=stress*load;vec3 fphase=phase*vec3(4.5,5.4,6.7);vec3 attenuation=exp(-.10*fwidth(fphase)*fwidth(fphase));vec3 fringe=.5-.5*cos(fphase)*attenuation;fringe=mix(fringe,vec3(dot(fringe,vec3(.3,.5,.2))),.20);
 float mask=1.-smoothstep(-aa,aa,plate);c=mix(c,vec3(.022,.035,.07)+fringe*.70,mask);
 c+=vec3(.22,.33,.37)*exp(-abs(plate)*150.);c+=vec3(.13,.19,.22)*exp(-abs(plate-.045)*90.);
 for(int i=0;i<2;i++){vec2 d=p-axis*float(2*i-1);float rr=length(d);c=mix(c,vec3(.20,.24,.25),1.-smoothstep(.074,.074+aa,rr));c=mix(c,vec3(.72,.77,.75)*(1.-.45*smoothstep(.0,.055,rr)),1.-smoothstep(.055,.055+aa,rr));}
 color=vec4(clamp(c,0.,1.),1.);
}
