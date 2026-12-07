// Kinetic Bauhaus — an editorial system of moving primary forms and measured print marks.
float kbCircle(vec2 p,float r){return length(p)-r;}
float kbRoundBox(vec2 p,vec2 b,float r){vec2 q=abs(p)-b+vec2(r);return length(max(q,0.))+min(max(q.x,q.y),0.)-r;}
float kbFill(float d,float aa){return 1.-smoothstep(-aa,aa,d);}
float kbStroke(float d,float w,float aa){return 1.-smoothstep(w-aa,w+aa,abs(d));}
float kbLine(vec2 p,vec2 a,vec2 b,float w,float aa){return 1.-smoothstep(w-aa,w+aa,seg(p,a,b));}
float kbDiamond(vec2 p,float r){return (abs(p.x)+abs(p.y)-r)*.70710678;}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float aspect=uResolution.x/max(1.,uResolution.y);float portrait=1.-smoothstep(.78,1.18,aspect);float aa=1.25/max(1.,min(uResolution.x,uResolution.y));float t=uTime;
 vec3 paper=vec3(.91,.85,.72),ink=vec3(.055,.065,.071),red=vec3(.79,.17,.105),blue=vec3(.055,.27,.48),ochre=vec3(.94,.64,.13),cream=vec3(.97,.92,.81);vec3 c=paper;
 float drift=sin(t*.34);
 vec2 diskPos=mix(vec2(-.48,.19),vec2(-.14,.52),portrait)+vec2(.012*sin(t*.31),.028*drift);float diskR=mix(.49,.34,portrait)*(1.+.012*sin(t*.47));
 float diskShadow=kbFill(kbCircle(p-diskPos-vec2(.022,-.027),diskR+.006),aa*2.5);c=mix(c,ink,.15*diskShadow);
 float disk=kbFill(kbCircle(p-diskPos,diskR),aa);c=mix(c,red,disk);
 vec2 sealPos=diskPos+vec2(-.205,.18);float sealShadow=kbFill(kbCircle(p-sealPos-vec2(.009,-.012),.078),aa*2.2);c=mix(c,ink,.18*sealShadow);float seal=kbFill(kbCircle(p-sealPos,.073),aa);c=mix(c,cream,seal);float sealEdge=kbStroke(kbCircle(p-sealPos,.073),.003,aa);c=mix(c,ochre,.7*sealEdge);float sealCore=kbFill(kbCircle(p-sealPos+vec2(.012,-.008),.018),aa);c=mix(c,ink,.82*sealCore);
 vec2 ringPos=mix(vec2(.52,.43),vec2(.28,.49),portrait)+vec2(.018*cos(t*.29),.014*sin(t*.37));float ringR=mix(.30,.225,portrait);float ringW=mix(.073,.055,portrait);
 vec2 rq=p-ringPos;float ringD=abs(length(rq)-ringR)-ringW;float ringShadow=kbFill(abs(length(rq-vec2(.014,-.018))-ringR)-ringW-.008,aa*2.2);c=mix(c,ink,.16*ringShadow);c=mix(c,ink,kbFill(ringD,aa));
 float ang=atan(rq.y,rq.x);float segment=fract((ang+3.14159265)*24./6.2831853+t*.022);float dash=1.-smoothstep(.31,.39,abs(segment-.5));float outer=kbStroke(length(rq)-(ringR+ringW+.075),.006,aa);c=mix(c,ink,.82*dash*outer);
 float innerRule=kbStroke(length(rq)-(ringR-ringW-.018),.0035,aa);c=mix(c,cream,.42*innerRule);
 float sweepPhase=fract((ang+3.14159265)/6.2831853-t*.047);float sweepBand=1.-smoothstep(.018,.064,abs(sweepPhase-.5));float sweepArc=kbStroke(length(rq)-(ringR+ringW+.105),.005,aa);c=mix(c,ochre,.92*sweepBand*sweepArc);
 float centerRing=kbStroke(length(rq)-ringR*.43,.0025,aa);c=mix(c,ochre,.72*centerRing);float centerCross=kbLine(rq,vec2(-.052,0),vec2(.052,0),.0022,aa)+kbLine(rq,vec2(0,-.052),vec2(0,.052),.0022,aa);c=mix(c,ink,.6*clamp(centerCross,0.,1.));float centerDot=kbFill(kbCircle(rq,.012),aa);c=mix(c,ochre,centerDot);
 vec2 bluePos=mix(vec2(.34,-.27),vec2(.08,-.035),portrait)+vec2(.018*sin(t*.28+1.1),.018*cos(t*.33));vec2 blueSize=mix(vec2(.42,.31),vec2(.355,.255),portrait);float blueAngle=mix(.105,.16,portrait)+.045*sin(t*.39+1.4);vec2 bq=rot(-blueAngle)*(p-bluePos);float blueD=kbRoundBox(bq,blueSize,.018);
 float blueShadow=kbFill(kbRoundBox(bq-vec2(.018,-.024),blueSize+vec2(.004),.02),aa*2.5);c=mix(c,ink,.18*blueShadow);c=mix(c,blue,kbFill(blueD,aa));
 float blueInset=kbStroke(kbRoundBox(bq,blueSize-vec2(.025),.012),.004,aa);c=mix(c,cream,.42*blueInset);
 vec2 dotRegion=bq-vec2(blueSize.x*.43,-blueSize.y*.36);float dotRegionMask=kbFill(kbRoundBox(dotRegion,vec2(blueSize.x*.30,blueSize.y*.20),.012),aa);vec2 dotGrid=dotRegion*vec2(34.,27.);vec2 dotCell=fract(dotGrid)-.5;float dotRadius=.075+.035*h2(floor(dotGrid)+vec2(4.,9.));float halftone=1.-smoothstep(dotRadius,dotRadius+.035,length(dotCell));c=mix(c,cream,.36*dotRegionMask*halftone);
 vec2 barPos=mix(vec2(-.22,-.55),vec2(-.035,-.43),portrait)+vec2(.018*cos(t*.31+.8),.018*sin(t*.36));vec2 barSize=mix(vec2(.57,.083),vec2(.43,.068),portrait);float barAngle=mix(-.43,-.24,portrait)+.075*sin(t*.32+.7);vec2 b2=rot(-barAngle)*(p-barPos);float barD=kbRoundBox(b2,barSize,.009);
 float barShadow=kbFill(kbRoundBox(b2-vec2(.015,-.023),barSize+vec2(.005),.01),aa*2.3);c=mix(c,ink,.19*barShadow);c=mix(c,ochre,kbFill(barD,aa));
 float barEdge=kbStroke(b2.y+barSize.y*.62,.0035,aa)*kbFill(kbRoundBox(b2,barSize,.009),aa);c=mix(c,cream,.32*barEdge);float barEtch=kbLine(b2,vec2(-barSize.x*.72,-barSize.y*.48),vec2(barSize.x*.72,-barSize.y*.48),.0022,aa);c=mix(c,ink,.38*barEtch);
 vec2 hatchP=rot(.63+.12*sin(t*.19))*(p-diskPos);float hatchPhase=fract(hatchP.x*14.+hatchP.y*1.7+t*.035);float hatchLine=1.-smoothstep(.085,.145,abs(hatchPhase-.5));float hatchClip=kbFill(length(hatchP-vec2(.10,-.11))-diskR*.46,aa);c=mix(c,ink,.82*hatchLine*hatchClip*disk);
 vec2 orbitPos=ringPos+vec2(cos(t*.58+.4),sin(t*.58+.4))*(ringR+ringW+.14);float orbitDot=kbFill(kbCircle(p-orbitPos,mix(.025,.018,portrait)),aa);c=mix(c,ochre,orbitDot);
 vec2 diamondPos=mix(vec2(.94,-.12),vec2(.37,-.69),portrait)+vec2(.012*sin(t*.44),0.);vec2 dq=rot(.785)*(p-diamondPos);float diamond=kbFill(kbDiamond(dq,mix(.095,.072,portrait)),aa);c=mix(c,red,diamond);
 vec2 markerLocal=vec2(blueSize.x*.46*sin(t*.62+.5),-blueSize.y*.48);float markerRail=kbLine(bq,vec2(-blueSize.x*.58,-blueSize.y*.48),vec2(blueSize.x*.58,-blueSize.y*.48),.0025,aa);c=mix(c,cream,.36*markerRail);float marker=kbFill(kbCircle(bq-markerLocal,.014),aa);c=mix(c,ochre,marker);
 float railY=mix(-.77,-.82,portrait);float rail=kbLine(p,vec2(mix(-1.22,-.52,portrait),railY),vec2(mix(1.22,.52,portrait),railY),.0035,aa);c=mix(c,ink,.82*rail);
 float endL=kbFill(kbCircle(p-vec2(mix(-1.22,-.52,portrait),railY),.009),aa);float endR=kbFill(kbCircle(p-vec2(mix(1.22,.52,portrait),railY),.009),aa);c=mix(c,ochre,max(endL,endR));
 float register=kbLine(p,vec2(mix(-1.22,-.52,portrait),.88),vec2(mix(-1.22,-.52,portrait)+.06,.88),.0025,aa)+kbLine(p,vec2(mix(1.22,.52,portrait)-.06,.88),vec2(mix(1.22,.52,portrait),.88),.0025,aa);c=mix(c,ink,.45*clamp(register,0.,1.));
 float frameX=mix(1.63,.625,portrait);float frame=kbStroke(kbRoundBox(p,vec2(frameX,.925),.006),.0022,aa);c=mix(c,ink,.12*frame);
 float sideRule=kbLine(p,vec2(mix(-1.38,-.59,portrait),-.72),vec2(mix(-1.38,-.59,portrait),.70),.002,aa);c=mix(c,ink,.25*sideRule);
 float grain=h2(floor(pixel)+vec2(19.,7.))-.5;float fiber=noise2(p*vec2(54.,330.)+vec2(8.,3.))-.5;float fleck=step(.997,h2(floor(pixel*.62)+vec2(31.,17.)));c+=vec3(grain*.021+fiber*.016-fleck*.022);
 float vignette=1.-.035*smoothstep(.25,1.65,length(p*vec2(.62,1.)));c*=vignette;
 color=vec4(clamp(c,0.,1.),1.);
}
