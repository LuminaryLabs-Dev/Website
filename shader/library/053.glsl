// Paperwood: a deeper, wind-brushed landscape assembled from cut paper.
float pwHill(float x,float k){
 return .11-.205*k+.115*sin(x*(1.38+.10*k)+k*1.71)+.054*sin(x*(3.20+.21*k)-k*.87)+.016*sin(x*7.1+k*1.3);
}
float pwTree(vec2 p,float h,float seed,float t){
 vec2 q=p/max(h,.001);
 q.x-=.052*q.y*sin(t*1.15+seed*6.2831);
 float d=max(abs(q.x)-.014,max(-q.y,q.y-.39));
 for(int j=0;j<4;j++){
  float k=float(j),y=q.y-(.055+.092*k),height=.245-.012*k;
  float u=clamp(y/height,0.,1.);
  float width=(.34-.054*k)*(.90+.20*seed);
  float asym=.94+.12*seed+.035*q.x;
  float edge=abs(q.x)-width*asym*(1.-u);
  float branch=max(edge,max(-y,y-height));
  d=min(d,branch);
 }
 float trunk=max(abs(q.x)-.012,max(-.055,q.y-.16));
 d=min(d,trunk);
 return d*h;
}
float pwLayer(vec2 p,float k,float t){
 float hill=pwHill(p.x,k),d=p.y-hill;
 if(k>.5&&d>-.045&&p.y<hill+.49){
  float spacing=.47-.043*k,id=floor(p.x/spacing+.5);
  for(int j=-1;j<=1;j++){
   float z=id+float(j),r=h2(vec2(z,k+17.)),cx=(z+.55*(r-.5))*spacing;
   float h=(.18+.27*h2(vec2(z+21.,k)))*(.54+.20*k);
   if(abs(p.x-cx)>.38*h+.12)continue;
   d=min(d,pwTree(vec2(p.x-cx,p.y-pwHill(cx,k)+.035),h,r,t));
  }
 }
 return d;
}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel)*min(1.,uResolution.x/uResolution.y);
 float t=uTime*.18,aa=1.5/uResolution.y;
 float aspect=min(1.,uResolution.x/uResolution.y);
 vec2 sun=vec2(aspect*(.31+.10*sin(t)),.46+.025*cos(t));
 vec3 c=mix(vec3(.91,.56,.34),vec3(.055,.20,.29),smoothstep(-.13,.92,p.y));
 float sunD=length(p-sun);
 c+=vec3(.20,.09,.038)*exp(-sunD*5.2);
 float disc=1.-smoothstep(.231-aa,.231+aa,sunD);
 float rim=1.-smoothstep(.236,.242,sunD);
 c=mix(c,vec3(1.0,.875,.65),disc);
 c=mix(c,vec3(1.0,.94,.77),rim*.18*(1.-disc));
 // Soft, overlapping cloud cutouts stay high in the sky.
 for(int j=0;j<2;j++){
  float l=float(j);vec2 v=p-vec2(-.76+1.82*l+.045*sin(t*.65+l),.72+.09*l);
  float dc=length((v-vec2(0.,.008*sin(v.x*14.+l)))/vec2(.43+.06*l,.038+.009*l))-1.;
  dc=min(dc,length((v-vec2(-.12,.019))/vec2(.17,.047))-1.);
  dc=min(dc,length((v-vec2(.06,.023))/vec2(.19,.054))-1.);
  float cover=1.-smoothstep(-.045,.045,dc);
  c=mix(c,c*.84,.22*exp(-max(dc,0.)*6.)*(1.-cover));
  c=mix(c,vec3(.73,.75,.68),cover*.27);
 }
 vec3 accumulated=vec3(0.);float transmission=1.;
 for(int i=4;i>=0;i--){
  float k=float(i);
  vec2 q=p+vec2(.042*k*sin(t)+.009*k*sin(t*.55+.6*k),0.);
  float d=pwLayer(q,k,t),a=aa*1.25;
  if(d>.13)continue;
  float opacity=1.-smoothstep(-a,a,d);
  float shifted=d;
  if(d>-.012-aa)shifted=pwLayer(q+vec2(-.014,.021),k,t);
  float shadow=exp(-max(shifted,0.)/(.008+.002*k));
  vec3 paper=mix(vec3(.78,.75,.57),vec3(.035,.145,.155),k/4.);
  paper=mix(paper,vec3(.23,.36,.31),.22*sin(k*PI/4.));
  paper*=.91+.09*smoothstep(-.9,.45,p.y);
  float fold=pwHill(q.x,k)-q.y;
  // Fibers follow the cut contour instead of forming screen-aligned stripes.
  float warp=noise2(vec2(q.x*4.6+k*3.1,fold*13.+k*4.));
  float grainLine=sin(fold*132.+(warp-.5)*4.4+k*1.7);
  paper*=.994+.012*grainLine+.008*(warp-.5);
  paper+=vec3(.035,.032,.023)*exp(-abs(fold-.052-.012*sin(q.x*4.+k))*38.)*smoothstep(.01,.04,fold);
  // A narrow warm bevel and a softer inner compression line reveal card thickness.
  float edge=(1.-smoothstep(0.,.008+aa,abs(d)))*(.56+.44*sat((shifted-d)/.022));
  float innerEdge=1.-smoothstep(0.,.028+.003*k,-d);
  paper*=1.-.043*innerEdge;
  paper=mix(paper,paper+vec3(.17,.132,.081),edge*.78);
  paper*=1.-.058*exp(-max(shifted,0.)/(.010+.002*k));
  accumulated+=transmission*opacity*paper;
  transmission*=(1.-opacity)*(1.-shadow*(.28+.045*k));
  if(transmission<.0001)break;
 }
 c=accumulated+transmission*c;
 float fiber=mix(.5,noise2(vec2(p.x*7.,p.y*205.)),smoothstep(0.,1.,uQuality));
 c*=.985+.012*fiber+.012*noise2(pixel*.65);
 color=vec4(clamp(c,0.,1.),1.);
}
