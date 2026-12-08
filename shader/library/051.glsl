// Cartographic Relief — a living, engraved coastal survey plate.
float crHeight(vec2 q){
 vec2 warp=vec2(noise2(q*1.35+vec2(2.3,-4.1)),noise2(q*1.35+vec2(-6.2,3.8)))-.5;
 vec2 r=q+.22*warp;
 float tectonic=.51+.19*sin(r.x*1.42+.33*sin(r.y*2.1))+.16*cos(r.y*1.78-r.x*.78);
 float broad=fb(r*1.55+vec2(1.4,-2.6));
 float middle=fb(r*3.1+vec2(-3.7,5.2));
 float ridge=1.-abs(2.*noise2(r*4.1+vec2(8.1,-1.3))-1.);
 float detail=2.*noise2(r*10.8+vec2(5.7,2.4))-1.;
 float massif=smoothstep(.44,.68,tectonic+.12*(broad-.5));
 float ridged=pow(max(ridge,0.),1.8);
 return tectonic+.18*(broad-.5)+.12*(middle-.5)+.12*(ridged-.35)*massif+.035*detail;
}
float crInk(float level,float interval,float width){
 float s=level/interval,aa=max(fwidth(s),.0012);
 float d=abs(fract(s+.5)-.5)/aa;
 return 1.-smoothstep(width*.5,width*.5+.82,d);
}
float crSegment(vec2 p,vec2 a,vec2 b,float width){
 return 1.-smoothstep(width,width+fwidth(p.x)+fwidth(p.y),seg(p,a,b));
}
uint crGlyph(int c){
 if(c==65)return 0x231fc62eu; if(c==67)return 0x3c10843eu; if(c==69)return 0x3e17843fu;
 if(c==70)return 0x0217843fu; if(c==71)return 0x1d18f43eu; if(c==72)return 0x231fc631u;
 if(c==73)return 0x3e42109fu; if(c==76)return 0x3e108421u; if(c==79)return 0x1d18c62eu;
 if(c==80)return 0x0217c62fu; if(c==82)return 0x1257c62fu; if(c==84)return 0x0842109fu;
 if(c==78)return 0x2319c631u;
 if(c==48)return 0x1d3ae62eu; if(c==49)return 0x1c4210c4u; if(c==53)return 0x1d183c3fu; return 0u;
}
int crTitleChar(int i){
 if(i==0)return 67; if(i==1)return 65; if(i==2)return 82; if(i==3)return 84; if(i==4)return 79; if(i==5)return 71;
 if(i==6)return 82; if(i==7)return 65; if(i==8)return 80; if(i==9)return 72; if(i==10)return 73; return 67;
}
int crSubChar(int i){if(i==0)return 82;if(i==1)return 69;if(i==2)return 76;if(i==3)return 73;if(i==4)return 69;return 70;}
float crTextLine(vec2 screen,float aspect,float y,int length,int line,float cell){
 vec2 g=(screen-vec2(.055*aspect,y))/cell;
 int col=int(floor(g.x)),row=int(floor(g.y));
 if(col<0||col>=length*6||row<0||row>=6)return 0.;
 int index=col/6,x=col-index*6;if(x>4)return 0.;
 int code=line==0?crTitleChar(index):crSubChar(index);
 uint bit=(crGlyph(code)>>uint(row*5+x))&1u;
 return float(bit);
}
float crIdText(vec2 screen,float aspect){
 vec2 g=(screen-vec2(.055*aspect+.255,.066))/.0025;
 int col=int(floor(g.x)),row=int(floor(g.y));
 if(col<0||col>=18||row<0||row>=6)return 0.;
 int index=col/6,x=col-index*6;if(x>4)return 0.;
 int code=index==0?48:(index==1?53:49);
 return float((crGlyph(code)>>uint(row*5+x))&1u);
}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel),uv=pixel/uResolution;
 float aspect=uResolution.x/uResolution.y;
 vec2 screen=vec2(uv.x*aspect,1.-uv.y);
 vec2 q=rot(.19+.006*sin(uTime*.035))*p+vec2(.0035*uTime,.035*sin(uTime*.06));
 float h=crHeight(q),dh=max(fwidth(h),.00001),coastLevel=.505;
 float land=smoothstep(coastLevel-dh*.55,coastLevel+dh*.55,h);
 float alt=clamp((h-coastLevel)/.42,0.,1.),depth=clamp((coastLevel-h)/.56,0.,1.);
 vec3 sea=mix(vec3(.42,.68,.65),vec3(.025,.15,.24),pow(depth,.72));
 vec3 lowland=vec3(.91,.86,.70),upland=vec3(.73,.62,.43),highland=vec3(.53,.34,.22),summit=vec3(.82,.77,.64);
 vec3 soil=mix(lowland,upland,smoothstep(.04,.53,alt));
 soil=mix(soil,highland,smoothstep(.45,.88,alt));
 soil=mix(soil,summit,smoothstep(.82,1.,alt)*.55);
 vec2 slope=vec2(dFdx(h),dFdy(h))*.24*min(uResolution.x,uResolution.y);
 vec3 n=normalize(vec3(-slope*.78,1.));
 vec3 lightDir=normalize(vec3(-.58,.72,.38));
 float diffuse=dot(n,lightDir);
 float curvature=dFdx(dFdx(h))+dFdy(dFdy(h));
 float ao=clamp(.96-curvature*1250.,.78,1.);
 float shade=clamp(.84+.27*diffuse,.61,1.12)*ao;
 soil*=shade;
 sea*=mix(.84,1.08,smoothstep(-.5,.8,diffuse));
 float shelf=exp(-pow((h-coastLevel)/.048,2.));
 sea=mix(sea,vec3(.58,.77,.69),shelf*.48);
 vec3 c=mix(sea,soil,land);
 float landLevel=(h-coastLevel)*23.,seaLevel=(coastLevel-h)*25.;
 float minor=mix(crInk(seaLevel,1.,.38),crInk(landLevel,1.,.42),land);
 float major=mix(crInk(seaLevel,4.,.92),crInk(landLevel,5.,1.02),land);
 float index=mix(crInk(seaLevel,10.,1.45),crInk(landLevel,10.,1.55),land);
 c=mix(c,mix(vec3(.035,.18,.23),vec3(.30,.20,.13),land),max(minor*.30,major*.64));
 c=mix(c,mix(vec3(.12,.34,.34),vec3(.23,.14,.09),land),index*.74);
 float coast=1.-smoothstep(.55,1.55,abs(h-coastLevel)/dh);
 float innerShore=1.-smoothstep(1.6,3.0,abs(h-coastLevel)/dh);
 c=mix(c,vec3(.77,.84,.70),innerShore*(1.-land)*.48);
 c=mix(c,vec3(.12,.18,.14),coast*land*.96);
 c=mix(c,vec3(.08,.25,.29),coast*(1.-land)*.7);
 float shelfLine=crInk(depth*34.,1.,.34)*(1.-land);
 c=mix(c,vec3(.68,.82,.73),shelfLine*.25);
 // Sparse, screen-stable graticule and a restrained engraved paper surface.
 float grid=max(crInk(q.x*1.7,1.,.34),crInk(q.y*1.7,1.,.34));
 c=mix(c,vec3(.38,.37,.29),grid*.11);
 float detailQuality=mix(.35,1.,clamp(uQuality,0.,1.));
 float fine=noise2(pixel*.78),fiber=noise2(q*74.+vec2(11.,-8.));
 c*=.99+.018*(fine-.5)*detailQuality+.026*(fiber-.5)*detailQuality;
 float hatch=crInk((q.x+q.y*.72)*34.,1.,.32);
 float slopeMask=smoothstep(.32,.88,length(slope));
 c=mix(c,vec3(.27,.20,.13),land*hatch*.075*detailQuality*smoothstep(.20,.68,1.-diffuse)*slopeMask);
 // A low-contrast survey sweep animates the index lines without moving the coast abruptly.
 float survey=.5+.5*sin(uTime*.22+q.x*1.15+q.y*.62);
 c=mix(c,vec3(.89,.74,.49),index*survey*.10);
 // A dotted traverse and a moving survey point add a clear temporal cue.
 vec2 a=vec2(-.66,-.20),b=vec2(-.25,.06),d=vec2(.12,-.02),e=vec2(.58,.28);
 float routeDist=min(min(seg(q,a,b),seg(q,b,d)),seg(q,d,e));
 float routeDash=step(.36,fract(q.x*12.+q.y*7.));
 float route=(1.-smoothstep(.0022,.005,routeDist))*routeDash;
 c=mix(c,vec3(.73,.47,.23),route*.72);
 float loop=fract(uTime*.014);
 float travel=loop<.5?loop*2.:(1.-loop)*2.;
 vec2 vessel=travel<.34?mix(a,b,travel/.34):(travel<.67?mix(b,d,(travel-.34)/.33):mix(d,e,(travel-.67)/.33));
 float pulse=exp(-dot(q-vessel,q-vessel)*1500.);
 float markerRing=1.-smoothstep(.002,.004,abs(length(q-vessel)-.025));
 c=mix(c,vec3(.98,.82,.51),max(pulse,markerRing*.55));
 // Inset plate frame with fine registration ticks.
 float frameX=min(screen.x,aspect-screen.x),frameY=min(screen.y,1.-screen.y);
 float frame=1.-smoothstep(.0012,.0026,min(abs(frameX-.018*aspect),abs(frameY-.022)));
 float innerFrame=1.-smoothstep(.001,.002,min(abs(frameX-.025*aspect),abs(frameY-.029)));
 c=mix(c,vec3(.25,.24,.19),frame*.88);
 c=mix(c,vec3(.72,.65,.49),innerFrame*.68);
 float tickX=step(frameX,.045*aspect)*step(.032,frameY)*step(frameY,.034);
 float tickY=step(frameY,.045)*step(.032*aspect,frameX)*step(frameX,.034*aspect);
 float ticks=max(tickX,tickY)*(1.-smoothstep(.001,.003,min(abs(mod(screen.x*aspect*40.,.04)-.02),abs(mod(screen.y*40.,.04)-.02))));
 c=mix(c,vec3(.35,.31,.24),ticks*.48);
 // A warm paper title cartouche separates the plate identity from the terrain.
 float plaque=step(.045*aspect,screen.x)*step(screen.x,.045*aspect+.35)*step(.024,screen.y)*step(screen.y,.125);
 float plaqueEdge=plaque*(1.-step(.002,min(min(screen.x-.045*aspect,.045*aspect+.35-screen.x),min(screen.y-.024,.125-screen.y))));
 c=mix(c,vec3(.89,.85,.73),plaque*.96);
 c=mix(c,vec3(.30,.28,.22),plaqueEdge*.78);
 // Two-line engraved title and permanent plate number.
 float title=max(crTextLine(screen,aspect,.036,12,0,.0041),crTextLine(screen,aspect,.066,6,1,.0041));
 c=mix(c,vec3(.20,.22,.19),title*.98);
 c=mix(c,vec3(.48,.29,.17),crIdText(screen,aspect)*.96);
 float titleRule=1.-smoothstep(.0008,.0018,abs(screen.y-.097));
 if(screen.x>.055*aspect&&screen.x<.31*aspect)c=mix(c,vec3(.40,.34,.25),titleRule*.7);
 // North arrow and compass rose.
 vec2 cp=screen-vec2(aspect-.075*aspect,.075);
 float compassRing=1.-smoothstep(.0015,.003,abs(length(cp)-.027));
 float compassV=crSegment(cp,vec2(0.,-.026),vec2(0.,.026),.0012);
 float compassH=crSegment(cp,vec2(-.022,0.),vec2(.022,0.),.0012);
 float compassN=crSegment(cp,vec2(0.,.021),vec2(-.008,.004),.002)+crSegment(cp,vec2(0.,.021),vec2(.008,.004),.002);
 float compassS=crSegment(cp,vec2(0.,-.021),vec2(-.008,-.004),.002)+crSegment(cp,vec2(0.,-.021),vec2(.008,-.004),.002);
 c=mix(c,vec3(.24,.23,.18),max(max(compassRing,compassV*.75),max(compassH*.55,compassN)));
 c=mix(c,vec3(.72,.39,.23),compassS*.9);
 // Four-step elevation / bathymetry key.
 vec2 lp=screen-vec2(aspect-.071*aspect,.80);
 float legendBox=step(0.,lp.x)*step(lp.x,.032*aspect)*step(0.,lp.y)*step(lp.y,.145);
 float swatch=legendBox*step(.003,lp.x)*step(lp.x,.026*aspect)*step(.006,lp.y)*step(lp.y,.139);
 float band=floor(lp.y/.034);
 vec3 key=mix(vec3(.035,.17,.25),lowland,step(.5,band));
 key=mix(key,upland,step(1.5,band));key=mix(key,highland,step(2.5,band));
 c=mix(c,key,swatch*.92);
 float legendEdge=legendBox*(1.-swatch);
 c=mix(c,vec3(.34,.31,.24),legendEdge*.72);
 // A short segmented scale bar anchors the map as a survey plate.
 float barY=1.-smoothstep(.001,.0025,abs(screen.y-.925));
 float barX=step(.055*aspect,screen.x)*step(screen.x,.205*aspect);
 float bar=barY*barX;
 float segment=floor((screen.x-.055*aspect)/(.0375*aspect));
 vec3 barCol=mod(segment,2.)<1.?vec3(.22,.22,.18):vec3(.83,.77,.63);
 c=mix(c,barCol,bar*.9);
 float endTick=max(crSegment(screen,vec2(.055*aspect,.913),vec2(.055*aspect,.937),.0012),crSegment(screen,vec2(.205*aspect,.913),vec2(.205*aspect,.937),.0012));
 c=mix(c,vec3(.22,.22,.18),endTick*.9);
 // Soft paper vignette keeps the plate edges tactile, not vignetted black.
 float edge=min(min(uv.x,1.-uv.x),min(uv.y,1.-uv.y));
 c*=.96+.04*smoothstep(0.,.10,edge);
 color=vec4(clamp(c,0.,1.),1.);
}