// Silvery anisotropic platelets reveal swirling flow across a rotating disk.
float rsSq(float x){return x*x;}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float r=length(p),a=atan(p.y,p.x+1e-7),t=uTime*.28;float aa=2./min(uResolution.x,uResolution.y);
 vec3 c=mix(vec3(.025,.045,.06),vec3(.09,.13,.15),exp(-dot(p,p)));
 float mask=1.-smoothstep(.78-aa,.78+aa,r);
 float theta=a+3.6*r+.38*sin(5.*a-4.*r+t)+.14*sin(11.*a+8.*r-t*.7)+.21*sin(3.*a+t*.5)*r;
 float glint=pow(abs(cos(theta*2.5-t)),5.);float fine=.5+.5*sin(145.*r+9.*sin(7.*a+10.*r-t));
 fine=mix(.5,fine,smoothstep(.12,.30,r));
 vec3 fluid=mix(vec3(.045,.15,.20),vec3(.68,.79,.81),glint*.85)*(.55+.45*fine);
 fluid+=vec3(.22,.44,.53)*pow(sat(.5+.5*sin(12.*a-18.*r+t)),12.)*.55;
 fluid=mix(vec3(.09,.19,.23),fluid,smoothstep(.045,.17,r));c=mix(c,fluid,mask);c+=vec3(.6,.68,.7)*exp(-rsSq((r-.80)/.008));
 c=mix(c,vec3(.12,.17,.18),1.-smoothstep(.042,.047,r));float tick=pow(abs(cos(a*30.)),28.)*smoothstep(.83,.835,r)*(1.-smoothstep(.86,.865,r));c+=vec3(.22,.32,.32)*tick;
 c+=vec3(.22,.32,.33)*exp(-rsSq((r-.815)/.0035));
 c+=vec3(.19,.25,.26)*exp(-rsSq((r-.055)/.006));color=vec4(clamp(c,0.,1.),1.);
}
