void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel),q=p+vec2(.020*sin(4.*p.y+uTime*.5),.018*sin(3.*p.x-uTime*.4));
 vec2 g=q*4.,f=fract(g)-.5;float d=10.,a=0.;
 for(int j=0;j<2;j++)for(int i=0;i<2;i++){vec2 c=vec2(float(i)-.5,float(j)-.5);vec2 v=f-c;float k=abs(length(v)-.71);if(k<d){d=k;a=atan(v.y,v.x);}}
 float aa=2.5/min(uResolution.x,uResolution.y)*4.;float dash=1.-smoothstep(.33,.44,abs(fract(a*3.82+.5)-.5));float stitch=(1.-smoothstep(.025,.025+aa,d))*dash;
 vec3 cloth=mix(vec3(.021,.046,.09),vec3(.055,.15,.23),.5+.5*sin(q.x*4.+q.y*3.+uTime*.24));
 float freq=min(540.,min(uResolution.x,uResolution.y)*1.15);float weave=.5+.25*sin(q.x*freq)+.25*sin(q.y*freq);cloth*=.79+.14*noise2(q*90.)+.13*weave;float shadow=(1.-smoothstep(.026,.07,d))*dash;
 cloth*=1.-.38*shadow;cloth*=.88+.12*cos(2.4*q.x-1.7*q.y);vec3 thread=mix(vec3(.58,.43,.25),vec3(.96,.86,.64),sat(.45+.45*sin(a*3.)+.10*weave));float glint=pow(sat(1.-d/.045),2.);thread+=vec3(.15,.11,.07)*glint;float vign=1.-.16*sat(dot(p,p)*.4);color=vec4(clamp(mix(cloth,thread,stitch)*vign,0.,1.),1.);
}
