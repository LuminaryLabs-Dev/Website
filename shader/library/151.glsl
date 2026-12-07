// Six pulsed heat sources on a framed plate, with anisotropic diffusion and gradient-aligned heat-flux traces.
float sdRoundBox2(vec2 p,vec2 b,float r){vec2 q=abs(p)-b+vec2(r);return length(max(q,0.))+min(max(q.x,q.y),0.)-r;}
vec3 thermalPalette(float h){vec3 c=mix(vec3(.006,.018,.052),vec3(.012,.14,.27),smoothstep(.015,.19,h));c=mix(c,vec3(.018,.39,.52),smoothstep(.16,.40,h));c=mix(c,vec3(.80,.20,.055),smoothstep(.43,.79,h));c=mix(c,vec3(1.,.76,.43),smoothstep(.78,1.10,h));return c;}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel),q=p*.82;float aspect=uResolution.x/uResolution.y;
 float plate=sdRoundBox2(q,vec2(.80),.075),inner=sdRoundBox2(q,vec2(.765),.055);float plateMask=1.-smoothstep(-.002,.012,inner);float rim=1.-smoothstep(.004,.018,abs(plate));
 vec3 bg=vec3(.003,.008,.020)+vec3(.010,.021,.037)/(1.+dot(p,p)*.12);vec2 bgCell=abs(fract(p*7.)-.5);float bgGrid=1.-smoothstep(.004,.010,min(bgCell.x,bgCell.y));bg+=vec3(.006,.014,.024)*bgGrid;
 vec3 frame=vec3(.014,.031,.050);float bevel=1.-smoothstep(.010,.040,abs(plate));frame+=vec3(.034,.078,.102)*bevel;frame+=vec3(.012,.029,.044)*exp(-abs(plate)*32.);
 float heat=0.,sensorRing=0.,sensorCore=0.,sensorGlow=0.;vec2 heatGrad=vec2(0.);float pulseState[6];
 for(int i=0;i<6;i++){
  float k=float(i),age=fract(uTime*.075+k/6.),s=max(sin(PI*age),0.),pulse=s*s,a=k*2.399;pulseState[i]=pulse;vec2 axis=vec2(cos(a),sin(a)),tangent=vec2(-axis.y,axis.x),o=.32*axis,d=q-o;
  float dx=dot(d,axis),dy=dot(d,tangent),vx=.014+.105*age,vy=.012+.072*age;
  float kernel=exp(-.5*(dx*dx/vx+dy*dy/vy));float source=.037*pulse*kernel*inversesqrt(vx*vy);heat+=source;heatGrad+=-source*(axis*(dx/vx)+tangent*(dy/vy));
  float r=length(d);sensorRing=max(sensorRing,1.-smoothstep(.002,.005,abs(r-.022)));sensorCore=max(sensorCore,1.-smoothstep(.009,.015,r));sensorGlow=max(sensorGlow,(1.-smoothstep(.075,.20,r))*pulse);
 }
 float mapped=heat/(1.+.18*heat);vec3 c=thermalPalette(mapped);c=mix(vec3(.008,.022,.040),c,smoothstep(.012,.075,heat));
 float contourPhase=heat*9.;float contourDist=abs(fract(contourPhase)-.5);float contourWidth=max(fwidth(contourPhase)*.75,.004);float contour=1.-smoothstep(contourWidth,contourWidth*2.1,contourDist);
 float majorPhase=heat*2.25;float majorDist=abs(fract(majorPhase)-.5);float major=1.-smoothstep(max(fwidth(majorPhase),.006),max(fwidth(majorPhase)*2.0,.018),majorDist);
 c=mix(c,vec3(.48,.70,.72),contour*smoothstep(.055,.19,heat)*.18);c=mix(c,vec3(.95,.76,.52),major*smoothstep(.10,.30,heat)*.30);
 float gradientStrength=length(heatGrad);vec2 fluxDir=normalize(-heatGrad+vec2(.0001,.00013));vec2 fluxNormal=vec2(-fluxDir.y,fluxDir.x);float flowPhase=dot(q,fluxNormal)*42.+sin(dot(q,fluxDir)*8.)*1.1;float flowLines=1.-smoothstep(.95,.995,abs(sin(flowPhase)));float flowMask=smoothstep(.09,.34,gradientStrength)*smoothstep(.12,.30,heat);c+=vec3(.025,.085,.12)*flowLines*flowMask*.14;
 vec2 g=abs(fract(q*16.)-.5);float grid=1.-smoothstep(.012,.027,min(g.x,g.y));vec2 gm=abs(fract(q*4.)-.5);float gridMajor=1.-smoothstep(.012,.030,min(gm.x,gm.y));c+=vec3(.018,.050,.067)*grid+c*gridMajor*.035;
 float grain=sin(q.y*190.+sin(q.x*31.)*.6)*.0018*uQuality;c+=grain*vec3(.7,1.,1.);
 c+=vec3(.92,.30,.075)*sensorGlow*.12;c=mix(c,vec3(.94,.83,.65),sensorRing*.64);c=mix(c,vec3(1.,.95,.80),sensorCore*.72);
 float corner=0.;for(int i=0;i<4;i++){vec2 s=vec2((i==0||i==3)?-.705:.705,(i<2)?-.705:.705);float r=length(q-s);corner=max(corner,1.-smoothstep(.004,.009,abs(r-.018)));corner=max(corner,(1.-smoothstep(.006,.012,r))*.32);}c=mix(c,vec3(.30,.52,.57),corner*.48);
 float tick=0.;for(int i=0;i<9;i++){float x=-.56+float(i)*.14;float len=(i%2==0)?.022:.012;float dx=abs(q.x-x),edge=min(abs(q.y-.742),abs(q.y+.742));tick=max(tick,(1.-smoothstep(.003,.008,dx))*(1.-smoothstep(len,len+.005,edge)));}c+=vec3(.20,.40,.44)*tick*.52;
 float edgeGlow=exp(-abs(inner)*58.);c+=vec3(.075,.19,.23)*edgeGlow*.34;
 vec3 surface=mix(frame,c,plateMask);surface=mix(bg,surface,1.-smoothstep(.002,.018,plate));surface=mix(surface,vec3(.10,.26,.32),rim*.26);
 // Adaptive instrument readouts occupy the long-axis margins in both orientations.
 float along=aspect>=1.?p.x:p.y,cross=aspect>=1.?p.y:p.x;float longExtent=max(aspect,1./aspect);float panelEnable=smoothstep(1.48,1.68,longExtent);vec2 mp=vec2(abs(along)-1.35,cross);float md=sdRoundBox2(mp,vec2(.22,.35),.035);float mm=(1.-smoothstep(-.002,.012,md))*panelEnable;
 vec3 module=vec3(.008,.018,.032)+vec3(.015,.035,.052)*exp(-dot(mp,mp)*1.6);float mrim=1.-smoothstep(.003,.012,abs(md));module+=vec3(.045,.10,.13)*mrim*.42;
 if(along<0.){
  float bar=(1.-smoothstep(.026,.038,abs(mp.x+.105)))*(1.-smoothstep(.255,.275,abs(mp.y)));float v=clamp(.5-mp.y/.52,0.,1.);module=mix(module,thermalPalette(v*1.05),bar*.86);
  float scaleTicks=1.-smoothstep(.003,.008,abs(fract((mp.y+.26)*20.)-.5));module+=vec3(.32,.50,.54)*scaleTicks*(1.-smoothstep(.12,.18,abs(mp.x-.005)))*.42;
 }else{
  for(int i=0;i<6;i++){float y=-.245+float(i)*.098;float d=length(mp-vec2(.095,y));float dotMark=1.-smoothstep(.012,.020,d);float pulse=pulseState[i];module=mix(module,vec3(.10,.23,.27),dotMark*.35);module+=vec3(1.,.38,.10)*dotMark*pulse*.72;}
 }
 surface=mix(surface,module,mm);float moduleGlow=exp(-abs(md)*42.);surface+=vec3(.012,.042,.060)*moduleGlow*.20*panelEnable;
 float vignette=1./(1.+dot(p,p)*.05);surface*=.84+.16*vignette;color=vec4(clamp(surface,0.,1.),1.);
}
