vec4 renderChromatophore(vec2 local,float distanceToCenter,float seed,float seed2,float activation,float micro,out float relief,out float rim,out float muscleReach){
 float theta=atan(local.y,local.x);
 float sizeJitter=mix(.88,1.14,fract(seed*2.4+seed2*.8));
 float radius=mix(.145,.55,activation)*sizeJitter;
 float lobes=1.+.028*sin(theta*6.+seed*6.28318+uTime*.075)+.016*sin(theta*11.-seed2*6.28318+uTime*.05);
 float r=distanceToCenter/max(.065,radius*lobes);
 float mask=1.-smoothstep(.94,1.045,r);
 vec3 deepRed=vec3(.30,.006,.035),vermilion=vec3(.98,.075,.012),amber=vec3(.91,.245,.032),wine=vec3(.23,.008,.072);
 float hue=fract(seed*1.37+seed2*.41);
 vec3 cellColor=mix(deepRed,vermilion,smoothstep(.08,.72,hue));
 cellColor=mix(cellColor,amber,smoothstep(.72,.98,hue)*.72);
 cellColor=mix(cellColor,wine,smoothstep(.12,.35,seed2)*.30);
 float centerShade=exp(-r*r*4.0);
 vec3 pigment=mix(cellColor*.30,cellColor*(.94+.30*activation),smoothstep(.08,.78,r));
 pigment=mix(pigment,cellColor*.43,centerShade*.42);
 float muscle=pow(abs(cos(theta*11.+seed*6.28318)),12.);
 float muscleBand=muscle*smoothstep(.10,.32,r)*(1.-smoothstep(.82,1.02,r));
 pigment=mix(pigment,pigment*.52,muscleBand*.40);
 pigment*=.94+.10*(micro-.5);
 float innerRim=exp(-pow((r-.79)/.075,2.));
 rim=exp(-pow((r-.955)/.042,2.));
 float specularCell=pow(max(0.,cos(theta-1.05+seed2*3.5+uTime*.11)),18.)*exp(-pow((r-.78)/.16,2.));
 pigment+=vec3(.25,.13,.045)*innerRim*.22+vec3(.09,.30,.33)*specularCell*.24;
 pigment+=vec3(.10,.31,.34)*rim*.14;
 muscleReach=pow(abs(cos(theta*11.+seed*6.28318)),20.)*smoothstep(.50,.74,r)*(1.-smoothstep(1.12,1.38,r));
 relief=mask*(.06+.15*exp(-r*r*2.5)-.035*innerRim);
 return vec4(pigment,mask);
}
vec4 renderSecondaryChromatophore(float distanceToCenter,float seed,float seed2,float activation,out float relief,out float rim){
 float sizeJitter=mix(.88,1.14,fract(seed*2.4+seed2*.8));
 float radius=mix(.145,.55,activation)*sizeJitter;
 float r=distanceToCenter/max(.065,radius);
 float mask=1.-smoothstep(.94,1.045,r);
 vec3 deepRed=vec3(.30,.006,.035),vermilion=vec3(.98,.075,.012),amber=vec3(.91,.245,.032),wine=vec3(.23,.008,.072);
 float hue=fract(seed*1.37+seed2*.41);
 vec3 cellColor=mix(deepRed,vermilion,smoothstep(.08,.72,hue));
 cellColor=mix(cellColor,amber,smoothstep(.72,.98,hue)*.72);
 cellColor=mix(cellColor,wine,smoothstep(.12,.35,seed2)*.30);
 float centerShade=exp(-r*r*4.0);
 vec3 pigment=mix(cellColor*.30,cellColor*(.94+.30*activation),smoothstep(.08,.78,r));
 pigment=mix(pigment,cellColor*.43,centerShade*.42);
 rim=exp(-pow((r-.955)/.042,2.));
 relief=mask*(.06+.15*exp(-r*r*2.5));
 return vec4(pigment,mask);
}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float t=uTime;
 vec2 warp=vec2(noise2(p*2.05+vec2(t*.018,1.3)),noise2(p*2.05+vec2(4.1,-t*.014)))-.5;
 vec2 q=p*4.95+warp*.19,id=floor(q),f=fract(q);
 float tissue=noise2(p*4.25+vec2(t*.008,-t*.006));
 float detailScale=mix(34.,70.,uQuality);
 float micro=noise2(p*detailScale+vec2(t*.01,-t*.008));
 float collagen=1.-smoothstep(.022,.13,abs(tissue-.5));
 float fineFiber=1.-smoothstep(.018,.11,abs(micro-.5));
 float nearest=1e4,secondNearest=1e4;
 vec2 local1=vec2(0.),local2=vec2(0.),centerP1=vec2(0.),centerP2=vec2(0.);
 float seed1=0.,seed12=0.,seedSecond=0.,seedSecond2=0.;
 for(int y=-1;y<=1;y++)for(int x=-1;x<=1;x++){
  vec2 g=vec2(float(x),float(y)),k=id+g;
  float seed=h2(k+17.3),seed2=h2(k+8.7);
  vec2 jitter=vec2(.13)+.74*vec2(seed,seed2);
  vec2 v=f-g-jitter;
  float angle=(fract(seed*1.73+seed2*.31)-.5)*3.14159265;
  vec2 local=rot(angle)*v;
  float aspect=mix(.80,1.22,fract(seed*2.31+seed2*.77));
  float d=length(local*vec2(1.,aspect));
  vec2 centerP=(k+jitter-warp*.19)/4.95;
  if(d<nearest){
   secondNearest=nearest;local2=local1;centerP2=centerP1;seedSecond=seed1;seedSecond2=seed12;
   nearest=d;local1=local;centerP1=centerP;seed1=seed;seed12=seed2;
  }else if(d<secondNearest){
   secondNearest=d;local2=local;centerP2=centerP;seedSecond=seed;seedSecond2=seed2;
  }
 }
 float waveA1=.5+.5*sin(dot(centerP1,vec2(1.72,-1.16))*2.15-t*.72+seed1*1.35);
 float waveB1=.5+.5*sin(dot(centerP1,vec2(-.92,1.08))*1.42+t*.39+seed12*2.55);
 float activation1=smoothstep(.16,.80,.64*waveA1+.36*waveB1);
 float waveA2=.5+.5*sin(dot(centerP2,vec2(1.72,-1.16))*2.15-t*.72+seedSecond*1.35);
 float waveB2=.5+.5*sin(dot(centerP2,vec2(-.92,1.08))*1.42+t*.39+seedSecond2*2.55);
 float activation2=smoothstep(.16,.80,.64*waveA2+.36*waveB2);
 float relief1,rim1,muscleReach1,relief2,rim2,muscleReach2;
 vec4 cell1=renderChromatophore(local1,nearest,seed1,seed12,activation1,micro,relief1,rim1,muscleReach1);
 vec4 cell2=renderSecondaryChromatophore(secondNearest,seedSecond,seedSecond2,activation2,relief2,rim2);
 muscleReach2=0.;
 float primaryWeight=.5+.5*smoothstep(0.,.16,secondNearest-nearest);
 float mask=mix(cell2.a,cell1.a,primaryWeight);
 vec3 pigment=mix(cell2.rgb,cell1.rgb,primaryWeight);
 float relief=mix(relief2,relief1,primaryWeight)+.015*collagen;
 float outerRim=mix(rim2,rim1,primaryWeight);
 float muscleReach=mix(muscleReach2,muscleReach1,primaryWeight);
 vec3 skin=mix(vec3(.010,.028,.042),vec3(.058,.13,.155),smoothstep(.18,.82,tissue));
 skin+=vec3(.012,.043,.055)*collagen*.30+vec3(.008,.025,.034)*fineFiber*.20;
 skin*=.93+.12*micro;
 skin*=1.-muscleReach*.14;
 float iridophore=pow(max(0.,1.-abs(tissue-.5)*4.0),5.);
 skin+=vec3(.022,.13,.18)*iridophore*.20;
 vec2 slope=vec2(dFdx(relief),dFdy(relief))*uResolution.y;
 vec3 normal=normalize(vec3(-slope*1.85,1.));
 vec3 lightDir=normalize(vec3(-.44,.62,.82));
 float diffuse=.58+.42*max(dot(normal,lightDir),0.);
 float specular=pow(max(dot(reflect(-lightDir,normal),vec3(0.,0.,1.)),0.),24.);
 float rimLight=pow(1.-max(normal.z,0.),2.0);
 vec3 litSkin=skin*(.66+.34*diffuse)+vec3(.035,.12,.16)*specular*.18;
 vec3 litPigment=pigment*(.58+.42*diffuse)+vec3(.30,.19,.10)*specular*.32+vec3(.045,.22,.27)*rimLight*.18;
 vec3 c=mix(litSkin,litPigment,mask);
 c+=vec3(.025,.15,.19)*outerRim*.14;
 float wetGlint=pow(max(0.,sin(p.x*2.4-p.y*1.45+t*.16+tissue*2.8)),12.)*.026;
 c+=vec3(.14,.38,.43)*wetGlint;
 float keyLight=.84+.16*sat(dot(normalize(p+vec2(.24,.18)),normalize(vec2(-.48,.78))));
 float vignette=exp(-dot(p*vec2(.62,.84),p*vec2(.62,.84))*.16);
 c*=keyLight*vignette;
 color=vec4(tone(c*1.62),1.);
}