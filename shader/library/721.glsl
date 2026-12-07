// Ikeda return map: stable nonlinear orbit with a traveling luminance accent, not persistent feedback.
void mainImage(out vec4 color,in vec2 pixel){
 vec2 v=uvp(pixel);float t=uTime*.19;vec2 p=rot(.10*sin(t))*v*1.57+vec2(.63,-.48);vec2 z=vec2(.13,.21);vec3 c=vec3(.004,.011,.020);float d=100.,density=0.,pulse=0.;int n=uQuality>.5?220:160;
 if(abs(p.x-.63)<1.22&&abs(p.y+.48)<1.56)for(int i=0;i<220;i++){if(i>=n)break;float a=.4-6./(1.+dot(z,z));z=vec2(1.,0.)+.90*rot(a)*z;if(i>20){vec2 q=p-z;float h=dot(q,q);d=min(d,h);float w=max(0.,1.-h*520.);density+=w; pulse+=w*max(0.,cos(float(i)*.12-uTime*1.2));}}
 c+=vec3(.025,.20,.15)*min(density*.45,1.);c+=vec3(.16,.62,.47)*exp(-d*6100.);c+=vec3(.46,.20,.045)*min(pulse*.5,1.);float grid=min(abs(fract(p.x*4.+.5)-.5),abs(fract(p.y*4.+.5)-.5));c+=vec3(.003,.008,.012)*(1.-smoothstep(.008,.030,grid));float axis=min(abs(p.x),abs(p.y));c+=vec3(.007,.018,.024)*(1.-smoothstep(.003,.012,axis));c*=.72+.28*exp(-dot(v,v)*.25);color=vec4(tone(c),1.);
}
