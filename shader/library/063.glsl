// Kinetic Bauhaus — reconciled composition: editorial primary forms, measured print marks and periodic motion.
float kbCircle(vec2 p,float r){return length(p)-r;}
float kbRoundBox(vec2 p,vec2 b,float r){vec2 q=abs(p)-b+vec2(r);return length(max(q,0.))+min(max(q.x,q.y),0.)-r;}
float kbFill(float d,float aa){return 1.-smoothstep(-aa,aa,d);}
float kbStroke(float d,float w,float aa){return 1.-smoothstep(w-aa,w+aa,abs(d));}
float kbLine(vec2 p,vec2 a,vec2 b,float w,float aa){return 1.-smoothstep(w-aa,w+aa,seg(p,a,b));}
float kbDiamond(vec2 p,float r){return (abs(p.x)+abs(p.y)-r)*.70710678;}
float kbTriangle(vec2 p,float r){return max(.8660254*abs(p.x)+.5*p.y-r*.5,-p.y-r*.5);}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float aspect=uResolution.x/max(1.,uResolution.y);float portrait=1.-smoothstep(.78,1.18,aspect);float aa=1.25/max(1.,min(uResolution.x,uResolution.y));
 float phase=6.2831853*fract(uTime/12.);float t=phase;float s=sin(t),ct=cos(t),s2=sin(2.*t),c2=cos(2.*t);
 vec3 paper=vec3(.92,.86,.735),ink=vec3(.055,.065,.071),red=vec3(.79,.17,.105),blue=vec3(.055,.27,.48),ochre=vec3(.94,.64,.13),cream=vec3(.97,.92,.81);vec3 c=paper;
 float grain=h2(floor(pixel*.82))-.5;c+=vec3(grain*.024);
 float diskR=mix(.49,.32,portrait)*(1.+.022*(s2*.9393727+c2*.3428978));
 vec2 diskPos=mix(vec2(-.48,.19),vec2(-.18,.42),portrait)+vec2(.055*s,.032*(ct*.7960848-s*.6051864));
 float diskShadow=kbFill(kbCircle(p-diskPos-vec2(.022,-.027),diskR+.006),aa*2.5);c=mix(c,ink,.15*diskShadow);
 float disk=kbFill(kbCircle(p-diskPos,diskR),aa);c=mix(c,red,disk);
 // Cream registration seal: a quiet secondary focal point inside the vermilion disc.
 vec2 sealPos=diskPos+vec2(-.205,.18);float sealShadow=kbFill(kbCircle(p-sealPos-vec2(.009,-.012),.078),aa*2.2);c=mix(c,ink,.18*sealShadow);float seal=kbFill(kbCircle(p-sealPos,.073),aa);c=mix(c,cream,seal);float sealEdge=kbStroke(kbCircle(p-sealPos,.073),.003,aa);c=mix(c,ochre,.7*sealEdge);float sealCore=kbFill(kbCircle(p-sealPos+vec2(.012,-.008),.018),aa);c=mix(c,ink,.82*sealCore);
 // Instrument-like ring: concentric scales, rotating dash train and a moving sweep.
 vec2 ringPos=mix(vec2(.52,.43),vec2(.34,.64),portrait)+vec2(.028*(ct*.8253356-s*.5646425),.022*(s*.9689124+ct*.247404));float ringR=mix(.30,.17,portrait);float ringW=mix(.073,.045,portrait);
 vec2 rq=p-ringPos;float ringD=abs(length(rq)-ringR)-ringW;float ringShadow=kbFill(abs(length(rq-vec2(.014,-.018))-ringR)-ringW-.008,aa*2.2);c=mix(c,ink,.16*ringShadow);c=mix(c,ink,kbFill(ringD,aa));
 float ang=atan(rq.y,rq.x);float segment=fract((ang+3.14159265)*24./6.2831853-t/6.2831853);float dash=1.-smoothstep(.31,.39,abs(segment-.5));float outer=kbStroke(length(rq)-(ringR+ringW+.075),.006,aa);c=mix(c,ink,.82*dash*outer);
 float innerRule=kbStroke(length(rq)-(ringR-ringW-.018),.0035,aa);c=mix(c,cream,.42*innerRule);
 float sweepPhase=fract((ang+3.14159265)/6.2831853-t/6.2831853);float sweepBand=1.-smoothstep(.018,.064,abs(sweepPhase-.5));float sweepArc=kbStroke(length(rq)-(ringR+ringW+.105),.005,aa);c=mix(c,ochre,.92*sweepBand*sweepArc);
 float centerRing=kbStroke(length(rq)-ringR*.43,.0025,aa);c=mix(c,ochre,.72*centerRing);float centerCross=kbLine(rq,vec2(-.052,0),vec2(.052,0),.0022,aa)+kbLine(rq,vec2(0,-.052),vec2(0,.052),.0022,aa);c=mix(c,ink,.6*clamp(centerCross,0.,1.));float centerDot=kbFill(kbCircle(rq,.012),aa);c=mix(c,ochre,centerDot);
 vec2 orbitPos=ringPos+vec2(cos(t+.4),sin(t+.4))*(ringR+ringW+.14);float orbitDot=kbFill(kbCircle(p-orbitPos,mix(.025,.018,portrait)),aa);c=mix(c,ochre,orbitDot);
 // Rounded cobalt panel with an inset border, a sparse halftone field and a travelling marker.
 vec2 bluePos=mix(vec2(.34,-.27),vec2(.08,-.07),portrait)+vec2(.04*(ct*.6967067-s*.7173561),.025*(s2*.9800666+c2*.1986693));vec2 blueSize=mix(vec2(.42,.31),vec2(.30,.25),portrait);float blueAngle=mix(.105,.16,portrait)+.19*(s*.6967067+ct*.7173561);vec2 bq=rot(-blueAngle)*(p-bluePos);float blueD=kbRoundBox(bq,blueSize,.018);
 float blueShadow=kbFill(kbRoundBox(bq-vec2(.018,-.024),blueSize+vec2(.004),.02),aa*2.5);c=mix(c,ink,.18*blueShadow);c=mix(c,blue,kbFill(blueD,aa));
 float blueInset=kbStroke(kbRoundBox(bq,blueSize-vec2(.025),.012),.004,aa);c=mix(c,cream,.42*blueInset);
 vec2 dotRegion=bq-vec2(blueSize.x*.43,-blueSize.y*.36);float dotRegionMask=kbFill(kbRoundBox(dotRegion,vec2(blueSize.x*.30,blueSize.y*.20),.012),aa);vec2 dotGrid=dotRegion*vec2(34.,27.);vec2 dotCell=fract(dotGrid)-.5;float dotRadius=.075+.035*(grain+.5);float halftone=1.-smoothstep(dotRadius,dotRadius+.035,length(dotCell));c=mix(c,cream,.36*dotRegionMask*halftone);
 vec2 markerLocal=vec2(blueSize.x*.46*(s*.4794255+ct*.8775826),-blueSize.y*.48);float markerRail=kbLine(bq,vec2(-blueSize.x*.58,-blueSize.y*.48),vec2(blueSize.x*.58,-blueSize.y*.48),.0025,aa);c=mix(c,cream,.36*markerRail);float marker=kbFill(kbCircle(bq-markerLocal,.014),aa);c=mix(c,ochre,marker);
 // Gold structural beam, with a fine etched lower edge.
 vec2 barPos=mix(vec2(-.22,-.55),vec2(-.035,-.56),portrait)+vec2(.035*(ct*(-.5048461)-s*.8632094),.028*(s*.3623578+ct*.9320391));vec2 barSize=mix(vec2(.57,.083),vec2(.39,.068),portrait);float barAngle=mix(-.43,-.24,portrait)+.105*(s*(-.666276)+ct*.7457052);vec2 b2=rot(-barAngle)*(p-barPos);float barD=kbRoundBox(b2,barSize,.009);
 float barShadow=kbFill(kbRoundBox(b2-vec2(.015,-.023),barSize+vec2(.005),.01),aa*2.3);c=mix(c,ink,.19*barShadow);c=mix(c,ochre,kbFill(barD,aa));
 float barEdge=kbStroke(b2.y+barSize.y*.62,.0035,aa)*kbFill(kbRoundBox(b2,barSize,.009),aa);c=mix(c,cream,.32*barEdge);float barEtch=kbLine(b2,vec2(-barSize.x*.72,-barSize.y*.48),vec2(barSize.x*.72,-barSize.y*.48),.0022,aa);c=mix(c,ink,.38*barEtch);
 // A clipped engraving and orbiting accent preserve the original cutout-print signature.
 vec2 hatchP=rot(.63)*(p-diskPos);float hatchPhase=fract(hatchP.x*14.+hatchP.y*1.7+t/6.2831853);float hatchLine=1.-smoothstep(.085,.145,abs(hatchPhase-.5));float hatchClip=kbFill(length(hatchP-vec2(.10,-.11))-diskR*.46,aa);c=mix(c,ink,.82*hatchLine*hatchClip*disk);
 // A small triangle and diamond complete the primary-form vocabulary.
 vec2 triCenter=mix(vec2(-.91,-.43),vec2(-.42,-.29),portrait)+vec2(.045*(c2*.8253356-s2*.5646425),.025*(s2*.8253356+c2*.5646425));float tri=kbFill(kbTriangle(p-triCenter,.105),aa);c=mix(c,ink,.92*tri);
 vec2 diamondPos=mix(vec2(.94,-.12),vec2(.37,-.69),portrait)+vec2(.025*s,0.);vec2 dq=rot(.785)*(p-diamondPos);float diamond=kbFill(kbDiamond(dq,mix(.095,.072,portrait)),aa);c=mix(c,red,diamond);
 // Paper grain is bounded to one hash per pixel to keep the layered composition inexpensive.
 float vignette=1.-.035*smoothstep(.25,1.65,length(p*vec2(.62,1.)));c*=vignette;
 color=vec4(clamp(c,0.,1.),1.);
}