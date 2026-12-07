// Turbine Cutaway — refined engineering plate with layered alloys and traveling flow.
const float TC_TAU=6.28318530718;
float tcAA(float d){return max(1.0/min(uResolution.x,uResolution.y),.00048);}
float tcStroke(float d,float width){float aa=tcAA(d);return 1.-smoothstep(width-aa,width+aa,abs(d));}
float tcRing(float r,float radius,float width){return tcStroke(r-radius,width);}
float tcAngle(float a,float count,float phase){return mod(a-phase+PI/count,TC_TAU/count)-PI/count;}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float r=length(p),a=atan(p.y,p.x+1e-7),time=uTime;
 float phase=time*.62;
 float aspect=uResolution.x/uResolution.y;
 float halfW=max(1.,aspect),halfH=max(1.,1./aspect);

 // Deep instrument-panel field; fine grid yields to the machine silhouette.
 vec2 gf=abs(fract(p*13.+.5)-.5),gm=abs(fract(p*3.25+.5)-.5);
 float gridFine=1.-smoothstep(.012,.032,min(gf.x,gf.y));
 float gridMajor=1.-smoothstep(.006,.019,min(gm.x,gm.y));
 vec3 c=vec3(.008,.020,.031)+gridFine*vec3(.014,.030,.037)+gridMajor*vec3(.012,.026,.032);
 c*=.78+.22*exp(-dot(p,p)*.40);

 // Housing stack: inner liner, machined race, and outer flange.
 float innerRace=tcRing(r,.690,.006)+tcRing(r,.716,.0025)+tcRing(r,.744,.004);
 float casing=tcRing(r,.778,.012)+tcRing(r,.817,.006)+tcRing(r,.842,.010);
 float bevel=smoothstep(.744,.758,r)*(1.-smoothstep(.770,.783,r))*.16+smoothstep(.825,.834,r)*(1.-smoothstep(.840,.849,r))*.13;
 c+=innerRace*vec3(.20,.43,.46)+casing*vec3(.27,.58,.61);
 c+=bevel*vec3(.16,.25,.23);
 c*=1.-exp(-pow((r-.682)/.012,2.))*.18;

 // Fourteen swept airfoils; camber and chord vary continuously along span.
 float rotorA=tcAngle(a,14.,phase);
 float u=clamp((r-.232)/.468,0.,1.);
 float sweep=.162*sin(u*PI*.76)-.038*u;
 float camber=.102*(u-.40)*(u-.40)-.025*u;
 float lateral=r*(rotorA-sweep-camber);
 float chord=.011+.022*sin(PI*u)+.004*(1.-u);
 float bladeD=abs(lateral)-chord;
 float bladeAA=tcAA(bladeD);
 float span=smoothstep(.232,.258,r)*(1.-smoothstep(.682,.709,r));
 float blade=(1.-smoothstep(-bladeAA,bladeAA,bladeD))*span;
 float lightFacing=.5+.5*cos(a-2.25);
 float brushed=.5+.5*cos(u*17.+rotorA*9.);
 vec3 alloy=mix(vec3(.026,.073,.092),vec3(.23,.43,.46),clamp(.38+.26*cos(u*PI)+.18*lightFacing+.08*brushed,0.,1.));
 c=mix(c,alloy,blade);
 float pressure=(1.-smoothstep(.0025,.0065,abs(lateral+chord*.66)))*span;
 float suction=(1.-smoothstep(.0030,.0070,abs(lateral-chord*.80)))*span;
 c+=pressure*vec3(.30,.52,.52)+suction*vec3(.22,.43,.43);
 float rootBand=tcRing(r,.257,.0018)*blade;
 c+=rootBand*vec3(.13,.24,.24);

 // Stationary guide vanes and their recessed seats.
 float guideA=tcAngle(a,12.,.13);
 float guideU=clamp((r-.674)/.078,0.,1.);
 float guideCurve=.10*(guideU-.5)+.012*sin(guideU*PI);
 float guideD=r*(guideA-guideCurve);
 float guideWidth=.0055+.0035*sin(PI*guideU);
 float guideSpan=smoothstep(.672,.684,r)*(1.-smoothstep(.748,.758,r));
 float seat=tcStroke(abs(guideD)-guideWidth-.003,.002)*guideSpan;
 float guide=tcStroke(abs(guideD)-guideWidth,.00135)*guideSpan;
 c+=seat*vec3(.035,.075,.074);
 c=mix(c,vec3(.31,.49,.48),guide*.96);
 c+=tcStroke(guideD+guideWidth*.54,.0010)*guide*vec3(.23,.38,.35);

 // Bearing cartridge with nested races, shaft face and precision fasteners.
 float hubMask=1.-smoothstep(.218,.232,r);
 float hubLight=.40+.22*cos(r*27.)+.15*cos(a*2.-phase*.10);
 vec3 hubMetal=mix(vec3(.018,.045,.055),vec3(.24,.36,.36),clamp(hubLight,0.,1.));
 c=mix(c,hubMetal,hubMask);
 c+=tcRing(r,.239,.0048)*vec3(.50,.72,.67);
 c+=tcRing(r,.213,.0024)*vec3(.10,.22,.22);
 c+=tcRing(r,.181,.0032)*vec3(.31,.50,.47);
 c+=tcRing(r,.153,.0018)*vec3(.12,.23,.22);
 float shaft=1.-smoothstep(.109,.115,r);
 c=mix(c,vec3(.045,.105,.12)+vec3(.13,.18,.15)*exp(-r*19.),shaft);
 c+=tcRing(r,.115,.0022)*vec3(.68,.72,.56);
 float hubFastenerD=length(vec2(r-.192,.192*tcAngle(a,8.,0.)));
 float hubFastener=1.-smoothstep(.004,.007,hubFastenerD);
 c+=hubFastener*vec3(.79,.57,.27)-hubFastener*(1.-smoothstep(.001,.002,hubFastenerD))*vec3(.28,.19,.08);

 // Sectioned right quadrant: visible wall thickness, liners and radial ribs.
 float sectionSide=smoothstep(-.035,.045,p.x);
 float sectionBand=smoothstep(.746,.756,r)*(1.-smoothstep(.843,.852,r))*sectionSide;
 float hatch=1.-smoothstep(.25,.40,abs(fract((p.x+p.y)*78.)-.5));
 float hatchFine=1.-smoothstep(.30,.45,abs(fract((p.x-p.y)*39.)-.5));
 vec3 sectionColor=vec3(.14,.079,.040)+hatch*vec3(.30,.20,.095)+hatchFine*vec3(.07,.055,.030);
 c=mix(c,sectionColor,sectionBand*.96);
 c+=tcRing(r,.753,.0022)*sectionSide*vec3(.94,.65,.30);
 c+=tcRing(r,.848,.0022)*sectionSide*vec3(.66,.46,.23);
 float ribA=tcAngle(a,6.,0.);
 float rib=tcStroke(r*ribA,.0028)*smoothstep(.752,.761,r)*(1.-smoothstep(.835,.844,r))*sectionSide;
 c+=rib*vec3(.62,.43,.21);

 // Six support keys tie the inner stator to the casing without obscuring blades.
 float supportA=tcAngle(a,6.,.0);
 float support=tcStroke(r*supportA,.0021)*smoothstep(.735,.747,r)*(1.-smoothstep(.778,.790,r));
 c+=support*vec3(.22,.37,.36);

 // Outer flange hardware: twelve bolts and two levels of measurement graduations.
 float boltD=length(vec2(r-.800,.800*tcAngle(a,12.,0.)));
 float bolt=1.-smoothstep(.0045,.008,boltD),boltHole=1.-smoothstep(.001,.002,boltD);
 c+=bolt*vec3(.76,.56,.31)-boltHole*vec3(.30,.22,.12);
 float fineTick=tcStroke(r*tcAngle(a,96.,0.),.0010)*smoothstep(.870,.879,r)*(1.-smoothstep(.902,.911,r));
 float majorTick=tcStroke(r*tcAngle(a,12.,0.),.0017)*smoothstep(.865,.876,r)*(1.-smoothstep(.925,.936,r));
 c+=fineTick*vec3(.16,.32,.34)+majorTick*vec3(.39,.64,.60);

 // One moving tracer per radial sector, with a short trailing wake.
 float sectorLocal=tcAngle(a,8.,0.);
 float sectorIndex=mod(floor((a+PI/8.)/(TC_TAU/8.)),8.);
 float travel=fract(time*.145+sectorIndex/8.);
 float fade=smoothstep(0.,.08,travel)*(1.-smoothstep(.90,1.,travel));
 float beadR=mix(.315,.674,travel);
 float beadOffset=.10*sin(travel*PI)+.12;
 float beadD=length(vec2(r-beadR,r*(sectorLocal-beadOffset)));
 float beadHalo=(1.-smoothstep(.006,.018,beadD))*fade;
 float beadCore=(1.-smoothstep(.0025,.006,beadD))*fade;
 float tailR=max(.315,beadR-.050);
 float tailD=length(vec2(r-tailR,r*(sectorLocal-beadOffset+.014)));
 float tail=(1.-smoothstep(.0025,.007,tailD))*fade;
 float qualityMask=mix(step(.5,mod(sectorIndex,2.)),1.,uQuality);
 c+=qualityMask*(beadHalo*vec3(.14,.08,.030)+beadCore*vec3(.88,.47,.16)+tail*vec3(.08,.15,.11));

 // Aspect-aware drafting ring; the extended arc follows the viewport's long axis.
 float longArc=1.;
 if(aspect>1.12) longArc=smoothstep(.28,.62,abs(cos(a)));
 if(aspect<.89) longArc=smoothstep(.28,.62,abs(sin(a)));
 float orbit=tcRing(r,1.015,.0009)+tcRing(r,1.205,.00075)*longArc;
 c+=orbit*vec3(.060,.14,.15);
 float orbitFine=tcStroke(r*tcAngle(a,60.,0.),.00095)*smoothstep(1.012,1.020,r)*(1.-smoothstep(1.068,1.076,r));
 float orbitMajor=tcStroke(r*tcAngle(a,12.,0.),.0015)*smoothstep(1.006,1.016,r)*(1.-smoothstep(1.104,1.114,r));
 c+=orbitFine*vec3(.11,.23,.24)+orbitMajor*vec3(.20,.37,.37);
 float frameX=tcStroke(abs(p.x)-(halfW-.065),.0009)*(1.-smoothstep(halfH-.15,halfH-.08,abs(p.y)));
 float frameY=tcStroke(abs(p.y)-(halfH-.065),.0009)*(1.-smoothstep(halfW-.15,halfW-.08,abs(p.x)));
 c+=(frameX+frameY)*vec3(.025,.055,.060);

 // Subtle warm/cool separation and final contrast roll-off.
 float warmSection=sectionBand*sectionSide;
 c+=warmSection*vec3(.020,.007,.001);
 c*=.88+.12*exp(-dot(p,p)*.30);
 color=vec4(tone(c),1.);
}
