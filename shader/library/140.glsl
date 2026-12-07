// Polymetric Dial — Pass 03: Nocturne chronometer, wrap-safe cursor and refined motion
float pdRing(float r,float center,float halfWidth,float aaR){float d=abs(r-center);return 1.-smoothstep(halfWidth-aaR,halfWidth+aaR,d);}
float pdStroke(float d,float halfWidth,float aaD){return 1.-smoothstep(halfWidth-aaD,halfWidth+aaD,abs(d));}
vec3 pdInk(float k){
 if(k<.5)return vec3(1.00,.47,.27);
 if(k<1.5)return vec3(.96,.34,.53);
 if(k<2.5)return vec3(.62,.43,1.00);
 if(k<3.5)return vec3(.18,.67,1.00);
 return vec3(.23,.84,.67);
}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float r=length(p),a=atan(p.y,p.x+1e-6)/(2.*PI)+.5;
 float beatCount=uTime*uBpm/60.,aaR=max(fwidth(r),.00065),aaA=max(fwidth(a),.000002);
 vec3 c=vec3(.0055,.0105,.021)+vec3(.025,.036,.055)*exp(-r*r*1.65);
 float plate=1.-smoothstep(.924,.942,r);
 c=mix(c,vec3(.014,.026,.043),plate*.78);
 // Sapphire-dark bezel, separated by three precision-machined lips.
 c+=vec3(.29,.35,.42)*pdRing(r,.929,.0023,aaR);
 c+=vec3(.060,.092,.13)*pdRing(r,.916,.0012,aaR);
 c+=vec3(.16,.22,.29)*pdRing(r,.902,.0009,aaR);
 c+=vec3(.065,.095,.13)*(1.-smoothstep(.002,.010,abs(r-.935)));
 // Five independent meter trains retain the original 5/7/9/11/13 architecture.
 for(int j=0;j<5;j++){
  float k=float(j),n=5.+2.*k,rad=.225+.134*k;
  float cellCoord=a*n,cell=fract(cellCoord),edge=min(cell,1.-cell);
  float segment=smoothstep(.030,.055,edge);
  float rate=.5+.125*k;
  float phase=fract(beatCount*rate+.083*k);
  // Circular angular distance makes the cursor continuous across the 0/1 seam.
  float signedDelta=fract(a-phase+.5)-.5;
  float headDistance=abs(signedDelta);
  float head=1.-smoothstep(.0028,.0095,headDistance);
  float trailDistance=fract(phase-a);
  float trail=1.-smoothstep(.035,.145,trailDistance);
  float progress=1.-smoothstep(phase-aaA*2.,phase+aaA*2.,a);
  float body=pdRing(r,rad,.041,aaR)*segment;
  vec3 ink=pdInk(k);
  float upperBevel=1.-smoothstep(.006,.019,abs(r-(rad-.026)));
  float lowerBevel=1.-smoothstep(.007,.022,abs(r-(rad+.027)));
  float face=.17+.11*progress+.30*trail;
  c+=body*ink*face;
  c+=body*vec3(.42,.50,.62)*upperBevel*.22;
  c-=body*vec3(.014,.023,.036)*lowerBevel;
  // Wrap-safe cursor jewel, with a restrained halo and a crisp hot core.
  float jewelDist=length(vec2(signedDelta*2.*PI*rad,r-rad));
  float jewelAA=max(fwidth(jewelDist),.0007);
  float jewelHalo=(1.-smoothstep(.012-jewelAA,.052+jewelAA,jewelDist))*head;
  float jewelCore=(1.-smoothstep(.002-jewelAA,.008+jewelAA,jewelDist))*head;
  c+=ink*jewelHalo*.20+vec3(1.,.93,.78)*jewelCore*.98;
  // Thin rails preserve separation between the five different meters.
  c+=vec3(.40,.49,.60)*pdRing(r,rad-.047,.0012,aaR);
  c+=vec3(.078,.12,.18)*pdRing(r,rad+.047,.0012,aaR);
  c+=vec3(.13,.19,.26)*pdRing(r,rad-.055,.0007,aaR);
 }
 // 120 fine calibration marks, with a stronger mark every ten divisions.
 float index120=floor(a*120.),indexCell=abs(fract(a*120.)-.5);
 float indexMajor=1.-step(.5,mod(index120,10.));
 float indexInner=mix(.887,.869,indexMajor);
 float indexOutside=max(indexInner-r,r-.896);
 float indexAngle=1.-smoothstep(.06,.12,indexCell);
 float indexMark=(1.-smoothstep(.001,.003,indexOutside))*indexAngle;
 c+=indexMark*mix(vec3(.105,.16,.23),vec3(.80,.65,.43),indexMajor);
 // Twelve crown indices and a fine inner gear ring.
 float crownCell=abs(fract(a*12.)-.5);
 float crownRad=max(.842-r,r-.861);
 float crown=(1.-smoothstep(.003,.006,crownRad))*(1.-smoothstep(.075,.15,crownCell));
 c+=crown*vec3(.76,.56,.34);
 float hubCell=abs(fract(a*24.)-.5);
 float hubRad=max(.103-r,r-.114);
 float hubTicks=(1.-smoothstep(.0015,.0035,hubRad))*(1.-smoothstep(.07,.16,hubCell));
 c+=hubTicks*vec3(.30,.39,.49);
 // Central bearing: twin independently rotating hands and a beat-driven pivot.
 float hub=1.-smoothstep(.151,.158,r);
 c=mix(c,vec3(.016,.030,.047),hub);
 c+=vec3(.68,.49,.30)*pdRing(r,.160,.0022,aaR);
 c+=vec3(.15,.23,.31)*pdRing(r,.139,.0010,aaR);
 c+=vec3(.47,.34,.23)*pdRing(r,.116,.0011,aaR);
 float handA=6.28318*fract(beatCount*.5+.02);
 float handB=6.28318*fract(beatCount*.125+.31);
 vec2 dirA=vec2(cos(handA),sin(handA)),dirB=vec2(cos(handB),sin(handB));
 float hand1=pdStroke(seg(p,vec2(0),dirA*.125),.0018,aaR);
 float hand2=pdStroke(seg(p,-dirB*.018,dirB*.095),.0025,aaR);
 c+=vec3(1.,.78,.49)*hand1*.88+vec3(.25,.78,.86)*hand2*.76;
 float hubBeat=beat(uBpm,1.);
 float hubGlow=1.-smoothstep(.035,.155,r);
 c+=vec3(1.,.55,.26)*hubGlow*(.08+.27*hubBeat);
 float pin=1.-smoothstep(.009,.013,r);
 c=mix(c,vec3(1.,.78,.48),pin);
 c+=vec3(.94,.62,.35)*pdRing(r,.020,.0012,aaR);
 // Brushed reflections are confined to the outer plate, avoiding a central starburst.
 float sheen=.5+.5*cos(6.28318*(a*96.));
 float brushed=exp(-pow((r-.852)/.020,2.));
 c+=vec3(.012,.019,.027)*sheen*brushed;
 c*=1.-.21*smoothstep(.73,1.36,r);
 color=vec4(clamp(c,0.,1.),1.);
}
