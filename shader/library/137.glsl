float eclipseCrater137(vec2 p,vec2 center,float radius){
 float d=length(p-center);
 float rim=exp(-pow((d-radius)/.022,2.));
 float basin=exp(-pow(d/max(.001,radius*.70),2.));
 return rim*.16-basin*.10;
}
float eclipseProminence137(float a,float radial,float angle,float height,float width){
 float side=max(0.,cos(a-angle));
 float crest=.035+height*side*side;
 return exp(-pow((radial-crest)/width,2.))*pow(side,28.);
}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);
 float t=fract(uTime/max(uDuration,1.));
 float phase=2.*PI*t;
 float r=length(p),a=atan(p.y,p.x);
 float q=sat(uQuality);
 float aa=1.25/max(1.,min(uResolution.x,uResolution.y));
 float sunRadius=.515,moonRadius=.565;
 float moonX=1.72*cos(phase),moonY=.035*sin(phase);
 vec2 moonPos=vec2(moonX,moonY);
 float moonDist=length(p-moonPos);
 // The moon crosses in front once, then returns behind the sun during the loop.
 float front=smoothstep(0.,.24,sin(phase));
 float moonMask=front*(1.-smoothstep(moonRadius-aa,moonRadius+aa,moonDist));
 float sunMask=1.-smoothstep(sunRadius-aa,sunRadius+aa,r);
 float radial=max(r-sunRadius,0.);
 float totality=front*exp(-abs(moonX)*8.5);

 // Deep space: low-level dust, stable stars and restrained twinkle.
 float dust=noise2(p*3.2+vec2(cos(phase),sin(phase))*.07);
 float dustLane=exp(-pow((p.y+.22*sin(p.x*1.12))*2.7,2.));
 vec3 c=vec3(.00035,.0007,.0024)+vec3(.0015,.0028,.009)*dustLane*(.38+.62*dust);
 c+=vec3(.52,.67,.94)*star(p*52.)*(.78+.22*sin(phase*2.+r*9.));
 c+=vec3(.17,.31,.64)*star(p*103.+vec2(17.3,8.1))*(.30+.08*cos(phase*2.));

 // Directional coronal streamers: broad magnetic lobes, fine rays and two short prominences.
 if(r>sunRadius-aa&&r<sunRadius+.86){
  float lobe=.5+.5*cos(6.*a+.34*sin(2.*a+.12*sin(phase)));
  float ray=pow(max(0.,cos(8.*a+.30*sin(3.*a-.13*sin(phase)))),22.);
  float fineRay=pow(max(0.,cos(15.*a-.24*sin(4.*a+.17*sin(phase)))),30.);
  float turbulence=.5;
  if(q>.5)turbulence=noise2(vec2(a*4.3,radial*14.)+vec2(.08*cos(phase),-.06*sin(phase)));
  float broad=pow(lobe,2.15);
  float longStream=exp(-radial*(2.45+.78*(1.-lobe)))*(.07+.38*broad+.92*ray);
  float middle=exp(-radial*8.7)*(.12+.44*lobe+.70*fineRay);
  float inner=exp(-radial*78.)*(.42+.58*max(ray,fineRay));
  float outerGlow=exp(-radial*4.1)*(.10+.18*broad);
  vec3 coronaColor=mix(vec3(1.58,.79,.39),vec3(.32,.63,1.30),sat(smoothstep(.10,.80,radial)+.16*totality));
  vec3 corona=coronaColor*(longStream*.68+middle*.32+inner*.72+outerGlow*.45);
  corona*=.91+.18*(turbulence-.5)*2.;
  float prominenceA=eclipseProminence137(a,radial,-1.04,.19,.010);
  float prominenceB=eclipseProminence137(a,radial,2.18,.14,.009);
  corona+=vec3(1.65,.58,.22)*(prominenceA+prominenceB)*.62;
  c+=corona;
 }

 // The photosphere: domain-warped granulation, active regions and limb darkening.
 if(r<sunRadius+aa){
  float mu=sqrt(max(0.,1.-pow(r/sunRadius,2.)));
  vec2 flow=rot(.10*sin(phase))*(p*31.);
  float gran=fb(flow+vec2(cos(phase),sin(phase))*.32);
  float fine=.5;
  if(q>.5)fine=noise2(p*142.+vec2(cos(phase*2.),sin(phase*2.))*1.05);
  float facula=pow(max(0.,gran-.63),2.)*2.65;
  vec2 spotA=(p-vec2(-.17,.12))*vec2(2.3,3.0);
  vec2 spotB=(p-vec2(.19,-.18))*vec2(2.8,2.1);
  float penumbra=exp(-dot(spotA,spotA)*68.)+exp(-dot(spotB,spotB)*76.);
  float umbra=exp(-dot(spotA,spotA)*250.)+exp(-dot(spotB,spotB)*285.);
  float plasma=.91+.39*(gran-.5)*2.+.09*(fine-.5)*2.+facula*.15;
  plasma*=1.-.24*penumbra-.39*umbra;
  float limb=.37+.63*pow(mu,.72);
  vec3 photosphere=vec3(1.43,.51,.105)*plasma*limb;
  photosphere+=vec3(.46,.145,.031)*facula*limb;
  c=mix(c,photosphere,sunMask);
  c+=vec3(1.48,.39,.09)*exp(-abs(r-sunRadius)*155.)*(1.-sunMask)*.48;
 }

 // The lunar face is an opaque silhouette; detail is intentionally subordinate.
 if(moonDist<moonRadius+aa){
  vec2 mq=(p-moonPos)/moonRadius;
  float lunarNoise=.5;
  if(q>.5)lunarNoise=noise2(mq*27.+vec2(2.3,7.1));
  float craters=eclipseCrater137(mq,vec2(-.24,.16),.17)+eclipseCrater137(mq,vec2(.21,-.19),.12)+eclipseCrater137(mq,vec2(.10,.28),.075);
  vec3 moonColor=vec3(.0018,.0026,.0042)+vec3(.0022,.0030,.0046)*(.35+.65*lunarNoise)+vec3(.004,.005,.007)*max(craters,0.);
  c=mix(c,moonColor,moonMask);
 }
 vec2 moonNormal=(p-moonPos)/max(moonDist,.001);
 vec2 sunDirection=normalize(-moonPos+vec2(.001,.0001));
 float moonRim=exp(-pow((moonDist-moonRadius)/.008,2.))*pow(max(0.,dot(moonNormal,sunDirection)),2.4)*front;
 c+=vec3(1.48,.58,.20)*moonRim*.50;

 // Compact highlight roll-off preserves a true black lunar silhouette and dark sky.
 c=max(c,vec3(0.));
 c=c/(vec3(1.)+c);
 c=clamp(c*1.46,0.,1.);
 color=vec4(c,1.);
}
