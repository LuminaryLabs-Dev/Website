// Penumbral Theatre: a finite warm source reveals three distinct forms through soft shadow.
float sdRoundBox2(vec2 p,vec2 b,float r){vec2 q=abs(p)-b;return length(max(q,0.))+min(max(q.x,q.y),0.)-r;}
float sdEllipse2(vec2 p,vec2 r){vec2 q=p/max(r,vec2(.0001));return (length(q)-1.)*min(r.x,r.y);}
float sdDiamond2(vec2 p,vec2 r){return (abs(p.x)/r.x+abs(p.y)/r.y-1.)*min(r.x,r.y)*.72;}
float shadowVisibility(vec2 p,vec2 light,vec2 c0,vec2 c1,vec2 c2,mat2 r0,mat2 r1,mat2 r2,float h0,float h1,float h2,float lightHeight,int samples,float sourceRadius){
 float visible=0.;
 for(int s=0;s<20;s++){
  if(s>=samples)break;
  float k=float(s),a=k*2.39996323;
  vec2 emitter=light+vec2(cos(a),sin(a))*sqrt((k+.5)/float(samples))*sourceRadius;
  vec2 q0=mix(p,emitter,h0/lightHeight)-c0;
  vec2 q1=mix(p,emitter,h1/lightHeight)-c1;
  vec2 q2=mix(p,emitter,h2/lightHeight)-c2;
  float v0=smoothstep(-.0025,.0025,sdEllipse2(r0*q0,vec2(.105,.145)));
  float v1=smoothstep(-.0025,.0025,sdRoundBox2(r1*q1,vec2(.080,.125),.035));
  float v2=smoothstep(-.0025,.0025,sdDiamond2(r2*q2,vec2(.125,.145)));
  visible+=v0*v1*v2;
 }
 return visible/float(samples);
}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float t=uTime*.35,aspect=uResolution.x/uResolution.y;
 float spread=clamp(aspect/1.3,.72,1.35);
 vec2 light=vec2(.62*sin(t*.88),.68+.065*sin(t*.50+1.1));
 vec2 c0=vec2(-.52*spread,-.15+.025*sin(t*.60));
 vec2 c1=vec2(.00,-.08+.018*sin(t*.45+1.2));
 vec2 c2=vec2(.52*spread,-.14+.03*sin(t*.55+2.1));
 float a0=.09*sin(t*.48),a1=.07*sin(t*.42+1.),a2=-.10*sin(t*.50+2.);
 mat2 r0=rot(-a0),r1=rot(-a1),r2=rot(-a2);
 float h0=.40,h1=.47,h2=.42,lightHeight=1.08,sourceRadius=.074;
 int samples=uQuality>.5?20:10;
 float visibility=shadowVisibility(p,light,c0,c1,c2,r0,r1,r2,h0,h1,h2,lightHeight,samples,sourceRadius);
 float shadow=1.-visibility,penumbra=4.*visibility*shadow;
 float stageWidth=.88*max(1.,aspect),stageHeight=.88*max(1.,1./aspect);
 float frameCoord=max(abs(p.x)/stageWidth,abs(p.y)/stageHeight);
 float inside=1.-smoothstep(.988,1.012,frameCoord);
 float dist=length((p-light)*vec2(.88,1.));
 float falloff=1./(1.+dist*dist*2.7);
 float wash=exp(-dist*dist*.62);
 vec3 backdrop=vec3(.005,.008,.016);
 vec3 c=vec3(.018,.024,.038)+vec3(.78,.44,.24)*(.18+.82*falloff)+vec3(.10,.055,.035)*wash*.10;
 c*=1.-shadow*.72;
 c+=vec3(.095,.035,.082)*penumbra*.30;
 float gx=abs(fract(p.x*8.)-.5),gy=abs(fract(p.y*8.)-.5);
 float line=max(1.-smoothstep(0.,fwidth(p.x*8.)*1.2,gx),1.-smoothstep(0.,fwidth(p.y*8.)*1.2,gy));
 c+=vec3(.105,.073,.056)*line*.23;
 float ringPhase=abs(fract(length(p-light)*3.5)-.5);
 float rings=1.-smoothstep(.0,.012,ringPhase);
 c+=vec3(.16,.085,.043)*rings*.032;
 float vignette=1.-.20*smoothstep(.45,2.15,length(p*vec2(.62,.82)));
 c*=vignette;
 c=mix(backdrop,c,inside);
 float frameLine=1.-smoothstep(.0025,.010,abs(frameCoord-1.));
 c+=vec3(.40,.22,.11)*frameLine*.19;
 float d0=sdEllipse2(r0*(p-c0),vec2(.105,.145));
 float d1=sdRoundBox2(r1*(p-c1),vec2(.080,.125),.035);
 float d2=sdDiamond2(r2*(p-c2),vec2(.125,.145));
 for(int i=0;i<3;i++){
  float d=i==0?d0:(i==1?d1:d2);
  vec2 local=i==0?r0*(p-c0):(i==1?r1*(p-c1):r2*(p-c2));
  vec2 center=i==0?c0:(i==1?c1:c2);
  float edge=max(.0015,fwidth(d)*.8);
  float body=1.-smoothstep(-edge,edge,d);
  float rim=exp(-abs(d)*82.);
  vec2 n=i==0?normalize(local/vec2(.105,.145)+vec2(.0001)):(i==1?normalize(local+vec2(.0001)):normalize(vec2(sign(local.x+.0001),sign(local.y+.0001))));
  vec2 toLight=normalize(light-center);
  float facing=sat(dot(n,toLight)*.5+.5);
  vec3 material=i==0?vec3(.105,.050,.064):(i==1?vec3(.105,.070,.043):vec3(.035,.075,.100));
  float glint=pow(sat(dot(n,toLight)),12.);
  float inner=exp(-dot(local*vec2(5.5,4.2),local*vec2(5.5,4.2)));
  vec3 lit=material*(.38+.82*facing)+vec3(.38,.21,.095)*rim*(.16+.70*facing)+vec3(.34,.25,.16)*glint*.22+vec3(.055,.027,.016)*inner;
  c=mix(c,lit,body);
  c+=vec3(.48,.26,.13)*rim*(1.-body)*.026;
 }
 vec2 panelLocal=rot(-.08*sin(t*.2))*(p-light);
 float panel=sdRoundBox2(panelLocal,vec2(.095,.022),.018);
 float panelMask=1.-smoothstep(-.003,.003,panel);
 float halo=exp(-dot((p-light)*vec2(1.1,1.),(p-light)*vec2(1.1,1.))*46.);
 c+=vec3(1.,.46,.17)*halo*.22;
 c=mix(c,vec3(1.,.82,.57),panelMask);
 float panelRim=exp(-abs(panel)*110.);
 c+=vec3(1.,.70,.39)*panelRim*.12;
 float grain=noise2(pixel*.52+vec2(t*.02,0.))-.5;
 c+=vec3(.012,.009,.008)*grain;
 color=vec4(clamp(c,0.,1.),1.);
}
