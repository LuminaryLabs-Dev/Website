// Benthic Snow — layered marine snow settles through fractured blue-green light onto a living dark seabed.
float bsShaft(vec2 p,float center,float phase,float width,float t){
 float axis=center+.135*(.5-p.y)+.035*sin(p.y*2.8+phase+t*.055)+.014*sin(p.y*7.1-phase*.6);
 float d=(p.x-axis)/width;
 return exp(-d*d)*smoothstep(-.99,.86,p.y);
}
float bsFan(vec2 p,float x,float base){
 float v=exp(-seg(p,vec2(x,base),vec2(x+.018,-.53))*128.);
 v+=exp(-seg(p,vec2(x+.006,-.72),vec2(x-.115,-.55))*118.);
 v+=exp(-seg(p,vec2(x-.028,-.66),vec2(x-.155,-.48))*112.);
 v+=exp(-seg(p,vec2(x+.014,-.68),vec2(x+.12,-.51))*118.);
 v+=exp(-seg(p,vec2(x+.045,-.61),vec2(x+.18,-.45))*105.);
 return v;
}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float t=uTime*.43;float aspect=uResolution.x/uResolution.y;
 vec2 q=vec2(p.x/max(1.,aspect),p.y);
 float depth=sat((1.-q.y)*.5);
 float flowNoise=noise2(q*vec2(2.6,4.2)+vec2(t*.018,1.8));
 vec2 current=vec2(.095*sin(q.y*2.25+t*.095)+.045*(flowNoise-.5),.045*sin(q.x*2.8+t*.065)+.025*(flowNoise-.5));
 float breakup=.82+.18*flowNoise;
 float b0=bsShaft(q,-.29,.45,.105,t),b1=bsShaft(q,.22,2.1,.067,t),b2=bsShaft(q,.77,3.6,.135,t);
 float broad=b0*.95+b1*.64+b2*.32;
 float core=pow(b0,2.5)*.92+pow(b1,2.7)*.54+pow(b2,2.2)*.22;
 float caustic=flowNoise;
 float ripple=pow(max(0.,sin(q.x*18.+q.y*5.+(caustic-.5)*4.6+t*.055)),9.);
 vec3 water=mix(vec3(.003,.012,.027),vec3(.006,.029,.041),pow(1.-depth,.8));
 water+=vec3(.012,.046,.057)*exp(-pow((q.x+.12)*1.1,2.))*pow(1.-depth,1.25);
 water+=vec3(.034,.13,.15)*broad*(.32+.68*(1.-depth))*(.84+.16*breakup);
 water+=vec3(.085,.27,.25)*core*(.22+.78*(1.-depth));
 water+=vec3(.035,.125,.12)*ripple*broad*(.3+.7*(1.-depth));
 vec3 snow=vec3(0.);float trans=1.;
 for(int i=0;i<11;i++){
  if(i>=7&&uQuality<.5)break;
  float layer=float(i);float z=.18+layer*.225;float scale=5.8+z*2.2;
  vec2 drift=current*(.42+z*.06)+vec2(.10*sin(t*.13+z*1.9),t*(.085+z*.016)+z*4.31);
  vec2 grid=(q+drift)*scale;
  vec2 cell=floor(grid);vec2 f=fract(grid)-.5;
  float rnd=h2(cell+layer*29.13);
  vec2 randomPair=vec2(h2(cell+vec2(13.7,layer*5.3)),h2(cell+vec2(47.1,layer*8.9)));
  vec2 center=randomPair-.5;
  f-=center*.82;
  float angle=(randomPair.x-randomPair.y)*1.35+atan(current.y,current.x)*.16;
  vec2 local=rot(angle)*f;
  float radius=mix(.032,.178,pow(rnd,1.28))*(1.16-.10*z);
  float radial=length(local*vec2(.92,1.08));
  float soft=exp(-pow(radial/max(.012,radius),2.)*1.48);
  float shard=exp(-pow(local.x/(radius*.78),2.)-pow(local.y/(radius*1.42),2.));
  float flake=mix(soft,shard,smoothstep(.89,.985,rnd));
  float glint=exp(-dot(local,local)/max(.0001,radius*radius*.085))*smoothstep(.88,.985,rnd);
  float beam=sat(b0*.96+b1*.69+b2*.38);
  float attenuation=exp(-z*.48);
  float light=.16+beam*1.42;
  vec3 particle=mix(vec3(.045,.15,.20),vec3(.72,.93,.87),sat(light*.62));
  snow+=trans*particle*flake*(.10+.59*beam)*attenuation*(.56+.72*rnd);
  snow+=trans*vec3(.42,.82,.77)*glint*.25*attenuation;
  trans*=exp(-.0045-.0065*rnd);
 }
 float dust=pow(sat((flowNoise-.78)*4.2),3.)*(.22+.78*sat(broad));
 snow+=vec3(.045,.15,.17)*dust*.075;
 float floorNoise=noise2(vec2(q.x*4.9,2.9));
 float floorY=-.805+.052*sin(q.x*2.05+t*.025)+.032*sin(q.x*5.4-.7)+.026*(floorNoise-.5);
 float floorMask=1.-smoothstep(floorY-.008,floorY+.018,q.y);
 float silt=noise2(q*vec2(9.5,21.)+vec2(t*.006,0.));
 vec3 bed=mix(vec3(.0025,.010,.016),vec3(.012,.035,.039),.80*silt);
 float bedRidge=exp(-abs(q.y-floorY)*52.);
 bed+=vec3(.024,.073,.071)*bedRidge*(.32+.68*silt);
 float rockA=1.-smoothstep(.018,.058,length(vec2((q.x+.63)*1.05,(q.y-floorY-.035)*1.55)));
 float rockB=1.-smoothstep(.025,.075,length(vec2((q.x-.57)*.88,(q.y-floorY-.044)*1.3)));
 float rocks=max(rockA,rockB);
 bed=mix(bed,vec3(.002,.009,.014),rocks*.92);
 vec3 result=water+snow;
 result=mix(result,bed,floorMask);
 float fan=bsFan(q,.39,floorY);
 float sponge=exp(-seg(q,vec2(-.56,floorY),vec2(-.55,-.65))*145.)+exp(-seg(q,vec2(-.58,-.70),vec2(-.49,-.63))*115.);
 float benthic=sat(fan*.92+sponge*.8);
 result=mix(result,vec3(.003,.025,.031),benthic*.96);
 float pool=exp(-pow((q.x+.29)*2.5,2.)-pow((q.y-floorY-.025)*8.,2.))*floorMask;
 result+=vec3(.012,.055,.058)*pool;
 float bio=exp(-dot(q-vec2(.39,-.57),q-vec2(.39,-.57))*330.)+exp(-dot(q-vec2(-.56,-.67),q-vec2(-.56,-.67))*520.);
 result+=vec3(.024,.14,.12)*bio*.30;
 float vignette=1.-.15*smoothstep(.62,1.52,length(q*vec2(.76,.88)));
 result*=vignette;
 color=vec4(tone(result),1.);
}
