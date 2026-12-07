float axMask(float d,float r,float aa){return 1.-smoothstep(r-aa,r+aa,d);}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);p=rot(PI*.5*(1.-smoothstep(.85,1.15,uResolution.x/uResolution.y)))*p;float aa=2./min(uResolution.x,uResolution.y),t=uTime;
 vec3 c=vec3(.018,.037,.065);c+=vec3(.035,.07,.075)*fb(p*3.);
 for(int k=0;k<3;k++){
 float j=float(k),y=(j-1.)*.52, x=p.x+.12*sin(p.y*3.+j);
 float bend=.075*sin(x*2.4+j*1.7);vec2 q=vec2(x,p.y-y-bend);float f=fract((q.x+.19*j)/.39)-.5;
 float pulseOffset=(fract((q.x-.46*t+.26*j)/2.8+.5)-.5)*15.;float pulse=exp(-pulseOffset*pulseOffset);
 float core=axMask(abs(q.y),.023,aa), sheath=axMask(length(vec2(max(abs(f)-.365,0.)*.39,q.y)),.109,aa)*axMask(abs(f),.44,aa/.39);
 float band=.5+.5*cos(f*40.+q.y*48.);float rim=axMask(abs(abs(q.y)-.085),.008,aa);
 c=mix(c,vec3(.07,.24,.30)+vec3(.11,.32,.35)*band*(.22+.78*rim),sheath*.94);c=mix(c,vec3(.64,.28,.12),core);
 float gap=axMask(abs(abs(f)-.5),.055,aa/.39)*axMask(abs(q.y),.055,aa);
 float node=length(vec2((abs(f)-.5)*.39,q.y));float membrane=axMask(abs(node-.061),.005,aa);c+=vec3(.24,.12,.055)*membrane*.65;
 c+=vec3(.14,.65,1.)*exp(-abs(q.y)*15.)*pulse*.70;c+=vec3(.7,.94,1.)*gap*pulse*1.6;c+=vec3(.13,.57,.84)*membrane*pulse*.8;
 }
 c*=1.-.20*sat(length(p)*.5);color=vec4(clamp(c,0.,1.),1.);
}
