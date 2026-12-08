// Bass Architecture — final pass: a harmonic megachamber driven by a travelling low-frequency field.
// The original four-plane modular tunnel remains the architectural and compositional foundation.
float baPulse(float x){float p=fract(x);return smoothstep(.008,.040,p)*exp(-5.35*p);}
float baLine(float d,float w,float aa){return 1.-smoothstep(w-aa,w+aa,abs(d));}
float baGlow(float d,float k){float x=abs(d)*k;return 1./(1.+x*(1.+x*(.5+x*.3333333)));}
void mainImage(out vec4 color,in vec2 px){
 vec2 p=uvp(px);float aspect=uResolution.x/max(1.,uResolution.y);
 p.y*=min(1.,aspect);p.y+=.064;
 // Four analytic wall intersections retain the source's perspective chamber and direct visual identity.
 float tx=1.72/max(.001,abs(p.x)),ty=1.02/max(.001,abs(p.y));
 bool horizontal=ty<tx;float depth=min(tx,ty);
 float crossCoord=horizontal?p.x*depth:p.y*depth;
 float face=horizontal?(p.y>0.?0.:1.):(p.x>0.?2.:3.);
 vec2 q=vec2(crossCoord*2.32,depth*1.92+.18);
 vec2 id=floor(q),g=fract(q)-.5;
 // Analytic projected pixel footprint keeps bevels and linework stable across the four plane seams.
 float dx=2./max(1.,min(uResolution.x,uResolution.y)),dy=dx*min(1.,aspect);
 float axis=max(.001,horizontal?abs(p.y):abs(p.x));
 float dCross=horizontal?dx:dy,dAxis=horizontal?dy:dx;
 float footprint=max(2.32*depth*dCross,length(vec2(2.32*crossCoord,1.92*depth))*dAxis/axis);
 float aa=clamp(footprint*.54,.0013,.135);
 float visibility=(1.-smoothstep(.105,.47,footprint))*exp(-.018*depth);
 float beat=uTime*uBpm/60.;
 float kick=baPulse(beat-.092*id.y-.018*abs(id.x+.5));
 float barPhase=fract(beat*.25);
 float bar=baPulse(beat*.25-.052*floor(id.y/4.));
 float harmonicA=.5+.5*sin(6.2831853*(beat*.5-q.y*.105));
 float harmonicB=.5+.5*sin(6.2831853*(beat*.75-q.y*.073+id.x*.032));
 float harmonicC=.5+.5*sin(6.2831853*(beat*.25-q.y*.17));
 float depthNorm=clamp(log2(1.+depth)*.255,0.,1.);
 float waveDistance=depthNorm-(1.-barPhase);
 float waveEnvelope=sin(3.14159265*barPhase);
 float wavefront=exp(-waveDistance*waveDistance*112.)*waveEnvelope;
 float waveTail=exp(-abs(waveDistance)*5.0)*.18*waveEnvelope;
 float cell=max(abs(g.x),abs(g.y));
 float panel=1.-smoothstep(-aa,aa,cell-.488);
 float rim=baLine(cell-.457,.010,aa);
 float bevel=baLine(cell-.435,.004,aa);
 float innerRim=baLine(cell-.394,.0035,aa);
 float glass=1.-smoothstep(-aa,aa,cell-.376);
 float screen=1.-smoothstep(-aa,aa,cell-.325);
 float seed=h2(abs(id)+vec2(face*7.1,face*3.7));
 vec3 cyan=vec3(.045,.66,1.0),blue=vec3(.12,.32,.92),magenta=vec3(1.0,.10,.43),amber=vec3(1.0,.52,.14);
 vec3 ink=mix(cyan,magenta,smoothstep(.28,.78,seed));
 ink=mix(ink,amber,smoothstep(.91,.986,seed));
 vec3 faceTint=horizontal?(p.y>0.?vec3(.88,1.0,1.0):vec3(1.0,.76,.64)):(p.x>0.?vec3(.82,.92,1.0):vec3(.68,.82,1.0));
 float corner=1.-smoothstep(.010,.026,length(abs(g)-vec2(.366)));
 float bolt=1.-smoothstep(.009,.018,length(abs(g)-vec2(.443)));
 float spine=baLine(g.x,.0025,aa)+baLine(g.y,.0025,aa);
 float slot=baLine(abs(g.x)-.205,.0035,aa)*(1.-smoothstep(.052,.087,abs(g.y)));
 float slot2=baLine(abs(g.y)-.205,.003,aa)*(1.-smoothstep(.056,.094,abs(g.x)));
 // Smooth, derivative-aware waveform traces replace the earlier aliased high-frequency scribbles.
 float waveY=.090*sin(g.x*9.2+beat*1.72+seed*6.28318)+.026*sin(g.x*18.4-beat*.94+seed*3.1);
 float waveD=g.y-waveY;
 float waveTrace=baLine(waveD,.0038,aa)*screen;
 float waveEcho=baLine(waveD-.018,.0025,aa)*screen;
 float barX=fract((g.x+.33)*9.)-.5;
 float barHeight=.035+.125*(.5+.5*sin(beat*1.5707963+floor((g.x+.33)*9.)*.81+seed*6.28318));
 float barWidth=1.-smoothstep(.027,.027+aa,abs(barX));
 float barMask=(1.-smoothstep(barHeight-aa,barHeight+aa,abs(g.y+.17)))*barWidth*screen;
 float barTop=baLine(abs(g.y+.17)-barHeight,.0028,aa)*barWidth*screen;
 float scanPhase=fract(g.y*14.+beat*.10+seed);
 float scan=baLine(scanPhase-.5,.020,aa*.35)*glass;
 float spec=baGlow(g.x*.8-g.y*.6,14.)*glass;
 float bevelHi=baLine(cell-.438,.003,aa)*step(g.x+g.y,0.);
 float bevelLo=baLine(cell-.438,.003,aa)*(1.-step(g.x+g.y,0.));
 float centerLight=exp(-dot(g,g)*7.8);
 float activity=.24+1.95*kick+.88*wavefront+.30*bar;
 vec3 module=panel*vec3(.002,.0045,.010);
 module+=rim*vec3(.014,.032,.060)+bevelHi*vec3(.24,.38,.52)+bevelLo*vec3(.009,.020,.035);
 module+=innerRim*ink*(.20+.74*activity);
 module+=glass*(vec3(.003,.009,.020)+ink*(.008+.024*harmonicA));
 module+=screen*ink*(.010+.040*centerLight);
 module+=baGlow(cell-.401,36.)*ink*(.020+.17*kick+.14*wavefront);
 module+=slot*ink*(.10+.42*bar)+slot2*ink*(.08+.24*harmonicB);
 module+=waveTrace*mix(ink,vec3(.92,.98,1.),.24)*(.30+.72*harmonicA+.30*wavefront);
 module+=waveEcho*ink*(.10+.18*harmonicB);
 module+=barMask*mix(ink,amber,.22)*(.22+.62*harmonicC)+barTop*vec3(.40,.82,1.)*(.18+.48*kick);
 module+=scan*ink*(.018+.07*kick)+spec*vec3(.58,.82,1.)*.085;
 module+=corner*ink*(.10+.36*bar)+bolt*vec3(.22,.34,.48);
 module+=spine*vec3(.007,.014,.026);
 // Paired cross-trusses and their bright lips make the ceiling/floor read as constructed structure.
 float railY=1.-smoothstep(.019,.046,abs(fract(q.y*.25)-.5));
 float railX=1.-smoothstep(.017,.042,abs(fract(q.x*.25)-.5));
 float railEdge=max(baLine(fract(q.y*.25)-.462,.0035,aa*.32),baLine(fract(q.x*.25)-.462,.0035,aa*.32));
 vec3 truss=vec3(.004,.010,.023)+vec3(.012,.032,.060)*(railY+railX);
 truss+=railEdge*vec3(.12,.32,.56)*(.38+.92*bar+.82*wavefront);
 module=mix(module,truss,max(railY,railX)*.83);
 float wall=horizontal?(face<.5?1.:.73):(face<2.5?.86:.68);
 vec3 c=vec3(.0007,.0017,.005)+visibility*module*wall*faceTint;
 // A low-frequency pressure front sweeps the walls, then dissipates into the aperture.
 c+=visibility*ink*faceTint*wavefront*(.050+.25*harmonicA)*wall;
 c+=visibility*vec3(.020,.15,.29)*waveTail*wall;
 // Central resonator: nested rings, indexed radial marks and a slow rotating phase hand.
 float r=length(p*vec2(1.,1.16));
 float gateR=.088+.010*(1.-abs(2.*barPhase-1.));
 float gateOuter=baLine(r-gateR,.004,.0017);
 float gateInner=baLine(r-(gateR-.015),.0025,.0017);
 float gateRing=baLine(r-(gateR+.018),.0018,.0017);
 float gateHalo=baGlow(r-gateR,92.);
 float gateCore=exp(-r*24.);
 float gateAngle=atan(p.y,p.x);
 float dial=fract(gateAngle*24./6.2831853+beat*.045);
 float ticks=baLine(dial-.5,.030,.006)*step(r,gateR+.022);
 c+=vec3(.045,.27,.52)*gateHalo*(.10+.25*kick);
 c+=vec3(.12,.66,1.)*gateOuter*(.20+.68*bar+.12*harmonicB);
 c+=vec3(1.,.20,.48)*gateInner*(.12+.36*harmonicA);
 c+=vec3(.22,.58,.90)*gateRing*(.10+.25*harmonicC);
 c+=vec3(.34,.78,1.)*ticks*(.10+.34*bar);
 c+=vec3(.014,.055,.12)*gateCore*(.42+.58*harmonicC);
 c+=vec3(.002,.010,.025)*exp(-r*5.4);
 // Controlled vignette retains the dark perimeter and directs attention to the resonator.
 c*=1.-.17*smoothstep(.74,2.16,length(p));
 color=vec4(tone(c),1.);
}