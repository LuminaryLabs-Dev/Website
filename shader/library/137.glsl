// Eclipse Passage — P07: luminous magnetic corona and physically layered solar detail
float eclipseCrater137(vec2 p,vec2 center,float radius){
 float d=length(p-center);
 float rim=exp(-pow((d-radius)/.022,2.));
 float basin=exp(-pow(d/max(.001,radius*.70),2.));
 return rim*.16-basin*.10;
}
float eclipseProminence137(float a,float radial,float angle,float height,float width){
 float side=max(0.,cos(a-angle));
 float crest=.032+height*side*side;
 return exp(-pow((radial-crest)/width,2.))*pow(side,26.);
}
float eclipseSpot137(vec2 p,vec2 center,vec2 scale){
 vec2 q=(p-center)*scale;
 return exp(-dot(q,q));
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
 vec2 moonDelta=p-moonPos;
 float moonDist=length(moonDelta);
 float front=smoothstep(0.,.24,sin(phase));
 float moonMask=front*(1.-smoothstep(moonRadius-aa,moonRadius+aa,moonDist));
 float sunMask=1.-smoothstep(sunRadius-aa,sunRadius+aa,r);
 float radial=max(r-sunRadius,0.);
 float totality=front*exp(-abs(moonX)*8.5);

 // Deep field: original star placement with a gently evolving dust current.
 float dust=noise2(p*3.2+vec2(cos(phase*.12),sin(phase*.12))*.07);
 float dustLane=exp(-pow((p.y+.20*sin(p.x*1.12+phase*.025))*2.7,2.));
 vec3 c=vec3(.00035,.0007,.0024);
 c+=vec3(.0015,.0028,.009)*dustLane*(.38+.60*dust);
 c+=vec3(.52,.67,.94)*star(p*52.)*(.78+.20*sin(phase*2.+r*9.));
 c+=vec3(.17,.31,.64)*star(p*103.+vec2(17.3,8.1))*(.29+.07*cos(phase*2.));

 if(r>sunRadius-aa&&r<sunRadius+1.15){
  // Nonuniform magnetic multipoles shape open streamers, inner glow and a broken plasma loop.
  float lobe=.5+.5*cos(6.*a+.34*sin(2.*a+.12*sin(phase)));
  float ray=pow(max(0.,cos(8.*a+.30*sin(3.*a-.13*sin(phase)))),22.);
  float fineRay=pow(max(0.,cos(15.*a-.24*sin(4.*a+.17*sin(phase)))),30.);
  float broad=pow(lobe,2.15);
  float longStream=exp(-radial*(4.5+.78*(1.-lobe)))*(.07+.38*broad+.92*ray);
  float middle=exp(-radial*10.7)*(.12+.44*lobe+.70*fineRay);
  float inner=exp(-radial*78.)*(.42+.58*max(ray,fineRay));
  float outerGlow=exp(-radial*5.6)*(.10+.18*broad);
  vec3 coronalHue=mix(vec3(1.58,.79,.39),vec3(.32,.60,1.22),smoothstep(.12,.86,1.-lobe));
  vec3 corona=coronalHue*(longStream*.80+middle*.64+inner*.72+outerGlow*.50);
  float arcRadius=.16+.030*sin(2.*a+phase*.05);
  float arcGate=pow(max(0.,.5+.5*cos(2.*a+phase*.07)),4.);
  float brokenArc=exp(-pow((radial-arcRadius)/.014,2.))*arcGate;
  corona+=mix(vec3(1.50,.64,.31),vec3(.42,.66,1.12),1.-lobe)*brokenArc*.26;
  float prominenceA=eclipseProminence137(a,radial,-1.04,.19,.010);
  float prominenceB=eclipseProminence137(a,radial,2.18,.14,.009);
  corona+=vec3(1.72,.60,.22)*(prominenceA+prominenceB*.82);
  c+=corona;

 }

 // Solar photosphere: domain-warped convection, faculae and two active-region spot groups.
 if(r<sunRadius+aa){
  float mu=sqrt(max(0.,1.-pow(r/sunRadius,2.)));
  vec2 flow=rot(.10*sin(phase*.35))*(p*31.);
  float gran=fb(flow+vec2(cos(phase),sin(phase))*.32);
  float facula=pow(max(0.,gran-.62),2.)*2.1;
  float fine=.5;
  if(q>.5)fine=noise2(flow*13.4+vec2(cos(phase*1.7),sin(phase*1.7))*.13);
  float spotA=eclipseSpot137(p,vec2(-.17,.12),vec2(14.,18.));
  float spotB=eclipseSpot137(p,vec2(.19,-.18),vec2(17.,13.));
  float penumbra=spotA*.72+spotB*.66;
  float umbra=pow(spotA,2.8)+pow(spotB,2.8);
  float plasma=.91+.36*(gran-.5)*2.+.10*(fine-.5)*2.+facula*.14;
  plasma*=1.-.19*penumbra-.43*umbra;
  float limb=.37+.63*pow(mu,.72);
  vec3 photosphere=vec3(1.48,.56,.15)*plasma*limb;
  photosphere+=vec3(.46,.15,.030)*facula*limb;
  c=mix(c,photosphere,sunMask);
  c+=vec3(1.52,.46,.10)*exp(-abs(r-sunRadius)*155.)*(1.-sunMask)*.40;
 }

 // A clean lunar silhouette receives only grazing amber and cool scattered light.
 vec2 lunarNormal=moonDelta/max(moonDist,.001);
 vec2 sunDirection=normalize(-moonPos+vec2(.001,.0001));
 float grazing=max(0.,dot(lunarNormal,sunDirection));
 float rimBand=exp(-pow((moonDist-moonRadius)/.008,2.))*front;
 float lunarRim=rimBand*pow(grazing,2.1);
 vec3 lunar=vec3(.0008,.0014,.0034)+vec3(.0014,.0022,.006)*exp(-pow(moonDist/moonRadius,2.));
 c=mix(c,lunar,moonMask);
 c+=vec3(1.28,.51,.18)*lunarRim*.44;

 // Highlight shoulder keeps the solar crown vivid without lifting the black sky.
 c=max(c,vec3(0.));
 c=c/(vec3(1.)+c);
 c=clamp(c*1.46,0.,1.);
 color=vec4(c,1.);
}
