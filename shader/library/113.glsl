vec3 amberEnvironment(vec3 r){
 float horizon=sat(r.y*.5+.5);
 vec3 e=mix(vec3(.014,.010,.009),vec3(.105,.050,.022),horizon);
 vec2 uv=vec2(atan(r.x,r.z),r.y);
 float key=(1.-smoothstep(.12,.205,abs(uv.x+.42)))*(1.-smoothstep(.25,.40,abs(uv.y-.28)));
 float strip=(1.-smoothstep(.045,.078,abs(uv.x-.72)))*(1.-smoothstep(.38,.52,abs(uv.y-.04)));
 float soft=(1.-smoothstep(.20,.36,length(uv-vec2(-1.02,.08))));
 e+=vec3(1.75,1.00,.43)*key;
 e+=vec3(.38,.56,.78)*strip*.62;
 e+=vec3(.24,.11,.034)*soft*.28;
 return e;
}

float ammoniteMask(vec2 p,out float along,out float radius,out float shellDistance){
 radius=max(length(p),.018);
 float angle=atan(p.y,p.x);
 const float pitch=5.05;
 float phase=angle-pitch*log(radius);
 float wrapped=abs(fract(phase/(2.*PI)+.5)-.5)*2.*PI;
 shellDistance=wrapped*radius*.194;
 float width=.0135+.013*radius;
 float aa=max(fwidth(shellDistance),.0009);
 float body=1.-smoothstep(width-aa,width+aa,shellDistance);
 along=pitch*angle+log(radius);
 return body;
}

