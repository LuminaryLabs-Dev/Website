// Harmonic Ocean — nine coherent harmonic voices with traveling luminous accents.
float hoPulse(float b,float d){float s=.5+.5*cos(2.*PI*b/d);return s*s*s*s;}
void mainImage(out vec4 color,in vec2 px){
 vec2 p=2.*px/uResolution-1.;float aspect=uResolution.x/uResolution.y;
 float spread=mix(1.05,1.8,smoothstep(.65,1.8,aspect)),x=p.x*spread;
 float b=uTime*uBpm/60.,pulse=hoPulse(b,1.),swell=hoPulse(b,8.);
 float phrase=.5+.5*cos(PI*b/8.);
 float focus=exp(-.85*dot(p*vec2(.65,1.),p*vec2(.65,1.)));
 vec3 c=vec3(.0008,.002,.008)+focus*vec3(.002,.006,.017);float pxw=2./uResolution.y;
 for(int i=0;i<9;i++){
  float f=float(i)+1.,v=(f-1.)/8.;float a=.17+.065*pulse+.055*swell;
  float theta=1.15*f*x-2.*PI*b/(8.+2.*f)+f*.71;
  float longWave=2.2*x-PI*b*.25+.5*f;
  float y=.115*(f-5.)+a*sin(theta)/sqrt(f)+.10*sin(longWave)+.035*sin(2.*theta+.4);
  float slope=spread*(a*1.15*f*cos(theta)/sqrt(f)+.22*cos(longWave)+.0805*f*cos(2.*theta+.4));
  float d=(p.y-y)/sqrt(1.+slope*slope);
  vec3 ink=mix(pal(.05+.48*v),vec3(.08,.38,.72),.13);float strength=.48+.28*hoPulse(b,1.+mod(f,4.));
  float sweepPhase=2.2*x-PI*b*.25+.32*f;
  float crest=.5+.5*cos(sweepPhase);crest=crest*crest*crest*crest;
  float accent=crest*(.45+.55*phrase);
  float width=.025+.026*(1.-v)+.009*cos(theta-longWave);
  float band=exp(-abs(d)/width),edge=abs(abs(d)-width*.65);
  float rim=1.-smoothstep(.001,.002+pxw,edge);
  float core=1.-smoothstep(.0008,.002+pxw,abs(d));
  float weave=.5+.5*cos(theta*2.-longWave);
  float light=.22+.50*weave+.55*accent;
  float threads=0.;if(uQuality>.5){for(int j=1;j<=3;j++){float q=float(j)*.23*width;threads+=(1.-smoothstep(.0006,.001+pxw,abs(d+q)))*(.2+.8*weave);}}
  c+=ink*strength*(band*(.12+.24*accent)+rim*(.12+.23*accent)+core*(.72+.68*light)+threads*(.07+.13*accent)+exp(-abs(d)*16.)*.065);
  c+=mix(vec3(.52,.75,1.),vec3(1.,.76,.38),v)*core*strength*(.18*pow(weave,5.)+.65*accent);
 }
 color=vec4(tone(c),1.);
}
