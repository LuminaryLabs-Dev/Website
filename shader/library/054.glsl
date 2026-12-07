void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel),q=rot(.10*uTime+.13)*p;float edge=max(abs(q.x*.866+q.y*.5),max(abs(q.x*.866-q.y*.5),abs(q.y)));
 vec2 v=q*3.;float angle=atan(v.y,v.x+.0001),facet=floor((angle+PI)*3./PI);
 float thick=.28+1.48*length(q)+.29*sin(v.x*2.+v.y)+.18*cos(v.y*2.5-v.x);
 float a=facet*PI/3.+.27*sin(v.x+v.y)+uTime*.18;float wave=sin(2.*a),pol=wave*wave;
 vec3 waveRGB=sin(thick*vec3(2.5,3.35,4.35)),rgb=waveRGB*waveRGB;
 vec3 spectrum=rgb.r*vec3(.72,.24,.09)+rgb.g*vec3(.08,.64,.65)+rgb.b*vec3(.36,.22,.75);
 vec3 c=vec3(.035,.065,.09)+spectrum*(.12+.78*pol);
 float plate=1.-smoothstep(.84,.84+max(.003,fwidth(edge)),edge);vec3 bg=vec3(.018,.032,.048)+.032*exp(-dot(p,p));
 c=mix(bg,c,plate);float bevel=exp(-abs(edge-.82)*85.);c+=vec3(.33,.52,.57)*bevel*.40;
 float seam=abs(sin(3.*angle))*length(q);c+=vec3(.19,.25,.26)*exp(-seam*220.)*plate*.40;
 color=vec4(clamp(c,0.,1.),1.);
}
