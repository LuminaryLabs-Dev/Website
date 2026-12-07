// Original gas mantle study; emissive shell integrated front-to-back.
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float t=uTime;vec3 ro=vec3(0,0,-2.7),rd=normalize(vec3(p*.57,1.));
 vec3 accum=vec3(0);float trans=1.;int n=uQuality>.5?48:32;float dt=2.0/float(n);
 for(int i=0;i<48;i++){if(i>=n)break;vec3 x=ro+rd*(1.7+(float(i)+.5)*dt);float y=x.y;
  if(abs(y)>.78||abs(x.x)>.60)continue; float radial=length(x.xz); if(radial>.65)continue;float angle=atan(x.z,x.x+1e-8);float radius=.38+.16*cos(y*2.4)-.10*smoothstep(.25,.74,y);
  float shape=smoothstep(-.73,-.60,y)*(1.-smoothstep(.53,.76,y));
  float net=.10+.90*pow(abs(sin(14.*angle+8.*y)*sin(14.*angle-8.*y)),2.);
  float shell=exp(-pow((radial-radius)/.032,2.))*shape*net;
  float flame=exp(-radial*radial/(.025+.05*sat(y+.5)))*smoothstep(-.73,-.49,y)*(1.-smoothstep(.25,.58,y));
  float flicker=.67+.33*sin(9.*y-3.7*t+2.*sin(8.*x.x+4.*x.z));
  float den=1.2*shell+.24*flame;float alpha=1.-exp(-den*dt*8.);
  vec3 emission=mix(vec3(.15,.42,1.5),vec3(4.2,2.1,.72),shell/(shell+flame*.25+.001))*flicker;
  accum+=trans*alpha*emission;trans*=1.-alpha;
 }
 float v=length(p*vec2(.9,1.));vec3 bg=vec3(.004,.007,.014)+vec3(.075,.035,.013)*exp(-v*v*3.5);
 vec3 c=accum+trans*bg;
 float aa=2./min(uResolution.x,uResolution.y);
 float glass=abs(length(p*vec2(1.45,.93))-.80);c+=exp(-glass*135.)*vec3(.022,.035,.05)*( .25+.75*sat(p.x+.4));
 float stem=1.-smoothstep(.0,aa,max(abs(p.x)-.092,abs(p.y+.61)-.19));c=mix(c,vec3(.065,.039,.015)+vec3(.15,.09,.03)*exp(-pow((p.x+.035)/.025,2.)),stem*(1.-sat(length(accum)*2.)));
 float base=1.-smoothstep(.0,.015, max(abs(p.x)-.43,abs(p.y+.83)-.07));
 c=mix(c,vec3(.10,.065,.028)+.16*exp(-pow((p.y+.80)/.024,2.)),base);color=vec4(tone(c),1.);
}
