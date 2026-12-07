// Rational Map Archipelago: McMullen-type z^3 + lambda/z^2 map.
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel); float t=uTime*.18; vec2 z=rot(.12*sin(t))*p*1.12;
 vec2 lam=.075*vec2(cos(t),sin(t)); float trap=10.,n=0.,r2=dot(z,z); bool escaped=false;
 for(int i=0;i<42;i++){
  if(i>= (uQuality>.5?42:32))break;
  if(r2>64. || r2<1e-9){escaped=true;break;}
  vec2 z2=vec2(z.x*z.x-z.y*z.y,2.*z.x*z.y);
  vec2 z3=vec2(z2.x*z.x-z2.y*z.y,z2.x*z.y+z2.y*z.x);
  vec2 inv=vec2(z2.x,-z2.y)/max(r2*r2,1e-15);
  z=z3+vec2(lam.x*inv.x-lam.y*inv.y,lam.x*inv.y+lam.y*inv.x);
  r2=dot(z,z);trap=min(trap,abs(length(z)-.73));n+=1.;
 }
 float level=n;if(escaped&&r2>64.)level=n+1.-log(log(sqrt(r2)))/log(3.);
 vec3 sea=vec3(.018,.064,.092), gold=vec3(.96,.66,.23),jade=vec3(.08,.72,.58);
 float band=.5+.5*cos(level*1.4);vec3 c=mix(sea,jade,exp(-trap*8.)*.85);
 c=mix(c,gold,pow(band,5.)*.70*exp(-level*.045));
 if(!escaped)c=mix(vec3(.015,.035,.052),jade,exp(-trap*15.)*.8);
 c+=vec3(.25,.12,.03)*exp(-trap*22.)*.28; c+=vec3(.025,.042,.05)*exp(-dot(p,p)*1.4); c*=1.-.24*sat(dot(p,p)*.4);color=vec4(c,1.);
}
