// Blackwater Sonar — pass 03: legible acoustic returns with a bounded single-pass field.
const float SONAR_TAU=6.28318530718;
float sonarAngle(float a){return mod(a+PI,SONAR_TAU)-PI;}
float sonarLine(float d,float sharpness){return exp(-abs(d)*sharpness);}
vec2 sonarContact(int i){
 if(i==0)return vec2(.19,.28);
 if(i==1)return vec2(-.43,.22);
 return vec2(.57,-.16);
}
float sonarContactAngle(int i){
 if(i==0)return .38;
 if(i==1)return -.72;
 return .94;
}
float sonarContactSize(int i){
 if(i==0)return .064;
 if(i==1)return .050;
 return .072;
}
float sonarContactAspect(int i){
 if(i==0)return 1.90;
 if(i==1)return .78;
 return 2.35;
}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float r=length(p);float a=atan(p.y,p.x);
 float fieldMask=1.-smoothstep(.948,.966,r);
 float phase=mod(uTime*.46,SONAR_TAU);float da=sonarAngle(a-phase);
 float behind=max(-da,0.);
 float sector=step(da,0.)*smoothstep(-.91,-.75,da)*exp(da*1.62);
 float sweepCore=exp(-da*da*520.);
 float sweepHalo=exp(-da*da*25.);
 float sweepWake=step(da,0.)*exp(-behind*1.72);
 float scanAge=mod(phase-a+SONAR_TAU,SONAR_TAU);
 float scanMemory=exp(-scanAge*.30);
 float fieldA=fb(p*4.05+vec2(uTime*.0028,-uTime*.0021)+vec2(1.7,-2.4));
 float fieldDetail=noise2(p*7.8+vec2(fieldA-.5,.5-fieldA)*.82+vec2(-uTime*.0018,uTime*.0024));
 float field=fieldA*.76+fieldDetail*.24;
 float warpedR=r+(field-.5)*.018+(fieldA-.5)*.004;
 float fineRings=sonarLine(sin(warpedR*PI*5.0),76.);
 float majorRings=sonarLine(sin(warpedR*PI*2.5),124.);
 float rangeOne=sonarLine(r-.255,136.);
 float rangeTwo=sonarLine(r-.515,122.);
 float rangeThree=sonarLine(r-.775,128.);
 float fineBearings=sonarLine(sin(a*16.),98.);
 float majorBearings=sonarLine(sin(a*4.),144.);
 float contourA=sonarLine(field-.472,48.)+.58*sonarLine(field-.612,64.);
 float contourB=sonarLine(fieldA-.515,58.)+.28*sonarLine(fieldA-.695,72.);
 float contours=contourA+contourB*.24;
 float waveReturn=sonarLine(sin((warpedR*5.35+field*.18)*PI-phase*1.62),62.);
 float tickPhase=fract((a+PI)/SONAR_TAU*64.);
 float tickEdge=min(tickPhase,1.-tickPhase);
 float tickLine=1.-smoothstep(.024,.105,tickEdge);
 float majorTick=step(.90,cos(a*8.));
 float tickBand=smoothstep(.828,.846,r)*(1.-smoothstep(.943,.957,r));
 float tickLength=mix(.62,1.0,majorTick);
 float rangeFade=exp(-r*.40);
 float echoVisibility=.22+.78*scanMemory;
 vec3 c=vec3(.0012,.0038,.007);
 c+=fieldMask*vec3(.006,.020,.026)*(1.-smoothstep(.28,.98,r));
 c+=fieldMask*vec3(.009,.046,.054)*fineRings;
 c+=fieldMask*vec3(.024,.112,.108)*majorRings;
 c+=fieldMask*vec3(.010,.055,.057)*(rangeOne+rangeTwo+rangeThree*.78);
 c+=fieldMask*vec3(.0045,.024,.030)*fineBearings;
 c+=fieldMask*vec3(.013,.069,.070)*majorBearings;
 c+=fieldMask*vec3(.031,.194,.178)*contours*rangeFade*echoVisibility;
 c+=fieldMask*vec3(.020,.128,.117)*waveReturn*(.12+.88*sector);
 c+=fieldMask*vec3(.006,.050,.046)*sweepWake*.22;
 c+=fieldMask*vec3(.010,.158,.122)*sector;
 c+=fieldMask*vec3(.024,.385,.287)*sweepHalo*(.10+.90*sector);
 c+=fieldMask*vec3(.112,.82,.58)*sweepCore;
 c+=vec3(.016,.096,.086)*tickLine*tickBand*tickLength;
 c+=vec3(.036,.218,.181)*sonarLine(r-.949,138.);
 c+=vec3(.007,.052,.051)*sonarLine(r-.974,58.);
 c+=vec3(.006,.030,.032)*sonarLine(r-.838,82.);
 for(int i=0;i<3;i++){
  vec2 pos=sonarContact(i);float bearing=atan(pos.y,pos.x);float range=length(pos);
  float age=mod(phase-bearing+SONAR_TAU,SONAR_TAU);
  float returnStrength=.38+.62*exp(-age*.48);
  float d=length(p-pos);float angleToTarget=sonarAngle(a-bearing);
  vec2 q=rot(sonarContactAngle(i))*(p-pos);
  float radius=sonarContactSize(i),aspect=sonarContactAspect(i);
  float localAngle=atan(q.y,q.x);
  float irregular=1.+.12*sin(localAngle*3.+float(i)*1.7)+.045*sin(localAngle*5.-float(i)*.8);
  float targetD=length(q*vec2(1.,aspect))*irregular;
  float fill=1.-smoothstep(radius*.42,radius*1.12,targetD);
  float rim=sonarLine(targetD-radius,176.);
  float innerRidge=sonarLine(targetD-radius*.52,128.)*.42;
  float pulseRadius=.022+min(age,2.35)*.060;
  float pulse=sonarLine(d-pulseRadius,132.)*exp(-age*.32);
  float pulseEcho=sonarLine(d-(pulseRadius+.028),166.)*exp(-age*.46)*.34;
  float arcGate=exp(-angleToTarget*angleToTarget*19.);
  float rangeArc=sonarLine(r-range,224.)*arcGate*(.32+.68*returnStrength);
  float secondArc=sonarLine(r-range-.030,166.)*arcGate*exp(-age*.38)*.34;
  float core=exp(-d*d*2050.)*(.28+.72*exp(-age*.48));
  c+=fieldMask*vec3(.016,.152,.126)*(pulse+pulseEcho);
  c+=fieldMask*vec3(.036,.245,.190)*(rangeArc+secondArc*.48);
  c+=fieldMask*vec3(.052,.365,.265)*(rim+innerRidge)*returnStrength;
  c+=fieldMask*vec3(.040,.285,.212)*fill*returnStrength;
  c+=fieldMask*vec3(.36,.96,.70)*core;
 }
 vec2 smallA=vec2(-.18,-.58),smallB=vec2(.62,.31);
 float smallDA=length(p-smallA),smallDB=length(p-smallB);
 float smallAgeA=mod(phase-atan(smallA.y,smallA.x)+SONAR_TAU,SONAR_TAU);
 float smallAgeB=mod(phase-atan(smallB.y,smallB.x)+SONAR_TAU,SONAR_TAU);
 c+=fieldMask*vec3(.020,.18,.14)*(1.-smoothstep(.016,.046,smallDA))*(.32+.68*exp(-smallAgeA*.55));
 c+=fieldMask*vec3(.020,.18,.14)*(1.-smoothstep(.016,.046,smallDB))*(.32+.68*exp(-smallAgeB*.55));
 c+=fieldMask*vec3(.012,.11,.095)*sonarLine(smallDA-.055,120.)*exp(-smallAgeA*.36);
 c+=fieldMask*vec3(.012,.11,.095)*sonarLine(smallDB-.055,120.)*exp(-smallAgeB*.36);
 float hubRing=sonarLine(r-.058,190.);
 float hubInner=sonarLine(r-.031,150.);
 float hubCore=exp(-r*r*158.);
 float crosshair=(sonarLine(p.x,198.)+sonarLine(p.y,198.))*exp(-r*27.);
 c+=vec3(.020,.134,.112)*hubRing+vec3(.010,.070,.064)*hubInner;
 c+=vec3(.024,.180,.148)*hubCore+vec3(.005,.041,.038)*crosshair;
 float vignette=1.-.17*smoothstep(.51,.99,r);
 c*=vignette;
 c=c/(1.+c*.25);
 color=vec4(clamp(c,0.,1.),1.);
}