// Six phase-shifted emitters drive anisotropic thermal plumes across an instrumented ceramic plate.
float sdRoundBox2(vec2 p,vec2 b,float r){vec2 q=abs(p)-b+vec2(r);return length(max(q,0.))+min(max(q.x,q.y),0.)-r;}
vec3 thermalPalette(float h){
 vec3 c=vec3(.006,.015,.038);
 c=mix(c,vec3(.012,.105,.235),smoothstep(.035,.19,h));
 c=mix(c,vec3(.018,.37,.48),smoothstep(.19,.40,h));
 c=mix(c,vec3(.72,.19,.045),smoothstep(.43,.66,h));
 c=mix(c,vec3(1.,.52,.16),smoothstep(.66,.84,h));
 c=mix(c,vec3(1.,.91,.72),smoothstep(.86,1.,h));
 return c;
}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel),q=p*.82;float aspect=uResolution.x/uResolution.y;
 float plate=sdRoundBox2(q,vec2(.80),.075),inner=sdRoundBox2(q,vec2(.765),.055);
 float plateMask=1.-smoothstep(-.002,.012,inner),rim=1.-smoothstep(.004,.018,abs(plate));
 vec3 bg=vec3(.002,.006,.015)+vec3(.012,.026,.043)/(1.+dot(p,p)*.16);
 vec2 bgCell=abs(fract(p*8.)-.5);float bgGrid=1.-smoothstep(.004,.011,min(bgCell.x,bgCell.y));
 bg+=vec3(.004,.012,.020)*bgGrid;
 float bgVignette=1./(1.+dot(p,p)*.075);bg*=.82+.18*bgVignette;
 vec3 frame=vec3(.009,.020,.034);
 float bevel=1.-smoothstep(.008,.042,abs(plate));
 frame+=vec3(.044,.088,.112)*bevel;
 frame+=vec3(.018,.043,.060)*exp(-abs(plate)*30.);
 frame+=vec3(.012,.028,.040)*exp(-abs(inner)*48.);
 float heat=0.,sensorRing=0.,sensorCore=0.,sensorGlow=0.;vec2 heatGrad=vec2(0.);float pulseState[6];
 for(int i=0;i<6;i++){
  float k=float(i),age=fract(uTime*.075+k/6.),s=max(sin(PI*age),0.),pulse=s*s,a=k*2.399;
  pulseState[i]=pulse;
  vec2 axis=vec2(cos(a),sin(a)),tangent=vec2(-axis.y,axis.x),o=.32*axis,d=q-o;
  float dx=dot(d,axis),dy=dot(d,tangent);
  float vx=.012+.085*age,vy=.009+.055*age;
  float metric=dx*dx/vx+dy*dy/vy;
  float core=exp(-.5*metric);
  float halo=1./(1.+.18*metric+.02*metric*metric);
  float amplitude=.045*pulse*inversesqrt(vx*vy);
  heat+=amplitude*(.76*core+.24*halo);
  vec2 metricGrad=axis*(dx/vx)+tangent*(dy/vy);
  vec2 gradCore=-metricGrad*core;
  vec2 gradHalo=-2.*(.18+.04*metric)*halo*halo*metricGrad;
  heatGrad+=amplitude*(.76*gradCore+.24*gradHalo);
  float r=length(d);
  sensorRing=max(sensorRing,1.-smoothstep(.002,.005,abs(r-.022)));
  sensorCore=max(sensorCore,1.-smoothstep(.009,.015,r));
  sensorGlow=max(sensorGlow,(1.-smoothstep(.075,.20,r))*pulse);

 }
 float mapped=1.-exp(-.80*heat);vec3 c=thermalPalette(mapped);c=mix(vec3(.006,.016,.036),c,smoothstep(.010,.075,heat));
 float contourPhase=heat*9.;float contourDist=abs(fract(contourPhase)-.5);float contourWidth=max(fwidth(contourPhase)*.75,.004);float contour=1.-smoothstep(contourWidth,contourWidth*2.1,contourDist);
 float majorPhase=heat*2.25;float majorDist=abs(fract(majorPhase)-.5);float major=1.-smoothstep(max(fwidth(majorPhase),.006),max(fwidth(majorPhase)*2.0,.018),majorDist);
 c=mix(c,vec3(.48,.70,.72),contour*smoothstep(.055,.19,heat)*.18);c=mix(c,vec3(.95,.76,.52),major*smoothstep(.10,.30,heat)*.30);
 float gradientStrength=length(heatGrad);vec2 fluxDir=-heatGrad/max(gradientStrength,1e-5);vec2 fluxNormal=vec2(-fluxDir.y,fluxDir.x);float flowPhase=dot(q,fluxNormal)*40.-uTime*1.10;
 float flowCell=fract(flowPhase/PI),flowDistance=min(flowCell,1.-flowCell);
 float flowLines=1.-smoothstep(.020,.060,flowDistance);
 float flowMask=smoothstep(.16,.44,gradientStrength)*smoothstep(.18,.44,heat);
 c+=vec3(.035,.12,.15)*flowLines*flowMask*.28;
 vec2 g=abs(fract(q*16.)-.5);float gridAA=max(fwidth(q.x*16.),fwidth(q.y*16.));
 float grid=1.-smoothstep(gridAA*.55,gridAA*1.8,min(g.x,g.y));
 vec2 gm=abs(fract(q*4.)-.5);float majorAA=max(fwidth(q.x*4.),fwidth(q.y*4.));
 float gridMajor=1.-smoothstep(majorAA*.65,majorAA*2.,min(gm.x,gm.y));
 c+=vec3(.012,.037,.050)*grid+c*gridMajor*.028;
 float grain=sin(q.y*230.+sin(q.x*37.)*.55)*.0015*uQuality;
 c+=grain*vec3(.65,.9,1.);
 c+=vec3(.92,.30,.075)*sensorGlow*.10;
 c=mix(c,vec3(.92,.79,.61),sensorRing*.58);
 c=mix(c,vec3(1.,.95,.82),sensorCore*.72);
 float corner=0.;
 for(int i=0;i<4;i++){
  vec2 s=vec2((i==0||i==3)?-.705:.705,(i<2)?-.705:.705),d=q-s;
  float r=length(d);
  float recess=1.-smoothstep(.014,.020,r);
  float ring=1.-smoothstep(.0018,.005,abs(r-.018));
  float head=1.-smoothstep(.010,.014,r);
  float slot=max(1.-smoothstep(.0012,.003,abs(d.x)),1.-smoothstep(.0012,.003,abs(d.y)));
  c=mix(c,vec3(.004,.012,.021),recess*.62);
  c=mix(c,vec3(.30,.48,.53),ring*.58);
  c=mix(c,vec3(.055,.092,.11),head*.46);
  c=mix(c,vec3(.006,.018,.026),slot*head*.72);
  corner=max(corner,ring);
 }
 c=mix(c,vec3(.30,.52,.57),corner*.12);
 float tick=0.;
 for(int i=0;i<9;i++){
  float x=-.56+float(i)*.14,len=(i%2==0)?.022:.012;
  float dx=abs(q.x-x),edge=min(abs(q.y-.742),abs(q.y+.742));
  tick=max(tick,(1.-smoothstep(.003,.008,dx))*(1.-smoothstep(len,len+.005,edge)));
  float y=-.56+float(i)*.14;
  float dy=abs(q.y-y),side=min(abs(q.x-.742),abs(q.x+.742));
  tick=max(tick,(1.-smoothstep(.003,.008,dy))*(1.-smoothstep(len*.8,len*.8+.005,side)));
 }
 c+=vec3(.20,.40,.44)*tick*.42;
 float edgeGlow=exp(-abs(inner)*62.);
 c+=vec3(.045,.13,.17)*edgeGlow*.28;
 vec3 surface=mix(frame,c,plateMask);surface=mix(bg,surface,1.-smoothstep(.002,.018,plate));surface=mix(surface,vec3(.10,.26,.32),rim*.26);
 // Adaptive instrument readouts occupy the long-axis margins in both orientations.
 float along=aspect>=1.?p.x:p.y,cross=aspect>=1.?p.y:p.x;float longExtent=max(aspect,1./aspect);float panelEnable=smoothstep(1.48,1.68,longExtent);vec2 mp=vec2(abs(along)-1.35,cross);float md=sdRoundBox2(mp,vec2(.22,.35),.035);float mm=(1.-smoothstep(-.002,.012,md))*panelEnable;
 vec3 module=vec3(.006,.015,.028)+vec3(.018,.042,.060)*exp(-dot(mp,mp)*1.6);float mrim=1.-smoothstep(.003,.012,abs(md));module+=vec3(.055,.12,.15)*mrim*.38;
 if(along<0.){
  float bar=(1.-smoothstep(.026,.038,abs(mp.x+.105)))*(1.-smoothstep(.255,.275,abs(mp.y)));float v=clamp(.5-mp.y/.52,0.,1.);module=mix(module,thermalPalette(v*1.05),bar*.86);
  float scaleTicks=1.-smoothstep(.003,.008,abs(fract((mp.y+.26)*20.)-.5));module+=vec3(.32,.50,.54)*scaleTicks*(1.-smoothstep(.12,.18,abs(mp.x-.005)))*.42;
 }else{
  for(int i=0;i<6;i++){float y=-.245+float(i)*.098;float d=length(mp-vec2(.095,y));float dotMark=1.-smoothstep(.012,.020,d);float pulse=pulseState[i];module=mix(module,vec3(.10,.23,.27),dotMark*.35);module+=vec3(1.,.38,.10)*dotMark*pulse*.72;}
 }
 surface=mix(surface,module,mm);float moduleGlow=exp(-abs(md)*42.);surface+=vec3(.012,.042,.060)*moduleGlow*.20*panelEnable;
 float vignette=1./(1.+dot(p,p)*.055);surface*=.86+.14*vignette;color=vec4(clamp(surface,0.,1.),1.);
}