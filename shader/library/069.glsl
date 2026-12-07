// A moving lunar atlas with restrained copper engraving and deep blue halftone.
vec4 craterRelief(vec2 p){
 float height=0.,rimField=0.;vec2 gradient=vec2(0.);
 for(int i=0;i<10;i++){
  float fi=float(i),angle=6.2831853*h2(vec2(fi,2.));
  float radial=.08+.57*sqrt(h2(vec2(fi,5.)));
  vec2 center=radial*vec2(cos(angle),sin(angle));
  float large=step(fi,2.);
  float radius=mix(.019+.022*h2(vec2(fi,7.)),.056+.034*h2(vec2(fi,9.)),large);
  vec2 delta=p-center;float d=max(length(delta),.0001),x=d/radius;
  float bowl=exp(-2.35*x*x);
  float rimDelta=x-.91;float rim=exp(-rimDelta*rimDelta*47.56);
  float peak=exp(-20.66*x*x);
  height+=-.024*bowl+.020*rim+.005*peak;
  float derivative=.1128*x/radius*bowl-.04*(x-.91)/(.145*.145*radius)*rim-.01*x/(.22*.22*radius)*peak;
  gradient+=derivative*delta/d;
  rimField=max(rimField,rim);
 }
 return vec4(height,gradient,rimField);
}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float r=length(p);
 float edgeWidth=max(fwidth(r),.001);
 float edge=1.-smoothstep(.78-edgeWidth,.78+edgeWidth,r);
 vec2 sphereXY=p/.78;float sphereZ=sqrt(max(0.,1.-dot(sphereXY,sphereXY)));
 vec4 crater=vec4(0.);float maria=.5;
 if(r<.80){
  crater=craterRelief(p);
  float warpNoise=noise2(p*4.8+vec2(2.1,7.3));
  vec2 warp=.018*vec2(warpNoise-.5,.5-warpNoise);
  maria=.68*noise2((p+warp)*6.7+vec2(4.3,1.8))+.32*noise2((p+warp)*13.4+vec2(4.3,1.8));
 }
 vec3 normal=normalize(vec3(sphereXY-crater.yz*1.25,sphereZ+crater.x*.25));
 float phase=uTime*.12;
 vec3 light=normalize(vec3(cos(phase),.40,sin(phase)));
 float ndl=dot(normal,light);
 float terminator=smoothstep(-.105,.19,ndl);
 float mare=smoothstep(.34,.69,maria);
 float basin=smoothstep(.004,.018,-crater.x);
 float reliefTone=clamp(.10+.90*terminator*(.66+.34*mare),0.,1.);
 
 reliefTone=clamp(reliefTone-basin*.13-crater.w*.025,0.,1.);
 vec2 screen=rot(.35)*p*mix(36.,50.,uQuality);
 float cellDistance=length(fract(screen)-.5);
 float dotRadius=mix(.065,.455,1.-reliefTone);
 float aa=max(fwidth(cellDistance)*.72,.0022);
 float dots=1.-smoothstep(dotRadius-aa,dotRadius+aa,cellDistance);
 vec3 paper=vec3(.947,.888,.755),navy=vec3(.065,.105,.16),copper=vec3(.66,.235,.125);
 float paperGrain=(noise2(pixel*.47)-.5)*.016;
 float paperEdge=1.-.035*smoothstep(.76,1.05,length((2.*pixel-uResolution)/uResolution));
 vec3 result=paper*paperEdge+paperGrain;
 result=mix(result,navy,dots*edge);
 float contours=1.-smoothstep(.024,.088,abs(fract(maria*10.5)-.5));
 float craterRims=smoothstep(.24,.82,crater.w);
 float terminatorEtch=exp(-(ndl*ndl)/.005625);
 float copperLine=max(contours*.30,craterRims*.72);
 copperLine=max(copperLine,terminatorEtch*.20)*edge*smoothstep(-.22,.48,ndl);
 result=mix(result,copper,copperLine*.78);
 float limbDelta=(r-.779)/.0042;float limb=exp(-limbDelta*limbDelta);
 result=mix(result,navy,limb*.82);
 float orbit=1.-smoothstep(.0015,.004,abs(r-.865));
 float angle=atan(p.y,p.x+0.000001),phaseTick=fract((angle+PI)/6.2831853*48.);
 float tick=1.-smoothstep(.025,.075,abs(phaseTick-.5));
 float tickRadius=.865+.009*tick;
 float tickMark=(1.-smoothstep(.0015,.0038,abs(r-tickRadius)))*step(.855,r)*step(r,.88);
 float orbitalMarks=orbit*.16+tickMark*.24;
 result=mix(result,navy,orbitalMarks);
 vec2 frameUV=(2.*pixel-uResolution)/uResolution;
 float frame=1.-smoothstep(.0017,.0042,abs(max(abs(frameUV.x),abs(frameUV.y))-.925));
 result=mix(result,navy,frame*.34);
 float cornerGate=smoothstep(.75,.83,abs(frameUV.x))*smoothstep(.75,.83,abs(frameUV.y));
 float cornerX=1.-smoothstep(.0015,.004,abs(abs(frameUV.x)-.925));
 float cornerY=1.-smoothstep(.0015,.004,abs(abs(frameUV.y)-.925));
 float registration=max(cornerX,cornerY)*cornerGate;
 result=mix(result,copper,registration*.42);
 color=vec4(clamp(result,0.,1.),1.);
}