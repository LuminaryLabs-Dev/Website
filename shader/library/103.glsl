// Benthic Snow — depth-stratified marine flakes drift through blue-green shafts above a bioluminescent seabed.
float bsShaft(vec2 p,float center,float phase,float width,float t){
 float axis=center+.145*(.42-p.y)+.024*sin(p.y*2.45+phase+t*.047)+.009*sin(p.y*6.6-phase*.62);
 float d=(p.x-axis)/width;
 float veil=.84+.16*noise2(p*vec2(2.5,1.55)+vec2(phase,t*.012));
 return exp(-d*d)*smoothstep(-.92,.98,p.y)*veil;
}
float bsFan(vec2 p,float x,float base,float s){
 float v=exp(-seg(p,vec2(x,base),vec2(x+.012*s,-.485))*170./s);
 v+=exp(-seg(p,vec2(x+.004*s,-.655),vec2(x-.105*s,-.505))*148./s);
 v+=exp(-seg(p,vec2(x-.024*s,-.625),vec2(x-.15*s,-.445))*138./s);
 v+=exp(-seg(p,vec2(x+.012*s,-.645),vec2(x+.115*s,-.475))*144./s);
 v+=exp(-seg(p,vec2(x+.04*s,-.585),vec2(x+.18*s,-.415))*128./s);
 v+=exp(-seg(p,vec2(x-.06*s,-.585),vec2(x-.205*s,-.455))*120./s);
 return v;
}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float t=uTime*.43;float aspect=uResolution.x/uResolution.y;
 float widthScale=min(1.,aspect);
 vec2 q=vec2(p.x/max(1.,aspect),p.y);
 float depth=sat((1.-q.y)*.5);
 float flow=noise2(q*vec2(2.45,3.9)+vec2(t*.018,1.6));
 float fine=noise2(q*vec2(7.2,11.4)+vec2(-t*.011,t*.008));
 vec2 current=vec2(.102*sin(q.y*2.0+t*.071)+.047*(flow-.5),.046*sin(q.x*2.5+t*.052)+.020*(fine-.5));
 float b0=bsShaft(q,-.31*widthScale,.45,.078,t);
 float b1=bsShaft(q,.19*widthScale,2.1,.052,t);
 float b2=bsShaft(q,.74*widthScale,3.6,.112,t);
 float broad=b0*.98+b1*.74+b2*.38;
 float core=pow(b0,2.3)*.96+pow(b1,2.55)*.65+pow(b2,2.2)*.27;
 float caustic=noise2(q*vec2(3.3,5.2)+vec2(t*.012,4.1));
 float causticFlow=noise2(q*vec2(5.8,8.7)+vec2(-t*.016,t*.009));
 float causticBand=pow(max(0.,sin(q.x*15.5+q.y*5.1+(causticFlow-.5)*3.8+t*.038)),10.);
 float upper=sat(1.-depth);
 float opticalDepth=.42+depth*1.65;
 float transWater=exp(-opticalDepth*.52);
 vec3 water=mix(vec3(.0011,.004,.012),vec3(.004,.024,.036),pow(upper,1.05));
 water+=vec3(.009,.034,.046)*exp(-pow((q.x+.11*widthScale)*1.05,2.))*pow(upper,1.55);
 water+=vec3(.044,.17,.18)*broad*(.18+.82*pow(upper,1.15))*(.84+.16*flow);
 water+=vec3(.12,.36,.32)*core*(.10+.90*pow(upper,1.3));
 water+=vec3(.027,.11,.12)*causticBand*broad*(.16+.84*upper)*(.58+.42*caustic);
 water+=vec3(.008,.028,.039)*(fine-.35)*pow(depth,1.35);
 water+=vec3(.006,.026,.032)*(1.-transWater)*(.25+.75*flow);
 vec3 snow=vec3(0.);float trans=1.;
 for(int i=0;i<3;i++){
  if(i>=2&&uQuality<.5)break;
  float layer=float(i);float z=.12+layer*1.05;
  float scale=4.2+layer*4.2;
  vec2 drift=current*(.38+z*.075)+vec2(.068*sin(t*.105+z*1.7),t*(.062+z*.017)+z*3.87);
  vec2 grid=(q+drift)*scale;
  vec2 cell=floor(grid);vec2 f=fract(grid)-.5;
  float nearest=10.;vec2 nearestDelta=vec2(0.);vec2 nearestSeed=vec2(.5);
  for(int y=-1;y<=1;y++){
   for(int x=-1;x<=1;x++){
    vec2 offset=vec2(float(x),float(y));vec2 id=cell+offset;
    float hashValue=h2(id+vec2(17.3,layer*7.1));
    vec2 seed=vec2(hashValue,fract(hashValue*1.6180339+.37));
    vec2 point=offset+(seed-.5)*.78;
    vec2 delta=f-point;float d2=dot(delta,delta);
    if(d2<nearest){nearest=d2;nearestDelta=delta;nearestSeed=seed;}
   }
  }
  float angle=(nearestSeed.x-.5)*2.2+atan(current.y,current.x)*.12;
  vec2 local=rot(angle)*nearestDelta;
  float elongation=mix(.72,1.42,nearestSeed.x);
  vec2 anisotropy=vec2(elongation,1.0/elongation);
  float radius=mix(.14,.032,smoothstep(.1,2.7,z))*mix(.72,1.22,pow(nearestSeed.y,1.55));
  float dEll=dot(local*anisotropy,local*anisotropy);
  float floc=exp(-dEll/max(.001,radius*radius*.72));
  float lobe=exp(-dot((local-vec2(radius*.58,-radius*.20))*anisotropy,(local-vec2(radius*.58,-radius*.20))*anisotropy)/max(.001,radius*radius*.50));
  float particle=floc+lobe*.24;
  float occupancy=smoothstep(.12,.68,nearestSeed.y);
  float edge=smoothstep(.012,.16,particle);
  float beam=sat(b0*.98+b1*.74+b2*.40);
  float attenuation=exp(-z*.57);
  float foreground=1.-smoothstep(.18,2.65,z);
  vec3 particleColor=mix(vec3(.035,.095,.13),vec3(.68,.90,.87),sat(.16+beam*.72+foreground*.11));
  float energy=(.13+.58*beam)*attenuation*(.66+.66*nearestSeed.y);
  snow+=trans*particleColor*edge*occupancy*energy;
  snow+=trans*vec3(.36,.70,.69)*floc*occupancy*foreground*.045*attenuation;
  trans*=exp(-.004-.006*nearestSeed.y);
 }
 float dustNoise=noise2(q*vec2(27.,39.)+vec2(t*.019,-t*.015));
 float fineDust=pow(sat((dustNoise-.69)*3.6),2.0);
 float plankton=star(q*vec2(48.,72.)+vec2(t*.018,-t*.014));
 snow+=vec3(.030,.105,.13)*fineDust*(.14+.42*sat(broad));
 snow+=vec3(.16,.34,.34)*plankton*(.22+.68*sat(broad));
 float floorField=noise2(vec2(q.x*4.1,2.5));
 float floorY=-.705+.036*sin(q.x*2.0+t*.020)+.022*sin(q.x*5.0-.65)+.019*(floorField-.5);
 float floorMask=1.-smoothstep(floorY-.012,floorY+.020,q.y);
 float silt=noise2(q*vec2(8.2,17.5)+vec2(t*.003,0.));
 float strata=pow(max(0.,sin(q.x*22.+silt*2.4)),15.)*exp(-abs(q.y-floorY-.043)*18.);
 vec3 bed=mix(vec3(.003,.009,.015),vec3(.019,.050,.054),.82*silt);
 bed+=vec3(.030,.086,.082)*exp(-abs(q.y-floorY)*48.)*(.25+.75*silt);
 bed+=vec3(.013,.041,.044)*strata;
 float rockA=1.-smoothstep(.018,.064,length(vec2((q.x+.54*widthScale)*1.05,(q.y-floorY-.034)*1.5)));
 float rockB=1.-smoothstep(.026,.088,length(vec2((q.x-.52*widthScale)*.90,(q.y-floorY-.045)*1.28)));
 float rockC=1.-smoothstep(.020,.060,length(vec2((q.x-.10*widthScale)*1.12,(q.y-floorY-.022)*1.65)));
 float rocks=max(max(rockA,rockB),rockC);
 bed=mix(bed,vec3(.002,.008,.013),rocks*.82);
 vec3 result=water+snow;
 result=mix(result,bed,floorMask);
 float fanA=bsFan(q,.36*widthScale,floorY,widthScale);
 float sponge=exp(-seg(q,vec2(-.56*widthScale,floorY),vec2(-.54*widthScale,-.63))*155.)+exp(-seg(q,vec2(-.58*widthScale,-.67),vec2(-.48*widthScale,-.61))*128.);
 float fanMask=sat(fanA*.95+sponge*.72);
 result=mix(result,vec3(.003,.020,.028),fanMask*.94);
 result+=vec3(.020,.091,.081)*pow(fanA,1.20);
 result+=vec3(.010,.047,.052)*pow(sponge,1.15);
 float fanTips=exp(-dot(q-vec2(.36*widthScale,-.485),q-vec2(.36*widthScale,-.485))*1150.)+exp(-dot(q-vec2(.255*widthScale,-.505),q-vec2(.255*widthScale,-.505))*1050.)+exp(-dot(q-vec2(.21*widthScale,-.445),q-vec2(.21*widthScale,-.445))*1000.)+exp(-dot(q-vec2(.475*widthScale,-.475),q-vec2(.475*widthScale,-.475))*1050.)+exp(-dot(q-vec2(.54*widthScale,-.415),q-vec2(.54*widthScale,-.415))*1000.)+exp(-dot(q-vec2(.155*widthScale,-.455),q-vec2(.155*widthScale,-.455))*950.);
 float tipGlow=exp(-dot(q-vec2(.53*widthScale,-.42),q-vec2(.53*widthScale,-.42))*380.)+exp(-dot(q-vec2(-.50*widthScale,-.46),q-vec2(-.50*widthScale,-.46))*330.);
 float bio=fanTips+tipGlow+exp(-dot(q-vec2(.10*widthScale,-.66),q-vec2(.10*widthScale,-.66))*480.);
 result+=vec3(.038,.21,.17)*bio*.44;
 float pool=exp(-pow((q.x+.27*widthScale)*2.45,2.)-pow((q.y-floorY-.024)*8.,2.))*floorMask;
 result+=vec3(.013,.055,.060)*pool;
 float vignette=1.-.17*smoothstep(.58,1.50,length(q*vec2(.76,.88)));
 result*=vignette;
 color=vec4(tone(result),1.);
}