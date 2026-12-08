const float CC_A=.3568220898;
const float CC_B=.9341723589;
const float CC_C=.5773502692;
vec3 ccFaceNormal(vec3 q,out float edge){
 const vec3 faces[20]=vec3[20](
  vec3(-CC_C,-CC_C,-CC_C),vec3(-CC_C,-CC_C,CC_C),vec3(-CC_C,CC_C,-CC_C),vec3(-CC_C,CC_C,CC_C),
  vec3(CC_C,-CC_C,-CC_C),vec3(CC_C,-CC_C,CC_C),vec3(CC_C,CC_C,-CC_C),vec3(CC_C,CC_C,CC_C),
  vec3(0.,-CC_A,-CC_B),vec3(0.,-CC_A,CC_B),vec3(0.,CC_A,-CC_B),vec3(0.,CC_A,CC_B),
  vec3(-CC_A,-CC_B,0.),vec3(-CC_A,CC_B,0.),vec3(CC_A,-CC_B,0.),vec3(CC_A,CC_B,0.),
  vec3(-CC_B,0.,-CC_A),vec3(-CC_B,0.,CC_A),vec3(CC_B,0.,-CC_A),vec3(CC_B,0.,CC_A)
 );
 float best=-2.,second=-2.;vec3 nBest=vec3(0.,1.,0.);
 for(int i=0;i<20;i++){
  float d=dot(q,faces[i]);
  if(d>best){second=best;best=d;nBest=faces[i];}
  else if(d>second){second=d;}
 }
 edge=max(0.,best-second);
 return nBest;
}
float ccRing(float r,float radius,float width){
 float aa=max(fwidth(r),.0008);
 return 1.-smoothstep(width,width+aa,abs(r-radius));
}
vec3 galleryEnv(vec3 r){
 float a=atan(r.z,r.x),y=r.y;
 vec3 c=sky(r)*.30;
 float bars=pow(.5+.5*cos(13.*a+4.*y+uTime*.035),10.);
 float ribs=pow(max(0.,cos(7.*a-2.2*y-uTime*.045)),18.);
 vec3 cool=mix(vec3(.17,.53,1.3),vec3(.32,.78,1.55),sat(y*.5+.5));
 vec3 warm=mix(vec3(1.2,.55,.12),vec3(1.45,.82,.38),sat(y*.5+.5));
 return c+bars*mix(cool,warm,sat(y*.5+.5))*.72+ribs*vec3(.08,.20,.34)*.22;
}
vec3 chamberBackdrop(vec3 rd,vec2 p){
 float aspect=min(1.,uResolution.x/max(1.,uResolution.y));
 vec2 q=vec2(p.x,p.y*aspect);
 float r=length(q),a=atan(q.y,q.x);
 vec3 c=vec3(.004,.009,.022)+sky(rd)*.12;
 float outer=ccRing(r,.99,.0028);
 float middle=ccRing(r,.86,.0035);
 float inner=ccRing(r,.755,.0045);
 float arcMask=smoothstep(-.12,.16,cos(a*10.+.22*sin(uTime*.12)));
 float arc=middle*arcMask;
 float tickWave=abs(fract(a*24./6.2831853+.5)-.5);
 float ticks=(1.-smoothstep(.055,.095,tickWave))*ccRing(r,.94,.010);
 float beam=pow(max(0.,cos(a*18.+uTime*.025)),42.)*exp(-abs(r-.91)*3.2);
 float halo=exp(-pow((r-.69)*5.5,2.));
 c+=vec3(.035,.105,.16)*outer;
 c+=vec3(.035,.19,.29)*middle*.26;
 c+=vec3(.10,.31,.43)*inner*.38;
 c+=vec3(.16,.38,.52)*arc*.48;
 c+=vec3(.42,.25,.12)*ticks*.36;
 c+=vec3(.025,.075,.13)*beam*.30;
 c+=vec3(.012,.055,.095)*halo;
 float vignette=1.-.42*smoothstep(.82,1.85,length(p));
 return c*vignette;
}
void mainImage(out vec4 color,in vec2 px){
 vec2 p=uvp(px);
 vec3 ro=vec3(0.,0.,3.),rd=normalize(vec3(p,-1.9));
 float t=sphereHit(ro,rd,1.);
 vec3 c=chamberBackdrop(rd,p);
 if(t>0.){
  vec3 x=ro+rd*t,n=normalize(x),o=n;
  o.xz=rot(uTime*.28)*o.xz;
  float facetEdge;
  vec3 fac=ccFaceNormal(o,facetEdge);
  fac.xz=rot(-uTime*.28)*fac.xz;
  n=normalize(mix(n,fac,.80));
  float cosI=clamp(abs(dot(rd,n)),0.,1.);
  float chord=2.*cosI;
  vec3 reflected=galleryEnv(reflect(rd,n));
  vec3 transmitted=vec3(0.);
  vec3 absorption=vec3(.30,.12,.045);
  for(int k=0;k<3;k++){
   float ior=1.42+.075*float(k);
   float f0=pow((ior-1.)/(ior+1.),2.);
   float fresnel=f0+(1.-f0)*pow(1.-cosI,5.);
   vec3 ray=refract(rd,n,1./ior);
   if(dot(ray,ray)<.001)ray=reflect(rd,n);
   ray=normalize(ray);
   float channel=0.;
   float energy=1.;
   for(int j=0;j<3;j++){
    vec3 bounceNormal=normalize(round(ray*3.)+vec3(.001));
    ray=normalize(reflect(ray,bounceNormal));
    channel+=galleryEnv(ray)[k]*energy;
    energy*=.56;
   }
   float absorb=exp(-absorption[k]*chord*1.8);
   transmitted[k]=channel*absorb;
   c[k]=transmitted[k]*(1.-fresnel)+reflected[k]*fresnel;
  }
  float rim=pow(1.-cosI,3.);
  float aa=max(fwidth(facetEdge),.0007);
  float facetLine=1.-smoothstep(.004+aa,.016+aa,facetEdge);
  float faceShade=.92+.08*sat(dot(n,normalize(vec3(-.35,.8,.55))));
  c*=faceShade;
  c+=vec3(.10,.22,.32)*facetLine*(.28+.72*rim);
  c+=vec3(.025,.045,.075)*rim;
  float innerR=length(x.xy);
  float coreGlow=exp(-innerR*5.2);
  float coreRing=exp(-pow((innerR-.285)*27.,2.));
  float caustic=pow(max(0.,cos(atan(x.y,x.x)*10.+innerR*24.-uTime*.18)),20.)*exp(-innerR*3.8);
  vec3 coreTint=mix(vec3(.055,.30,.56),vec3(.48,.30,.16),.5+.5*sin(uTime*.31));
  c+=coreTint*coreGlow*.30;
  c+=vec3(.10,.43,.72)*coreRing*.30;
  c+=vec3(.07,.19,.34)*caustic*.20;
  float glint=pow(max(0.,dot(reflect(rd,n),normalize(vec3(-.42,.58,.72)))),44.);
  c+=vec3(.48,.68,1.)*glint*.20;
  float pulse=.985+.015*sin(uTime*.62);
  c*=pulse;
 }
 color=vec4(tone(c),1.);
}
