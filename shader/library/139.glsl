void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel),z=rot(uTime*.045)*p/1.05;float r=length(z);vec3 c=vec3(.018,.026,.043);if(r<.965){
 float d=10.,par=0.,mag=1.;for(int i=0;i<22;i++){float a=atan(z.y,z.x+1e-8);z=rot(-floor((a+PI/7.)/(2.*PI/7.))*2.*PI/7.)*z;z.y=abs(z.y);vec2 v=z-vec2(2.01,0);float l=length(v);float rr=sqrt(2.01*2.01-1.);d=min(d,abs(l-rr)/mag);if(l>=rr)break;float f=rr*rr/max(dot(v,v),1e-6);z=vec2(2.01,0)+v*f;mag*=f;par=1.-par;}
 c=mix(vec3(.065,.26,.30),vec3(.61,.28,.105),par);float a=atan(z.y,z.x+1e-8);float petal=abs(length(z)-(.103+.043*cos(a*7.)));float aa=max(.002,mag*2./min(uResolution.x,uResolution.y));float etch=1.-smoothstep(.004,.004+aa,petal);c=mix(c,vec3(.94,.72,.34),etch*.85);c+=vec3(.14,.23,.16)*exp(-length(z)*17.);c=mix(c,vec3(.96,.78,.44),exp(-d*170.));c=mix(c,vec3(.08,.13,.14),smoothstep(.91,.965,r)*.72);}
 c+=vec3(.85,.58,.24)*exp(-abs(r-.97)*200.);color=vec4(clamp(c,0.,1.),1.);
}