void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);
 vec3 ro=vec3(0.,0.,3.32),rd=normalize(vec3(p*.78,-2.));
 float b=dot(ro,rd),disc=b*b-(dot(ro,ro)-1.);
 float edgeAA=max(fwidth(disc),.0007);
 float coverage=smoothstep(-edgeAA,edgeAA,disc);
 vec3 bg=vec3(.0045,.0075,.013);
 float halo=exp(-dot(p*vec2(.82,1.02),p*vec2(.82,1.02))*1.38);
 bg+=vec3(.030,.014,.0048)*halo;
 bg+=vec3(.010,.017,.026)*exp(-dot(p-vec2(-.62,.56),p-vec2(-.62,.56))*2.1);
 float floorGlow=exp(-pow((p.y+1.10)*5.7,2.)-p.x*p.x*1.35);
 bg+=vec3(.074,.029,.006)*floorGlow*.22;
 float vignette=1.-smoothstep(.38,2.10,length(p*vec2(.80,1.0)));
 bg*=.70+.30*vignette;
 vec3 c=bg;
 if(disc>-edgeAA){
  float hit=max(0.,-b-sqrt(max(disc,0.)));
  vec3 pos=ro+rd*hit,n=normalize(pos),v=-rd;
  vec3 inside=refract(rd,n,1./1.48);
  float chord=max(0.,-2.*dot(pos,inside));
  vec3 exitPos=pos+inside*chord;
  vec3 exitNormal=normalize(exitPos+vec3(.00001));
  vec3 transmitted=refract(inside,-exitNormal,1.48);
  if(dot(transmitted,transmitted)<.0001)transmitted=reflect(inside,exitNormal);
  vec3 q=pos+inside*chord*.49;
  q.xz=rot(.16+.21*sin(uTime*.13))*q.xz;
  q.xy=rot(uTime*.052)*q.xy;
  q.yz=rot(.035*sin(uTime*.085))*q.yz;
  vec3 flow=vec3(sin(uTime*.11+q.y*2.2),cos(uTime*.095+q.x*2.0),sin(uTime*.075+q.z*2.8));
  vec3 field=q+flow*.007;

  float cloud=fb3(field*3.25+vec3(uTime*.006,-uTime*.004,uTime*.003));
  float stratumPhase=dot(field,vec3(3.1,4.4,5.7))*17.+cloud*6.0+uTime*.028;
  float lamina=pow(.5+.5*cos(stratumPhase),13.);
  float laminaSoft=.5+.5*sin(dot(field,vec3(2.0,3.0,4.0))*8.+cloud*3.0);
  vec3 absorption=exp(-chord*vec3(.12,.36,.92));
  vec3 amber=vec3(1.42,.67,.17)*absorption;
  amber*=.60+.30*cloud+.13*laminaSoft;
  amber+=vec3(.12,.040,.006)*laminaSoft*cloud;
  amber+=vec3(.18,.065,.008)*lamina*.24;
  float resinVein=pow(.5+.5*cos(dot(field,vec3(5.8,3.2,4.6))+cloud*7.5+sin(field.y*4.2)),18.);
  amber-=vec3(.15,.052,.008)*resinVein*.20;

  float along,rad,shellDistance;
  float fossil=ammoniteMask(field.xy*.88,along,rad,shellDistance);
  float fossilEnvelope=1.-smoothstep(.70,.82,rad);
  fossil*=fossilEnvelope;
  float ribWave=.5+.5*cos(along*2.85+.18*sin(along*.38));
  float growthRib=pow(ribWave,mix(21.,31.,uQuality));
  float chamberSeam=pow(.5+.5*cos(along*2.85+PI),33.);
  float width=.012+.011*rad;
  float crossSection=sat(1.-shellDistance/max(.001,width));
  float outerLip=exp(-pow((shellDistance-width*.91)/(width*.105),2.));
  float innerGroove=exp(-pow((shellDistance-width*.36)/(width*.11),2.));
  float umbilicus=1.-smoothstep(.026,.10,rad);
  vec3 shellColor=mix(vec3(.030,.009,.002),vec3(.39,.145,.023),.18+.78*crossSection);
  shellColor=mix(shellColor,vec3(.88,.52,.14),growthRib*.66);
  shellColor+=vec3(.44,.22,.047)*outerLip*.42;
  shellColor-=vec3(.15,.056,.009)*(chamberSeam*.76+innerGroove*.34);
  shellColor=mix(shellColor,vec3(.018,.005,.001),umbilicus*.62);
  shellColor*=.82+.18*cloud;
  float fossilDepth=.82+.18*exp(-abs(field.z)*1.8);
  amber=mix(amber,shellColor,fossil*.94*fossilDepth);
  amber+=vec3(.15,.064,.012)*outerLip*fossil*.16;

  float bubbleA=length(field-vec3(.43,.34,.10))-.030;
  float bubbleB=length(field-vec3(-.48,.10,-.11))-.024;
  float bubbleC=length(field-vec3(.16,-.53,.12))-.027;
  float bubbleRim=exp(-abs(bubbleA)*110.)+exp(-abs(bubbleB)*125.)+exp(-abs(bubbleC)*112.);
  float bubbleCore=(1.-smoothstep(-.012,.012,bubbleA))+(1.-smoothstep(-.010,.010,bubbleB))+(1.-smoothstep(-.011,.011,bubbleC));
  amber=mix(amber,amber*vec3(.38,.25,.10),sat(bubbleCore*.32));
  amber+=vec3(1.0,.68,.25)*bubbleRim*.075;

  float grainScale=mix(18.,31.,uQuality);
  float grain=pow(noise2(field.xy*grainScale+vec2(uTime*.012,-uTime*.009)),13.)*smoothstep(.08,.38,rad);
  amber+=vec3(.70,.31,.040)*grain*mix(.12,.22,uQuality);

  float nv=sat(dot(n,v));
  vec3 reflectedRay=reflect(rd,n);
  reflectedRay.xz=rot(uTime*.012)*reflectedRay.xz;
  vec3 reflected=amberEnvironment(reflectedRay);
  vec3 exitLight=amberEnvironment(transmitted);
  vec3 f=fresnel(nv,vec3(.044,.030,.014));
  float edgeRim=pow(1.-nv,3.3);
  float softbox=pow(sat(dot(n,normalize(vec3(-.52,.65,.55)))),18.);
  float coolRim=pow(sat(dot(n,normalize(vec3(.75,.18,-.63)))),14.);
  float surfaceNoise=noise2(n.xy*28.+vec2(n.z*3.0,-n.z*2.0));
  float polish=.5+.5*sin(atan(n.y,n.x)*92.+surfaceNoise*4.5);
  float microScratch=pow(polish,30.)*smoothstep(.36,.70,surfaceNoise);
  c=amber*.82+exitLight*absorption*.16;
  c+=f*reflected*1.55;
  c+=vec3(1.0,.68,.34)*softbox*.12;
  c+=vec3(.10,.22,.34)*coolRim*.055;
  c+=vec3(.92,.45,.088)*edgeRim*.34;
  c+=vec3(.40,.18,.030)*microScratch*.028;
  c+=vec3(.055,.020,.003)*lamina*.08;
  c=mix(bg,c,coverage);
 }
 color=vec4(tone(c),1.);
}
