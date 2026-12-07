// Blackwater Sonar — a deep-water acoustic scope with phased echoes and phosphor returns.
const float SONAR_TAU = 6.28318530718;
float sonarAngle(float a){return mod(a+PI,SONAR_TAU)-PI;}
float sonarLine(float d,float sharpness){return exp(-abs(d)*sharpness);}
vec2 sonarContact(int i){
 if(i==0)return vec2(.19,.28);
 if(i==1)return vec2(-.43,.22);
 if(i==2)return vec2(.57,-.16);
 if(i==3)return vec2(-.18,-.58);
 return vec2(.62,.31);
}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float r=length(p);float a=atan(p.y,p.x);
 float fieldMask=1.-smoothstep(.948,.966,r);
 float phase=mod(uTime*.46,SONAR_TAU);float da=sonarAngle(a-phase);
 float sector=step(da,0.)*smoothstep(-1.56,-1.38,da)*exp(da*.34);
 float sweepCore=exp(-da*da*285.);
 float sweepHalo=exp(-da*da*17.);
 float scanAge=mod(phase-a+SONAR_TAU,SONAR_TAU);
 float scanMemory=exp(-scanAge*.31);
 float field=fb(p*4.35);
 float warpedR=r+(field-.5)*.042;
 float fineRings=sonarLine(sin(warpedR*PI*5.),76.);
 float majorRings=sonarLine(sin(warpedR*PI*2.5),112.);
 float fineBearings=sonarLine(sin(a*12.),92.);
 float majorBearings=sonarLine(sin(a*4.),125.);
 float contour=sonarLine(field-.482,50.)+.62*sonarLine(field-.612,66.);
 float waveReturn=sonarLine(sin((warpedR*5.4+field*.16)*PI-phase*2.),62.);
 float echoField=contour+.24*waveReturn;
 float tickPhase=fract((a+PI)/SONAR_TAU*48.);
 float tickEdge=min(tickPhase,1.-tickPhase);
 float tickLine=1.-smoothstep(.028,.12,tickEdge);
 float tickBand=smoothstep(.818,.842,r)*(1.-smoothstep(.941,.956,r));
 float majorTick=step(.91,cos(a*12.));
 vec3 c=vec3(.0028,.008,.013);
 c+=fieldMask*vec3(.007,.024,.031)*(1.-smoothstep(.34,.98,r));
 c+=fieldMask*vec3(.016,.075,.080)*fineRings;
 c+=fieldMask*vec3(.032,.14,.13)*majorRings;
 c+=fieldMask*vec3(.008,.036,.040)*fineBearings;
 c+=fieldMask*vec3(.018,.090,.080)*majorBearings;
 c+=fieldMask*vec3(.006,.030,.034)*smoothstep(.35,.78,field);
 c+=fieldMask*vec3(.052,.32,.27)*echoField*(.32+.68*scanMemory);
 c+=fieldMask*vec3(.030,.19,.18)*waveReturn*(.14+.86*sector);
 c+=fieldMask*vec3(.016,.27,.20)*sector;
 c+=fieldMask*vec3(.036,.56,.41)*sweepHalo*(.13+.87*sector);
 c+=fieldMask*vec3(.16,1.0,.68)*sweepCore;
 c+=vec3(.028,.16,.14)*tickLine*tickBand*(.40+.60*majorTick);
 c+=vec3(.045,.27,.22)*sonarLine(r-.949,118.);
 c+=vec3(.007,.052,.052)*sonarLine(r-.974,52.);
 for(int i=0;i<5;i++){
  vec2 pos=sonarContact(i);float d=length(p-pos);float bearing=atan(pos.y,pos.x);
  float age=mod(phase-bearing+SONAR_TAU,SONAR_TAU);
  float returnStrength=exp(-age*.86);
  float pulseRadius=.026+min(age,2.25)*.057;
  float pulse=sonarLine(d-pulseRadius,112.)*exp(-age*.62);
  float halo=exp(-d*d*92.)*(.22+.78*returnStrength);
  float core=exp(-d*d*1950.)*(.42+.58*returnStrength);
  c+=fieldMask*vec3(.018,.27,.20)*pulse;
  c+=fieldMask*vec3(.024,.26,.20)*halo;
  c+=fieldMask*vec3(.52,1.0,.80)*core;
 }
 float hubRing=sonarLine(r-.057,170.);
 float hubCore=exp(-r*r*135.);
 float crosshair=(sonarLine(p.x,180.)+sonarLine(p.y,180.))*exp(-r*28.);
 c+=vec3(.020,.13,.11)*hubRing+vec3(.024,.18,.15)*hubCore;
 c+=vec3(.006,.052,.046)*crosshair;
 float vignette=1.-.16*smoothstep(.50,.99,r);
 c*=vignette;
 c=c/(1.+c*.24);
 color=vec4(clamp(c,0.,1.),1.);
}
