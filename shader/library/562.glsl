// Original complex digit-basin brocade: greedy inverse branches, not an exact twindragon membership test.
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel),q=rot(.18*sin(uTime*.18))*p; float aa=2./min(uResolution.x,uResolution.y);
 vec2 z=q*1.16+vec2(0.,-.5); float d=-1.,w=1.;
 // Bounded inverse IFS: choose the closer of two inverse branches.
 for(int j=0;j<12;j++){vec2 a=vec2(z.x-z.y,z.x+z.y),b=a-vec2(1.,0.);z=dot(a,a)<dot(b,b)?a:b;w*=.70710678;d=max(d,(length(z)-1.7)*w);}
 float f=1.-smoothstep(-aa*.35,aa*1.5,d);float edge=exp(-abs(d)*145.);float grain=noise2(p*210.);float grid=exp(-abs(fract(p.x*12.)-.5)*65.)+exp(-abs(fract(p.y*12.)-.5)*65.);
 vec3 c=mix(vec3(.018,.065,.12),vec3(.09,.17,.25),exp(-dot(p,p)*.55));c+=vec3(.018,.035,.040)*grid;float frame=abs(max(abs(p.x),abs(p.y))-.92);c+=vec3(.16,.13,.065)*exp(-frame*220.);
 vec3 ink=mix(vec3(.08,.48,.53),vec3(.97,.76,.39),.5+.5*sin(q.x*5.+q.y*4.-uTime*.4));
 c=mix(c,ink*(.79+.21*grain),f);c+=f*vec3(.065,.035,.012)*sin(z.x*15.+z.y*9.);c+=vec3(.32,.22,.09)*edge*.62;float relief=f*(.5+.5*cos(q.x*300.+q.y*120.));c+=vec3(.035,.022,.012)*relief;
 color=vec4(clamp(c,0.,1.),1.);
}
