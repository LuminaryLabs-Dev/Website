float bell(float d,float w){float x=d/max(w,.0001);return exp(-x*x);}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float time=uTime;
 vec2 sunP=vec2(.085*sin(time*.055),.185+.005*sin(time*.083));
 vec2 q=p-sunP;float r=length(q);
 // A cool upper sky warms gradually toward the distant lower atmosphere.
 float skyHeight=smoothstep(-1.18,.92,p.y);
 vec3 c=mix(vec3(.105,.205,.335),vec3(.395,.595,.735),skyHeight);
 float horizonHaze=exp(-pow((p.y+.78)*1.62,2.));
 c=mix(c,vec3(.535,.665,.745),horizonHaze*.17);
 // Broad, warped cirrus sheets carry finer ice-cloud filaments across the sky.
 float drift=time*.014;
 float warp=fb(vec2(p.x*1.35+drift*.55,p.y*3.8+time*.002));
 float broadField=fb(vec2(p.x*1.85+drift,p.y*7.2+warp*1.45));
 float fineField=fb(vec2(p.x*3.7+drift*2.0,p.y*15.8+warp*1.9));
 float ribbon=.5+.5*sin(p.x*3.8+broadField*5.2+time*.014);
 float broadCloud=smoothstep(.455,.655,broadField+.075*(ribbon-.5));
 float fineCloud=smoothstep(.495,.695,fineField+.065*(ribbon-.5));
 float cloudCoverage=clamp(broadCloud*.45+fineCloud*.27+broadCloud*fineCloud*.22,0.,.76);
 cloudCoverage*=.62+.38*smoothstep(-.95,.42,p.y);
 float cloudShadow=smoothstep(.48,.68,broadField)*(.55+.45*fineField);
 float silverEdge=smoothstep(.60,.77,fineField)*cloudCoverage;
 vec3 cloudBase=mix(vec3(.43,.55,.65),vec3(.80,.88,.93),smoothstep(.40,.73,fineField));
 c=mix(c,cloudBase,cloudCoverage*.52);
 c-=vec3(.075,.12,.16)*cloudShadow*cloudCoverage*.18;
 c+=vec3(.30,.41,.49)*silverEdge*.15;
 float solarCloudLight=exp(-r*3.0)*cloudCoverage;
 c+=vec3(.12,.13,.13)*solarCloudLight*.30;
 // Circumsolar aureole and the red-inward / blue-outward 22-degree halo.
 float haloWidth=mix(.023,.018,uQuality);
 float haloBody=bell(r-.600,haloWidth);
 float haloInner=bell(r-.585,.0068);
 float haloOuter=bell(r-.617,.0095);
 float azimuth=atan(q.y,q.x+0.00001);
 float crystalAnisotropy=.80+.20*pow(abs(cos(azimuth)),1.5);
 float haloTransmission=1.-cloudCoverage*.22;
 c+=vec3(.67,.79,.92)*haloBody*.18*crystalAnisotropy*haloTransmission;
 c+=vec3(1.,.445,.225)*haloInner*.43*crystalAnisotropy*haloTransmission;
 c+=vec3(.405,.685,.96)*haloOuter*.25*crystalAnisotropy*haloTransmission;
 c+=vec3(.74,.85,.95)*bell(r-.600,.086)*.052*haloTransmission;
 // The upper tangent arc gathers near the apex instead of reading as a second ring.
 float arcRadius=length(q*vec2(.99,1.045));
 float tangentArc=bell(arcRadius-.790,.0145)*pow(sat(q.y/.790),5.3);
 c+=vec3(.56,.73,.89)*tangentArc*.33;
 // The parhelic circle is faint except where the ice-crystal path meets each sundog.
 float parhelic=bell(q.y,.008)*smoothstep(.07,.28,abs(q.x))*(1.-smoothstep(1.12,1.40,abs(q.x)));
 c+=vec3(.61,.78,.92)*parhelic*(.085+.055*cloudCoverage);
 // Paired sundogs have compact white centers and restrained spectral wings.
 for(int i=0;i<2;i++){
  float side=i==0?-1.:1.;
  vec2 d=q-vec2(side*.600,.004);
  float core=exp(-dot(d*vec2(10.,18.),d*vec2(10.,18.)));
  float wing=exp(-dot(d*vec2(3.2,12.),d*vec2(3.2,12.)));
  float innerWing=bell(d.x*side+.038,.043)*exp(-pow(d.y*12.,2.));
  float outerWing=bell(d.x*side-.052,.078)*exp(-pow(d.y*9.5,2.));
  c+=vec3(1.,.925,.79)*core*.68;
  c+=vec3(1.,.475,.275)*innerWing*.16;
  c+=vec3(.44,.72,.98)*outerWing*.12;
  c+=vec3(.75,.85,.93)*wing*.040;
 }
 // Warm solar aureole and a gently shaded, legible disk.
 c+=vec3(1.,.75,.45)*exp(-r*4.8)*.20;
 c+=vec3(1.,.88,.67)*bell(r-.064,.010)*.26;
 float disk=1.-smoothstep(.054,.061,r);
 float limb=sat(1.-.12*pow(sat(r/.061),2.));
 vec3 sunColor=vec3(1.,.978,.875)*limb;
 c=mix(c,sunColor,disk);
 color=vec4(clamp(c,0.,1.),1.);
}