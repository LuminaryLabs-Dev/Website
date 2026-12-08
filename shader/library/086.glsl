// Penumbral Theatre: a finite amber source stages three suspended forms over a field of soft shadow.
float sdRoundBox2(vec2 p,vec2 b,float r){vec2 q=abs(p)-b;return length(max(q,0.))+min(max(q.x,q.y),0.)-r;}
float sdEllipse2(vec2 p,vec2 r){vec2 q=p/max(r,vec2(.0001));return (length(q)-1.)*min(r.x,r.y);}
float sdDiamond2(vec2 p,vec2 r){return (abs(p.x)/r.x+abs(p.y)/r.y-1.)*min(r.x,r.y)*.72;}
float diskVisibility(float d,float radius){float x=clamp(d/max(radius,.0001),-1.,1.);return .5+(asin(x)+x*sqrt(max(0.,1.-x*x)))/PI;}
float projectedEllipseVisibility(vec2 p,vec2 light,vec2 center,mat2 rotation,float h,float lightHeight,float sourceRadius){float s=1.-h/lightHeight;vec2 shadowCenter=(center-(h/lightHeight)*light)/s;float d=sdEllipse2(rotation*((p-shadowCenter)*s),vec2(.105,.145))/s;return diskVisibility(d,sourceRadius*h/max(lightHeight-h,.0001));}
float projectedRoundBoxVisibility(vec2 p,vec2 light,vec2 center,mat2 rotation,float h,float lightHeight,float sourceRadius){float s=1.-h/lightHeight;vec2 shadowCenter=(center-(h/lightHeight)*light)/s;float d=sdRoundBox2(rotation*((p-shadowCenter)*s),vec2(.080,.125),.035)/s;return diskVisibility(d,sourceRadius*h/max(lightHeight-h,.0001));}
float projectedDiamondVisibility(vec2 p,vec2 light,vec2 center,mat2 rotation,float h,float lightHeight,float sourceRadius){float s=1.-h/lightHeight;vec2 shadowCenter=(center-(h/lightHeight)*light)/s;float d=sdDiamond2(rotation*((p-shadowCenter)*s),vec2(.125,.145))/s;return diskVisibility(d,sourceRadius*h/max(lightHeight-h,.0001));}
vec2 roundBoxNormal(vec2 p,vec2 b,float r){vec2 q=abs(p)-b+vec2(r);vec2 g=max(q,vec2(0.))*sign(p);if(q.x<=0.&&q.y<=0.)g=q.x>q.y?vec2(sign(p.x),0.):vec2(0.,sign(p.y));return normalize(g+vec2(.00001));}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float t=uTime*.35,aspect=uResolution.x/uResolution.y;
 float detail=mix(.45,1.,clamp(uQuality,0.,1.));
 float spread=clamp(aspect/1.3,.72,1.35);
 vec2 light=vec2(.66*sin(t*.88),.68+.070*sin(t*.50+1.1));
 vec2 c0=vec2(-.52*spread+.014*sin(t*.39),-.15+.032*sin(t*.60));
 vec2 c1=vec2(.008*sin(t*.31+1.),-.08+.026*sin(t*.45+1.2));
 vec2 c2=vec2(.52*spread+.016*sin(t*.34+2.),-.14+.036*sin(t*.55+2.1));
 float a0=.11*sin(t*.48),a1=.085*sin(t*.42+1.),a2=-.12*sin(t*.50+2.);
 mat2 r0=rot(-a0),r1=rot(-a1),r2=rot(-a2);
 float height0=.40,height1=.47,height2=.42,lightHeight=1.08,sourceRadius=.078;
 float v0=projectedEllipseVisibility(p,light,c0,r0,height0,lightHeight,sourceRadius);
 float v1=projectedRoundBoxVisibility(p,light,c1,r1,height1,lightHeight,sourceRadius);
 float v2=projectedDiamondVisibility(p,light,c2,r2,height2,lightHeight,sourceRadius);
 float visibility=v0*v1*v2,shadow=1.-visibility;
 float penumbra=max(4.*v0*(1.-v0),max(4.*v1*(1.-v1),4.*v2*(1.-v2)));
 float stageWidth=.90*max(1.,aspect),stageHeight=.90*max(1.,1./aspect);
 float frameCoord=max(abs(p.x)/stageWidth,abs(p.y)/stageHeight);
 float inside=1.-smoothstep(.992,1.012,frameCoord);
 float dist=length((p-light)*vec2(.90,1.));
 float falloff=1./(1.+dist*dist*2.55);
 float wash=exp(-dist*dist*.88);
 float pulse=.955+.045*sin(t*.38+.4);
 vec3 backdrop=vec3(.003,.006,.014);
 vec3 stage=vec3(.008,.016,.032)+vec3(.40,.19,.085)*(.075+.72*falloff)*pulse;
 stage+=vec3(.10,.045,.025)*wash*.16;
 stage=mix(stage,vec3(.006,.014,.032),shadow*.64);
 stage+=vec3(.15,.065,.030)*penumbra*.19;
 float radius=length((p-light)*vec2(.90,1.));
 float ringA=exp(-pow((radius-.205)/.008,2.));
 float ringB=exp(-pow((radius-.355)/.012,2.));
 stage+=vec3(.22,.095,.038)*(ringA*.038+ringB*.016)*wash;
 float gx=abs(fract(p.x*9.)-.5),gy=abs(fract(p.y*9.)-.5);
 float aaX=max(fwidth(p.x*9.)*1.1,.0005),aaY=max(fwidth(p.y*9.)*1.1,.0005);
 float minor=max(1.-smoothstep(0.,aaX,gx),1.-smoothstep(0.,aaY,gy));
 float mx=abs(fract(p.x*3.)-.5),my=abs(fract(p.y*3.)-.5);
 float major=max(1.-smoothstep(0.,max(fwidth(p.x*3.)*1.1,.0005),mx),1.-smoothstep(0.,max(fwidth(p.y*3.)*1.1,.0005),my));
 stage+=vec3(.028,.047,.078)*minor*.18*detail+vec3(.12,.075,.040)*major*.13;
 float vignette=1.-.24*smoothstep(.55,2.10,length(p*vec2(.68,.84)));
 stage*=vignette;
 stage*=1.-smoothstep(.74,.99,frameCoord)*.23;
 vec3 c=mix(backdrop,stage,inside);
 float outerRail=1.-smoothstep(.0025,.010,abs(frameCoord-1.));
 float innerRail=1.-smoothstep(.0025,.008,abs(frameCoord-.972));
 c+=vec3(.46,.27,.12)*outerRail*.26+vec3(.17,.12,.075)*innerRail*.23;
 float d0=sdEllipse2(r0*(p-c0),vec2(.105,.145));
 float d1=sdRoundBox2(r1*(p-c1),vec2(.080,.125),.035);
 float d2=sdDiamond2(r2*(p-c2),vec2(.125,.145));
 for(int i=0;i<3;i++){
  float d=i==0?d0:(i==1?d1:d2);
  vec2 local=i==0?r0*(p-c0):(i==1?r1*(p-c1):r2*(p-c2));
  vec2 center=i==0?c0:(i==1?c1:c2);
  float h=i==0?height0:(i==1?height1:height2);
  float edge=max(.0012,fwidth(d)*.75);
  float body=1.-smoothstep(-edge,edge,d);
  float bevel=exp(-abs(d)*78.);
  vec2 n2=i==0?normalize(local/vec2(.105*.105,.145*.145)+vec2(.00001)):(i==1?roundBoxNormal(local,vec2(.080,.125),.035):normalize(vec2(sign(local.x+.0001)/.125,sign(local.y+.0001)/.145)));
  vec3 n=normalize(vec3(n2*bevel*.44,.94));
  vec3 l=normalize(vec3(light-center,lightHeight-h));
  vec3 v=vec3(0.,0.,1.);
  vec3 halfVector=normalize(l+v);
  float ndl=max(dot(n,l),0.);
  float diffuse=.34+.78*ndl;
  float spec=pow(max(dot(n,halfVector),0.),32.);
  float fres=pow(1.-max(dot(n,v),0.),4.);
  vec3 material=i==0?vec3(.145,.045,.070):(i==1?vec3(.185,.112,.052):vec3(.040,.115,.175));
  vec3 edgeColor=i==0?vec3(.82,.28,.20):(i==1?vec3(1.,.66,.27):vec3(.26,.76,.98));
  float textureField=i==0?sin(length(local)*185.):(i==1?cos(local.y*145.):sin((local.x+local.y)*82.));
  vec3 lit=material*diffuse+edgeColor*bevel*(.075+.32*ndl);
  lit+=vec3(1.,.80,.56)*spec*.30+edgeColor*fres*.085;
  lit*=1.+textureField*.014*detail;
  float glint=exp(-pow((local.x+.028)/.018,2.)-pow((local.y-.045)/.075,2.));
  if(i==0)lit+=vec3(1.,.44,.27)*glint*.13;
  c=mix(c,lit,body);
  c+=edgeColor*bevel*(1.-body)*.018;
 }
 vec2 emitterLocal=rot(-.08*sin(t*.2))*(p-light);
 float housing=sdRoundBox2(emitterLocal,vec2(.116,.036),.018);
 float face=sdRoundBox2(emitterLocal,vec2(.089,.012),.009);
 float housingMask=1.-smoothstep(-.003,.003,housing);
 float faceMask=1.-smoothstep(-.002,.002,face);
 float halo=exp(-dot((p-light)*vec2(1.1,1.),(p-light)*vec2(1.1,1.))*38.);
 c+=vec3(1.,.40,.12)*halo*.31;
 c=mix(c,vec3(.105,.062,.035),housingMask);
 c+=vec3(.55,.32,.14)*exp(-abs(housing)*115.)*.24;
 c=mix(c,vec3(1.,.85,.63),faceMask);
 c+=vec3(1.,.73,.42)*exp(-abs(face)*130.)*.16;
 float endcap0=1.-smoothstep(.004,.009,length(emitterLocal-vec2(-.103,0.)));
 float endcap1=1.-smoothstep(.004,.009,length(emitterLocal-vec2(.103,0.)));
 c=mix(c,vec3(.38,.22,.10),max(endcap0,endcap1)*housingMask*.75);
 float dust=star(p*vec2(24.,28.));
 c+=vec3(1.,.58,.28)*dust*exp(-dist*dist*2.)*.10;
 float grain=(noise2(pixel*.52+vec2(t*.02,0.))-.5)*mix(.30,.62,clamp(uQuality,0.,1.));
 c+=vec3(.008,.010,.015)*grain;
 color=vec4(clamp(c,0.,1.),1.);
}