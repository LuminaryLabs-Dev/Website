// Pass 03 — selected refinement: restrained glass transmission, controlled
// spectral dynamic range, responsive framing, layered bevels and cyclic loading.
float sdRoundRect(vec2 p,vec2 b,float r){vec2 q=abs(p)-b+vec2(r);return length(max(q,0.))+min(max(q.x,q.y),0.)-r;}
vec3 photoelasticBands(float retardance,float principalAngle){
 vec3 phase=6.2831853*retardance*vec3(.99,1.13,1.29);
 vec3 bands=.5-.5*cos(phase);
 vec3 grad=fwidth(phase);
 bands*=exp(-.014*grad*grad);
 bands=bands*bands*(3.-2.*bands);
 float a=sin(2.*(principalAngle-.10));
 float analyzer=.22+.78*a*a;
 return bands*vec3(.76,.91,1.06)*analyzer;
}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float aa=2./min(uResolution.x,uResolution.y);float t=uTime;
 float aspect=uResolution.x/uResolution.y;
 float portrait=1.-smoothstep(.82,1.02,aspect);
 float cycle=sin(t*.68-.28);
 float load=.88+.23*cycle+.035*sin(t*1.36+.55);
 float portraitStretch=mix(1.,1.10,portrait);
 vec2 localP=vec2(p.x/(1.+.006*load),p.y*portraitStretch/(1.-.009*load));
 float outerD=sdRoundRect(localP,vec2(.92,.69),.125);
 float innerD=sdRoundRect(localP,vec2(.895,.665),.108);
 float plate=1.-smoothstep(-aa,aa,outerD);
 float contactY=.565+.009*sin(t*.47);
 float sxx=0.,syy=0.,sxy=0.;
 for(int i=0;i<2;i++){
  float side=float(2*i-1);
  vec2 d=localP-vec2(0.,side*contactY);
  float r2=dot(d,d);float invR=inversesqrt(r2+.0002);float r=1./invR;vec2 n=d*invR;
  float k=inversesqrt(r2+.036);float kernel=load*exp(-.48*r)*k*k*k;
  sxx+=.22*kernel*(1.-2.*n.x*n.x);
  syy-=.22*kernel*(1.-2.*n.y*n.y);
  sxy+=(-side)*.88*kernel*(2.*n.x*n.y);
 }
 float principal=sqrt((sxx-syy)*(sxx-syy)+4.*sxy*sxy+1e-5);
 float principalAngle=.5*atan(2.*sxy,sxx-syy);
 float retardance=1.48*log(1.+.33*principal);
 vec3 fringe=photoelasticBands(retardance,principalAngle);
 float outerRim=exp(-abs(outerD)*112.);
 float innerRim=exp(-abs(innerD)*92.);
 float thicknessLine=exp(-abs(innerD+.018)*105.);
 float rx=(localP.x+.58)/.12, ry=(localP.y-.46)/.22;
 float reflectionA=exp(-rx*rx)*exp(-ry*ry);
 rx=(localP.x-.66)/.08;ry=(localP.y+.40)/.28;
 float reflectionB=exp(-rx*rx)*exp(-ry*ry);
 rx=localP.x/.34;ry=(abs(localP.y)-.28)/.42;
 float stressBloom=exp(-rx*rx)*exp(-ry*ry);
 float shadowD=sdRoundRect(p-vec2(.012,-.026),vec2(.94,.71),.14);
 float shadow=exp(-max(shadowD,0.)*22.);
 vec3 bg=vec3(.0035,.007,.015)+vec3(.010,.022,.038)*exp(-dot(p*vec2(.72,1.05),p*vec2(.72,1.05))*1.45);
 rx=p.x/.39;ry=(p.y-.98)/.40;
 float upperPool=exp(-rx*rx)*exp(-ry*ry);
 ry=(p.y+.98)/.40;
 float lowerPool=exp(-rx*rx)*exp(-ry*ry);
 bg+=portrait*(upperPool+lowerPool)*vec3(.012,.031,.052);
 rx=(abs(p.x)-.51)/.006;
 float rail=exp(-rx*rx)*smoothstep(.68,1.05,abs(p.y));
 bg+=portrait*rail*vec3(.010,.024,.039);
 vec3 glass=vec3(.006,.015,.031)+vec3(.010,.023,.041)*exp(-dot(localP*vec2(.78,1.15),localP*vec2(.78,1.15))*1.55);
 glass+=vec3(.002,.006,.010)*sin(localP.y*37.+localP.x*5.+t*.028);
 glass+=vec3(.012,.030,.050)*reflectionA+vec3(.008,.021,.036)*reflectionB;
 vec3 transmitted=glass+fringe*.70+vec3(.018,.045,.070)*stressBloom*.16;
 transmitted+=vec3(.028,.064,.095)*reflectionA*.45;
 vec3 c=mix(bg,transmitted,plate);
 c+=vec3(.095,.22,.32)*outerRim;
 c+=vec3(.040,.105,.16)*innerRim;
 c+=vec3(.022,.060,.092)*thicknessLine;
 c+=vec3(.016,.034,.050)*exp(-abs(outerD-.032)*52.);
 c+=portrait*rail*vec3(.006,.016,.025);
 for(int i=0;i<2;i++){
  float side=float(2*i-1);vec2 d=localP-vec2(0.,side*contactY);float r=length(d);
  float outer=1.-smoothstep(.087,.087+aa,r);
  float collar=exp(-((r-.073)/.0055)*((r-.073)/.0055));
  float face=1.-smoothstep(.061,.061+aa,r);
  float radial=smoothstep(.060,.012,r);
  vec3 metal=mix(vec3(.026,.044,.064),vec3(.22,.29,.34),radial);
  rx=(d.x+.018)/.017;ry=d.y/.046;
  metal+=vec3(.16,.23,.28)*exp(-rx*rx)*exp(-ry*ry);
  metal+=vec3(.035,.052,.064)*exp(-r*r*65.);
  c=mix(c,vec3(.010,.020,.033),outer);
  c=mix(c,metal,face);
  c+=vec3(.22,.34,.43)*collar;
  c+=vec3(.085,.16,.22)*exp(-r*r*250.);
 }
 c=max(c,vec3(0.));c=c/(1.+.12*c);
 color=vec4(clamp(c,0.,1.),1.);
}
