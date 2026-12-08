float roundBox90(vec2 p,vec2 b,float r){vec2 d=abs(p)-b+r;return length(max(d,0.))+min(max(d.x,d.y),0.)-r;}
float ribbon90(vec2 p,float halfLength,float halfWidth){vec2 d=vec2(abs(p.x)-halfLength,abs(p.y)-halfWidth);return length(max(d,0.))+min(max(d.x,d.y),0.);}
float screen90(vec2 p,mat2 plate,float density,float frequency){vec2 cell=fract(plate*p*frequency)-.5;float d=length(cell*vec2(1.,.92));float radius=.468*sqrt(clamp(density,0.,1.));float aa=max(1.8*frequency/max(1.,min(uResolution.x,uResolution.y)),.002);return (1.-smoothstep(radius-aa,radius+aa,d))*step(.006,density);}
float register90(vec2 p,float size){float d=length(p);float ring=1.-smoothstep(.0025,.005,abs(d-size));float inner=1.-smoothstep(.0015,.003,abs(d-size*.42));float crossX=1.-smoothstep(.0015,.003,abs(p.y));crossX*=1.-smoothstep(size*1.25,size*1.55,abs(p.x));float crossY=1.-smoothstep(.0015,.003,abs(p.x));crossY*=1.-smoothstep(size*1.25,size*1.55,abs(p.y));return max(max(ring,inner),max(crossX,crossY));}
float chip90(vec2 p,vec2 center,vec2 halfSize){return 1.-smoothstep(.0015,.004,roundBox90(p-center,halfSize,.0025));}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float aspect=uResolution.x/uResolution.y;vec2 q=p*vec2(min(1.,1./aspect),min(1.,aspect));
 float duration=max(uDuration,1.);float cycle=6.28318530718*mod(uTime,duration)/duration;float pressure=.5+.5*sin(cycle-.55);
 float fiberA=noise2(vec2(q.x*285.,q.y*18.));
 vec3 stock=vec3(.956,.929,.866);float stockTone=.986+.038*(fiberA-.5);stock*=stockTone;
 float page=roundBox90(q,vec2(.875),.018);float sheet=1.-smoothstep(-.004,.010,page);vec3 desk=vec3(.855,.806,.715);vec3 paper=mix(desk,stock,sheet);float sheetShadow=exp(-max(page,0.)*34.)*(1.-sheet);paper+=vec3(.018,.014,.009)*sheetShadow;
 float frame=1.-smoothstep(.0012,.004,abs(page));float innerFrame=1.-smoothstep(.001,.0035,abs(page+.022));paper=mix(paper,vec3(.34,.29,.22),frame*.34);paper=mix(paper,vec3(.55,.49,.39),innerFrame*.48);
 // Cyan plate: a breathing elliptical ribbon with nested contour harmonics.
 vec2 c=rot(.245+.018*sin(cycle))*(q-vec2(.145,.105)-vec2(.018*sin(cycle),.010*cos(cycle)));
 float ca=atan(c.y,c.x);float cr=length(vec2(c.x*.94,c.y*1.075));
 float cR=.466+.026*sin(3.*ca+.28*sin(cycle))+.012*cos(7.*ca-cycle)+.005*sin(11.*ca+2.*cycle);
 float cd=abs(cr-cR)-.104;cd+=(noise2(c*vec2(18.,23.))-.5)*.004;
 // Magenta plate: a five-lobed rosette with a slower independent registration drift.
 vec2 m=rot(-.342+.014*sin(cycle+1.1))*(q-vec2(-.17,-.075)-vec2(.012*cos(cycle+1.),.015*sin(cycle+1.)));
 float ma=atan(m.y,m.x);float mr=length(m);
 float mR=.418+.052*cos(5.*ma+.18*sin(cycle+1.))+.017*sin(9.*ma-cycle)+.006*cos(13.*ma+2.*cycle);
 float md=mr-mR;md+=(noise2(m*vec2(21.,17.)+4.)-.5)*.0035;
 // Yellow plate: a long undulating ribbon with a subtly changing shoulder.
 vec2 y=rot(.078+.012*cos(cycle+2.))*(q-vec2(.035,-.225)-vec2(.012*sin(cycle+2.),-.016*cos(cycle)));
 float yc=.058*sin(2.8*y.x+.16*sin(cycle))+.021*sin(6.4*y.x-cycle)+.008*cos(10.2*y.x+2.*cycle);
 float yw=.126+.008*sin(3.*y.x+2.*cycle);
 float yd=ribbon90(vec2(y.x,y.y-yc),.525,yw);
 float shapeAA=1.8/max(1.,min(uResolution.x,uResolution.y));
 float cm=1.-smoothstep(-shapeAA,shapeAA,cd);
 float mm=1.-smoothstep(-shapeAA,shapeAA,md);
 float ym=1.-smoothstep(-shapeAA,shapeAA,yd);
 float dc=cm*(.70+.19*sin(7.*c.x+3.*c.y))*(.94+.06*pressure);
 float dm=mm*(.69+.20*cos(7.*ma+mr*8.))*(.94+.06*pressure);
 float dy=ym*(.71+.18*sin(8.*y.x+4.*y.y))*(.94+.06*pressure);
 float frequency=mix(40.,51.,uQuality);
 const mat2 plateC=mat2(.9659258,.2588190,-.2588190,.9659258);
 const mat2 plateM=mat2(.5,.8660254,-.8660254,.5);
 const mat2 plateY=mat2(.9998477,.0174524,-.0174524,.9998477);
 float inkC=screen90(p+vec2(.004*sin(cycle),.003*cos(cycle)),plateC,dc,frequency);
 float inkM=screen90(p+vec2(-.004*cos(cycle+1.),.004*sin(cycle+1.)),plateM,dm,frequency);
 float inkY=screen90(p+vec2(.003*sin(cycle+2.),-.003*cos(cycle+2.)),plateY,dy,frequency);
 // The restrained key plate prints the most important contours, not a fourth broad color field.
 float cEdge=1.-smoothstep(.002,.008,abs(cd+.002));
 float mEdge=1.-smoothstep(.002,.008,abs(md+.002));
 float yEdge=1.-smoothstep(.002,.008,abs(yd+.002));
 float keyline=max(max(cEdge,mEdge),yEdge);float inkK=keyline*.12;
 float inkTooth=.985+.035*(fiberA-.5);
 vec3 absorption=(inkC*vec3(1.36,.13,.045)+inkM*vec3(.07,1.32,.13)+inkY*vec3(.10,.16,1.28)+inkK*vec3(1.12,1.04,.91))*inkTooth;
 vec3 printColor=paper*exp(-absorption);
 printColor=mix(printColor,vec3(.105,.095,.075),keyline*.08);
 float paperVignette=1.-smoothstep(.38,.95,length(q*vec2(.82,1.0)));printColor*=.985+.015*paperVignette;
 // Fine plate-specific contour accents keep the separations readable in the overlaps.
 float cLine=1.-smoothstep(.003,.010,abs(cd+.052));
 float mLine=1.-smoothstep(.003,.010,abs(md+.078));
 float yLine=1.-smoothstep(.003,.010,abs(yd+.058));
 printColor=mix(printColor,vec3(.045,.32,.36),cLine*.10);
 printColor=mix(printColor,vec3(.39,.055,.17),mLine*.10);
 printColor=mix(printColor,vec3(.52,.30,.025),yLine*.10);
 float edge=1.-smoothstep(.0015,.005,abs(max(abs(q.x),abs(q.y))-.835));
 float cropRule=1.-smoothstep(.001,.0035,abs(max(abs(q.x),abs(q.y))-.808));
 printColor=mix(printColor,vec3(.27,.23,.17),edge*.58);printColor=mix(printColor,vec3(.57,.51,.41),cropRule*.55);
 vec2 aq=abs(q);float reg=register90(aq-vec2(.79),.022);
 printColor=mix(printColor,vec3(.14,.13,.11),reg*.78);
 float chipC=chip90(q,vec2(-.060,-.790),vec2(.020,.007));float chipM=chip90(q,vec2(-.020,-.790),vec2(.020,.007));float chipY=chip90(q,vec2(.020,-.790),vec2(.020,.007));float chipK=chip90(q,vec2(.060,-.790),vec2(.020,.007));
 printColor=mix(printColor,vec3(.035,.66,.70),chipC*.88);printColor=mix(printColor,vec3(.78,.045,.36),chipM*.88);printColor=mix(printColor,vec3(.91,.72,.035),chipY*.88);printColor=mix(printColor,vec3(.13,.12,.10),chipK*.88);
 float tickL=1.-smoothstep(.001,.003,abs(q.x+.79));tickL*=1.-smoothstep(.006,.009,abs(q.y));float tickR=1.-smoothstep(.001,.003,abs(q.x-.79));tickR*=1.-smoothstep(.006,.009,abs(q.y));printColor=mix(printColor,vec3(.48,.43,.34),max(tickL,tickR)*.65);
 color=vec4(clamp(printColor,0.,1.),1.);
}
