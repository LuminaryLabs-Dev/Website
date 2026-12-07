float rdCloud(vec2 p,float t){
 vec2 q=rot(-.35)*p-vec2(.12*sin(t*.15),.08);
 float body=exp(-dot(q*vec2(1.6,2.8),q*vec2(1.6,2.8))*2.);
 vec2 h=q-vec2(-.23,-.27);float a=atan(h.y,h.x+1.e-7);float r=length(h);
 float hook=exp(-pow(abs(r-.19-.035*sin(a*2.))/.065,2.))*smoothstep(-.95,.15,sin(a+.4));
 return sat((body*.94+hook*.67)*(.65+.65*fb(q*8.+vec2(t*.035,0.))));
}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float aa=2./min(uResolution.x,uResolution.y),r=length(p),t=uTime;float a=atan(p.y,p.x+.00001);
 vec3 c=vec3(.014,.027,.037);float disk=1.-smoothstep(.89,.9,r);
 float topo=exp(-abs(sin(noise2(p*4.)*38.))*12.);float roads=exp(-abs(sin(p.x*16.+.3*sin(p.y*6.)))*50.)+exp(-abs(sin(p.y*14.))*55.);
 c+=disk*vec3(.018,.038,.039)*(1.+roads*.55+topo*1.5);
 float f=rdCloud(p,t);float band=(floor(f*9.)+smoothstep(.38,.62,fract(f*9.)))/9.;vec3 echo=mix(vec3(.025,.28,.22),vec3(.66,.94,.16),smoothstep(.07,.55,band));echo=mix(echo,vec3(1.,.58,.06),smoothstep(.48,.72,band));echo=mix(echo,vec3(.95,.06,.12),smoothstep(.68,.9,band));
 float phase=mod(t*.72-a,2.*PI);float sweep=exp(-phase*1.7)*smoothstep(0.,.05,phase)+exp(-pow(min(phase,2.*PI-phase)*18.,2.));sweep=min(sweep,1.);c=mix(c,echo,disk*smoothstep(.10,.21,f)*(.56+.44*sweep));
 float ring=1.-smoothstep(aa,aa*2.,abs(fract(r*5.+.5)-.5)/5.);float cross=1.-smoothstep(aa*.5,aa*1.5,min(abs(p.x),abs(p.y)));c+=disk*vec3(.12,.25,.25)*(ring*.45+cross*.45);c+=disk*vec3(.12,.65,.61)*exp(-abs(sin((a-t*.72)*.5))*100.)*.65;
 float ticks=step(.85,cos(a*72.))*exp(-abs(r-.94)*110.);c+=vec3(.25,.44,.46)*ticks;float rangeMarks=exp(-abs(r-.965)*150.)*step(.9,cos(a*8.));c+=vec3(.45,.66,.65)*rangeMarks;c+=vec3(.20,.45,.46)*exp(-abs(r-.91)*120.);color=vec4(clamp(c,0.,1.),1.);
}
