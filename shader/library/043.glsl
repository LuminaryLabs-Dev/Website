// 43 — Rise and Ruin | Luminary Shader Gallery | 40-second city reclamation cycle.
float lineMask(vec2 p,vec2 a,vec2 b,float w){return 1.-smoothstep(w,w*2.,seg(p,a,b));}
float leafMask(vec2 p,vec2 c,vec2 size,float angle){vec2 q=p-c;q.x+=q.y*angle;float d=length(vec2(q.x/max(.001,size.x),q.y/max(.001,size.y)));return 1.-smoothstep(.72,1.,d);}

void mainImage(out vec4 color,in vec2 px){
    vec2 p=uvp(px);
    float phase=fract(uTime/max(1.,uDuration));
    float cycleTime=phase*6.2831853;
    float rise=smoothstep(.10,.36,phase)*(1.-smoothstep(.62,.88,phase));
    float decay=max(1.-smoothstep(0.,.13,phase),smoothstep(.62,.88,phase));
    float green=decay;
    float cityScale=mix(.24,1.,rise);
    float horizon=-.54;
    float detail=mix(.68,1.,uQuality);

    // A deeper dusk gradient, horizon haze and slow cloud drift establish scale.
    float y=sat(p.y*.5+.5);
    vec3 sky=mix(vec3(.009,.018,.043),vec3(.11,.095,.13),pow(y,.92));
    sky=mix(sky,vec3(.39,.17,.105),exp(-max(0.,p.y+.28)*3.1)*.78);
    sky+=vec3(.035,.065,.095)*smoothstep(.08,.72,p.y);
    vec2 cloudP=vec2(p.x*2.15+cycleTime*.055,p.y*4.2+1.7);
    float cloudField=noise2(cloudP+vec2(sin(cycleTime)*.035,.15*sin(p.x*3.2+cycleTime*.4)));
    float cloudStrata=.5+.5*sin(p.x*3.1-p.y*1.4+cloudField*4.);
    float cloudMask=smoothstep(.49,.70,cloudField)*smoothstep(.02,.60,p.y)*(.58+.42*cloudStrata);
    sky=mix(sky,vec3(.48,.29,.23),cloudMask*.40);
    vec2 sunPos=vec2(-.82,.43);
    float sunD=length(p-sunPos);
    float sunHalo=exp(-sunD*3.3);
    float sunDisk=1.-smoothstep(.066,.074,sunD);
    float rays=(.5+.5*cos(atan(p.y-sunPos.y,p.x-sunPos.x)*13.))*exp(-sunD*2.2);
    sky+=vec3(.42,.18,.075)*sunHalo*.23+vec3(.16,.07,.035)*rays*.045;
    sky=mix(sky,vec3(1.,.69,.39),sunDisk*.88);
    float sunShaft=exp(-abs(p.x-sunPos.x-(p.y-sunPos.y)*.32)*13.)*smoothstep(-.18,.55,p.y);
    sky+=vec3(.12,.045,.018)*sunShaft*.10;
    float haze=exp(-abs(p.y-horizon)*9.);
    sky=mix(sky,vec3(.39,.22,.16),haze*.24);
    vec3 c=sky;

    // Mountain silhouettes and a distant urban band create two additional depth planes.
    float mountainY=-.32+.055*sin(p.x*2.7)+.035*sin(p.x*7.1+1.3)+.018*sin(p.x*13.2+2.4);
    float mountain=1.-smoothstep(.006,.022,abs(p.y-mountainY));
    float mountainBody=step(p.y,mountainY)*step(horizon-.01,p.y);
    c=mix(c,vec3(.075,.085,.105),mountainBody*.88);
    float farCell=floor((p.x+1.9)*6.2);
    float farLocal=fract((p.x+1.9)*6.2)-.5;
    float farH=.105+.19*h2(vec2(farCell,19.));
    float farBody=step(abs(farLocal),.43)*step(horizon-.01,p.y)*step(p.y,horizon+farH);
    c=mix(c,vec3(.105,.12,.14),farBody*.82);

    // Main skyline: a deterministic parcel field with a stepped central landmark.
    float parcel=(p.x+1.72)/.215;
    float id=floor(parcel);
    float localX=fract(parcel)-.5;
    float seed=h2(vec2(id,3.));
    float halfWidth=mix(.30,.43,seed);
    float base=horizon;
    float height=mix(.34,1.16,pow(fract(seed*2.17),.78));
    float landmark=1.-smoothstep(.02,1.05,abs(id-8.));
    height=mix(height,1.28,landmark);
    float damage=fract(seed*5.71);
    float wallLean=.018*sin((p.y-base)*2.7+id*1.9)*decay;
    float brokenRoof=decay*(.035+.11*damage)*(.45+.55*fract(seed*7.1));
    float roofNotch=step(.78,fract(seed*13.+floor(p.x*52.)*.37))*decay*.045;
    float top=base+height*cityScale-brokenRoof-roofNotch;
    float faceU=localX/max(.001,halfWidth);
    float taper=1.-.075*smoothstep(.15,1.,(p.y-base)/max(.05,top-base));
    float body=step(abs(faceU-wallLean),taper)*step(base,p.y)*step(p.y,top);

    // Facade shading separates front plane, side plane and the lit edge.
    float side=smoothstep(.30,.94,faceU);
    float verticalShade=.80+.20*smoothstep(base,top,p.y);
    float facadeNoise=.5+.5*sin(p.y*31.+id*3.7+p.x*9.);
    vec3 facade=mix(vec3(.105,.16,.20),vec3(.025,.045,.067),side);
    facade*=verticalShade*(.94+.06*facadeNoise);
    float edgeLight=1.-smoothstep(.003,.017,abs(abs(faceU)-1.));
    facade+=vec3(.20,.25,.26)*edgeLight*(1.-decay*.65);

    // A varied window lattice: some floors remain lit, others become dark voids.
    vec2 grid=vec2((faceU+1.)*mix(2.8,3.2,uQuality),(p.y-base)*mix(15.2,18.0,uQuality));
    vec2 cell=fract(grid);
    float windowShape=smoothstep(.075,.14,cell.x)*(1.-smoothstep(.82,.90,cell.x))*smoothstep(.10,.17,cell.y)*(1.-smoothstep(.80,.88,cell.y));
    float col=floor(grid.x),row=floor(grid.y);
    float windowSeed=h2(vec2(id*17.+col,row*5.3+id));
    float lit=step(.34,windowSeed);
    float flicker=.91+.09*sin(cycleTime*1.45+id*2.3+row*.8);
    float windows=windowShape*lit*(1.-decay*.92)*flicker;
    float shattered=step(.84,windowSeed)*decay*windowShape;
    facade=mix(facade,vec3(.009,.015,.021),shattered*.92);
    vec3 windowColor=mix(vec3(.98,.54,.22),vec3(.48,.66,.82),step(.91,windowSeed)*.72);
    facade+=windows*windowColor*detail;
    facade+=windowShape*lit*vec3(.13,.052,.018)*exp(-abs(cell.x-.5)*5.)*(1.-decay)*.22;
    float floorBand=1.-smoothstep(.003,.013,abs(fract(grid.y)-.025));
    facade=mix(facade,facade*.54,floorBand*.19);
    float balcony=1.-smoothstep(.004,.016,abs(fract(grid.y*.5)-.48));
    facade=mix(facade,facade*.56,balcony*step(.42,abs(faceU))*.15);
    float verticalBand=1.-smoothstep(.008,.023,abs(fract(grid.x*.5)-.5));
    facade=mix(facade,facade*1.24,verticalBand*.16);

    // Recessed damage bands and branching fractures expose the structure beneath the facade.
    float damageRow=floor((p.y-base)*4.2);
    float damagedFloor=step(.72,h2(vec2(id*9.1,damageRow+4.)))*decay;
    float fractureWarp=.5+.5*sin(p.y*17.+id*4.1+p.x*5.);
    float fractureX=abs(localX-(.10*sin((p.y-base)*6.4+id*1.6)+.025*sin((p.y-base)*17.)+(fractureWarp-.5)*.055));
    float fracture=1.-smoothstep(.003,.014,fractureX);
    fracture*=decay*smoothstep(.12,.78,p.y-base);
    facade=mix(facade,vec3(.012,.023,.031),damagedFloor*.72);
    facade=mix(facade,vec3(.016,.024,.027),fracture*.92);
    float coreCrack=1.-smoothstep(.003,.018,abs(localX-(.035*sin((p.y-base)*5.2+id)+.012*sin((p.y-base)*13.))));
    coreCrack*=body*decay*landmark*smoothstep(.18,.8,p.y-base);
    facade=mix(facade,vec3(.95,.31,.075),coreCrack*.78);
    float exposedEdge=(1.-smoothstep(.004,.019,abs(p.y-top)))*body;
    facade=mix(facade,vec3(.73,.36,.16),exposedEdge*decay*.85);

    // Stepped crown, antenna and rooftop equipment distinguish the central tower.
    float crownY=top+.025*landmark;
    float crown=step(abs(localX),halfWidth*.72)*step(top,p.y)*step(p.y,crownY+.055*landmark)*landmark*step(.7,cityScale);
    float antenna=lineMask(p,vec2(.1075,crownY+.035),vec2(.1075,crownY+.17),.0025)*landmark*step(.7,cityScale);
    float tank=step(abs(localX-.16),.055)*step(top+.015,p.y)*step(p.y,top+.085)*step(.65,cityScale)*landmark;
    float roofType=floor(seed*3.);
    float buildingCenter=-1.72+(id+.5)*.215;
    float roofDome=1.-smoothstep(.018,.027,length(vec2(localX*.72,p.y-top-.026)));
    roofDome*=step(top,p.y)*step(p.y,top+.052)*(1.-landmark)*step(.45,roofType)*step(.7,cityScale);
    float roofAntenna=lineMask(p,vec2(buildingCenter,top+.008),vec2(buildingCenter,top+.078),.0022)*step(1.25,roofType)*step(.7,cityScale);
    float roofTank=step(abs(localX-.16),.035)*step(top+.012,p.y)*step(p.y,top+.074)*step(.7,roofType)*step(.7,cityScale)*(1.-landmark);
    c=mix(c,facade,body);
    c=mix(c,vec3(.20,.24,.25),crown*.8+tank*.55);
    c=mix(c,vec3(.74,.45,.24),antenna*.9);
    c=mix(c,vec3(.17,.23,.25),roofDome*.72+roofTank*.62);
    c=mix(c,vec3(.69,.46,.27),roofAntenna*.86);

    // Facade vines follow the building surface and branch into paired leaves.
    float vineX=halfWidth*.73*sin((p.y-base)*4.2+id*1.4);
    float vineDist=abs(localX-vineX);
    float vineLine=(1.-smoothstep(.004,.016,vineDist))*body*green;
    float vinePhase=(p.y-base)*11.+id*.8;
    float vineRow=floor((p.y-base)*11.);
    float vineWorldX=-1.72+(id+.5+vineX)*.215;
    float vineY=base+(vineRow+.5)/11.;
    float leafGate=step(.58,fract(seed*4.7+vineRow*.37));
    float vineLeaf=max(leafMask(p,vec2(vineWorldX-.022,vineY),vec2(.024,.010),.62),leafMask(p,vec2(vineWorldX+.022,vineY+.025),vec2(.026,.011),-.62))*leafGate*body*green;
    c=mix(c,vec3(.08,.25,.14),vineLine*.92);
    c=mix(c,vec3(.22,.48,.23),vineLeaf*.92);

    // Rubble uses larger irregular cells rather than a uniform particle screen.
    float ground=step(p.y,horizon);
    float soilNoise=noise2(vec2(p.x*6.8,p.y*13.));
    vec3 groundColor=mix(vec3(.018,.031,.034),vec3(.075,.078,.067),soilNoise*.55);
    float curb=1.-smoothstep(.006,.024,abs(p.y-(horizon-.065)));
    groundColor=mix(groundColor,vec3(.16,.13,.095),curb*.42);
    vec2 rubbleCoord=vec2(p.x*10.5+.22*sin(p.y*15.)+.07*sin(p.y*37.),(p.y-horizon)*8.5+.16*sin(p.x*11.));
    vec2 rubbleCell=floor(rubbleCoord);
    vec2 rubbleF=fract(rubbleCoord)-.5;
    float rubbleSeed=h2(rubbleCell+vec2(17.,5.));
    float rubbleSize=mix(.13,.27,rubbleSeed);
    vec2 rubbleOffset=vec2(rubbleSeed,fract(rubbleSeed*17.31))-.5;
    vec2 rockP=(rubbleF-rubbleOffset*.28)*vec2(mix(1.2,2.1,rubbleSeed),mix(1.1,2.0,fract(rubbleSeed*7.13)));
    float rubbleD=length(rockP);
    float rubble=1.-smoothstep(rubbleSize,rubbleSize+.14,rubbleD);
    rubble*=step(.55,rubbleSeed)*decay*step(horizon-.25,p.y)*step(p.y,horizon+.025);
    float rubbleFacet=step(.5,fract(rubbleSeed*31.7));
    vec3 stone=mix(vec3(.10,.09,.075),vec3(.22,.16,.115),rubbleFacet);
    groundColor=mix(groundColor,stone,rubble*.9);
    float asphaltLine=1.-smoothstep(.002,.009,abs(sin(p.x*5.7+soilNoise*2.8)*.018+fract(p.x*1.9)-.5));
    groundColor=mix(groundColor,vec3(.009,.016,.018),asphaltLine*decay*.26);
    c=mix(c,groundColor,ground);

    // A perspective avenue leads into the skyline and anchors the foreground.
    float roadWidth=mix(.015,.24,sat((horizon-p.y)*2.1));
    float roadEdge=1.-smoothstep(.006,.02,abs(abs(p.x-.16*(p.y-horizon)) - roadWidth));
    float roadCenter=1.-smoothstep(.003,.012,abs(p.x-.16*(p.y-horizon)));
    c=mix(c,vec3(.105,.09,.073),roadEdge*ground*.24);
    c=mix(c,vec3(.27,.20,.13),roadCenter*ground*.22);

    float fallenBeam=lineMask(p,vec2(-.92,horizon-.105),vec2(-.63,horizon-.18),.012);
    fallenBeam=max(fallenBeam,lineMask(p,vec2(.48,horizon-.14),vec2(.73,horizon-.205),.009));
    c=mix(c,vec3(.18,.14,.105),fallenBeam*decay*.8);

    // One plant per ground parcel: analytic stems and leaves, with no unbounded loops.
    float plantId=floor((p.x+1.68)/.255);
    float plantLocal=fract((p.x+1.68)/.255)-.5;
    float plantHeight=.12+.24*h2(vec2(plantId,41.));
    float plantSway=sin(cycleTime*.76+plantId*1.9)*.04;
    vec2 root=vec2(0.,horizon-.006);
    vec2 tip=vec2(plantSway,horizon+plantHeight*green);
    vec2 plantPoint=vec2(plantLocal*.255, p.y);
    float stem=lineMask(plantPoint,root,tip,.0038)*green;
    vec2 leafBase=mix(root,tip,.60);
    float leafA=leafMask(plantPoint,leafBase+vec2(-.034,.026),vec2(.035,.013),.48+plantSway*3.);
    float leafB=leafMask(plantPoint,leafBase+vec2(.035,.067),vec2(.038,.014),-.58+plantSway*3.);
    float leafC=leafMask(plantPoint,tip+vec2(-.025,-.025),vec2(.03,.012),.7);
    float plant=(stem*.78+max(leafA,max(leafB,leafC))*.9)*green;
    c=mix(c,vec3(.09,.30,.16),plant);

    // A mature sapling breaks the repeated skyline rhythm as reclamation advances.
    vec2 treeRoot=vec2(1.22,horizon-.006);
    float treeSway=sin(cycleTime*.48+1.7)*.028;
    vec2 treeTop=treeRoot+vec2(treeSway,.37*green);
    vec2 treeLeft=treeRoot+vec2(-.15+treeSway*.5,.25*green);
    vec2 treeRight=treeRoot+vec2(.14+treeSway*.6,.29*green);
    float treeTrunk=lineMask(p,treeRoot,treeTop,.0065)*green;
    float treeBranch=max(lineMask(p,treeTop,treeLeft,.005),lineMask(p,treeTop,treeRight,.005))*green;
    float canopy=max(leafMask(p,treeTop+vec2(-.042,.02),vec2(.062,.031),.38),leafMask(p,treeTop+vec2(.038,.025),vec2(.066,.033),-.28));
    canopy=max(canopy,leafMask(p,treeLeft+vec2(-.026,.026),vec2(.055,.03),.48));
    canopy=max(canopy,leafMask(p,treeRight+vec2(.032,.027),vec2(.06,.032),-.45));
    c=mix(c,vec3(.075,.24,.13),max(treeTrunk,treeBranch));
    c=mix(c,vec3(.16,.39,.19),canopy*green);

    // Construction machinery is visible only during the rising phase.
    float cranePhase=smoothstep(.105,.22,phase)*(1.-smoothstep(.34,.43,phase));
    float crane=lineMask(p,vec2(-.28,.69),vec2(.57,.69),.0045);
    crane=max(crane,lineMask(p,vec2(.1075,.69),vec2(.1075,.98),.004));
    crane=max(crane,lineMask(p,vec2(.1075,.96),vec2(.51,.71),.003));
    crane=max(crane,lineMask(p,vec2(.1075,.77),vec2(.45,.77),.0025));
    crane=max(crane,lineMask(p,vec2(.1075,.90),vec2(.34,.90),.002));
    c=mix(c,vec3(.78,.47,.24),crane*cranePhase*.84);

    // Falling fragments and airborne dust share the decay rhythm.
    vec2 debrisCell=floor(vec2(p.x*28.,p.y*19.));
    float debrisSeed=h2(debrisCell+vec2(3.,9.));
    float fall=fract(debrisSeed+cycleTime*.32);
    vec2 debrisF=fract(vec2(p.x*28.,p.y*19.))-.5;
    float debris=1.-smoothstep(.012,.035,length(debrisF-vec2((debrisSeed-.5)*.35,(fall-.5)*.5)));
    debris*=step(.965,debrisSeed)*decay;
    c+=vec3(.52,.24,.11)*debris*.42;

    color=vec4(tone(c),1.);
}