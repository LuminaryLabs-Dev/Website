// Gaussian Reciprocal Mosaic: successive nearest-integer complex reciprocals.
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel),z=rot(.16*sin(uTime*.35))*p*(1.15+.15*sin(uTime*.26));
 vec3 col=vec3(.035,.11,.16);float weight=1.,seam=0.,magnification=1.;float px=2./min(uResolution.x,uResolution.y);
 for(int i=0;i<6;i++){
  vec2 k=floor(z+.5),f=z-k;float d=.5-max(abs(f.x),abs(f.y));float r2=dot(f,f);
  float seed=h2(k+float(i)*13.);vec3 ink=mix(vec3(.032,.19,.25),vec3(.86,.40,.13),step(.53,seed));
  float bead=exp(-r2*20.);ink*=.78+.22*cos(PI*length(f));
  float visibility=1.-smoothstep(.09,.25,px*magnification);
  float inset=1.-smoothstep(.015,.035,d);ink*=1.-.23*inset;
  col=mix(col,ink,weight*.85*visibility);col+=weight*bead*visibility*vec3(.12,.1,.035);
  seam=max(seam,weight*visibility*(1.-smoothstep(.004,.010+px*magnification,d)));
  if(r2<.007)break;
  magnification/=r2;z=vec2(f.x,-f.y)/r2;weight*=.52;
 }
 col=mix(col,vec3(.98,.80,.43),seam*.9);col*=1.-.22*sat(dot(p,p)*.30);col*=.96+.06*noise2(pixel*.65);
 color=vec4(col,1.);
}
