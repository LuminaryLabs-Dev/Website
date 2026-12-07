float edge(float d){return 1.-smoothstep(-max(fwidth(d),.0008),max(fwidth(d),.0008),d);}
float band(float y,float a,float b){float w=max(fwidth(y),.001);return smoothstep(a-w,a+w,y)*(1.-smoothstep(b-w,b+w,y));}
float hfast(vec2 p){vec2 q=fract(p*vec2(.1031,.1030));q+=dot(q,q.yx+33.33);return fract((q.x+q.y)*q.x);}
float nfast(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(hfast(i),hfast(i+vec2(1.,0.)),f.x),mix(hfast(i+vec2(0.,1.)),hfast(i+1.),f.x),f.y);}
float fb2(vec2 p){float v=.0;v+=.667*nfast(p);p=rot(.57)*p*2.03+7.;v+=.333*nfast(p);return v;}
float rectD(vec2 p,vec2 b){vec2 d=abs(p)-b;return length(max(d,0.))+min(max(d.x,d.y),0.);}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float t=uTime;float detail=mix(.55,1.,uQuality);float horizon=-.18+.006*sin(p.x*1.8);
 float skyV=sat((p.y-horizon)/1.25);vec3 lowSky=mix(vec3(.96,.39,.22),vec3(.48,.22,.29),smoothstep(.08,.60,skyV));vec3 c=mix(lowSky,vec3(.035,.065,.145),smoothstep(.54,1.,skyV));
 c+=vec3(.035,.018,.035)*exp(-pow((p.y-.12)*3.4,2.));
 vec2 sunP=vec2(-.44,.27);float sunR=length(p-sunP);c+=vec3(.38,.16,.075)*exp(-sunR*4.2);float sun=1.-smoothstep(.145,.151,sunR);c=mix(c,vec3(1.,.78,.48),sun);
 float cloudY=.39+.055*sin(p.x*2.1)+.018*sin(p.x*6.2);float cloudN=fb2(p*vec2(2.0,12.0)+vec2(t*.018,-.3));float cloudEnv=exp(-pow((p.y-cloudY)*5.0,2.));float clouds=smoothstep(.48,.76,cloudN)*cloudEnv;
 float cloud2N=nfast(p*vec2(3.3,17.)+vec2(-t*.012,3.7));float cloud2Y=.16+.025*sin(p.x*3.1);float cloud2=smoothstep(.55,.78,cloud2N)*exp(-pow((p.y-cloud2Y)*8.,2.));
 c=mix(c,vec3(.56,.30,.30),clouds*.55);c=mix(c,vec3(.96,.54,.34),cloud2*.36);
 float cirrus=pow(max(0.,sin(p.x*7.2+nfast(p*vec2(1.3,20.)+vec2(-t*.01,6.))*2.8+t*.025)),18.)*exp(-pow((p.y-.69-.035*sin(p.x*2.))*12.,2.));c=mix(c,vec3(.57,.48,.52),cirrus*.22);
 float horizonHaze=exp(-abs(p.y-horizon)*18.);c=mix(c,vec3(.97,.52,.34),horizonHaze*.16);
 // Distant headlands anchor the horizon without competing with the beacon.
 float farY=horizon+.018*sin(p.x*3.1)+.012*sin(p.x*8.3+1.);float headland=(1.-smoothstep(-.20,.12,abs(p.x+.95)))*(1.-smoothstep(farY-.01,farY+.01,p.y));c=mix(c,vec3(.20,.22,.27),headland*.72);
 // The rotating beacon is a widening, attenuated angular shaft, not a screen-space glow.
 vec2 lamp=vec2(.34,.43),ld=p-lamp;float angle=t*.36+.28;vec2 dir=vec2(cos(angle),sin(angle));float along=dot(ld,dir);float side=abs(ld.x*dir.y-ld.y*dir.x);float beamWidth=.0045+max(along,0.)*.020;float beam=smoothstep(.015,.11,along)*(1.-smoothstep(beamWidth*.52,beamWidth,side))*exp(-max(along,0.)*.60);
 float beamHaze=smoothstep(.015,.14,along)*(1.-smoothstep(beamWidth*1.4,beamWidth*2.9,side))*exp(-max(along,0.)*.44);
 c+=vec3(1.,.68,.40)*beam*.56*(.78+.22*cloudEnv);c+=vec3(.78,.45,.29)*beamHaze*.052*(.7+.3*cloudEnv);
 // Water: two interacting swell directions, depth falloff and broken sunset reflections.
 float depth=max(horizon-p.y,0.);vec3 water=mix(vec3(.095,.235,.27),vec3(.012,.045,.085),sat(depth*1.25));
 float ph1=depth*18.+p.x*2.7-t*.92+.58*sin(p.x*3.8+depth*4.1);float ph2=depth*37.+p.x*7.4-t*1.58+.32*sin(p.x*5.1-depth*3.2);float ph3=depth*64.+p.x*13.2-t*2.32;
 float crest1=pow(max(0.,cos(ph1)),22.);float crest2=pow(max(0.,cos(ph2)),30.);float crest3=pow(max(0.,cos(ph3)),38.);
 water+=vec3(.046,.103,.108)*crest1+vec3(.030,.066,.069)*crest2+vec3(.012,.025,.027)*crest3;
 float trough=sin(ph1+.7)*.5+.5;water*=.95+.05*trough;
 float grain=nfast(vec2(p.x*37.+t*.12,depth*45.))-0.5;water+=vec3(.018,.031,.031)*grain*detail;
 float dhdx=.009*cos(ph1)*2.7+.003*cos(ph2)*7.4+.001*cos(ph3)*13.2;float dhdz=.009*cos(ph1)*18.+.003*cos(ph2)*37.+.001*cos(ph3)*64.;vec3 waveN=normalize(vec3(-dhdx*7.,1.,-dhdz*7.));vec3 viewDir=normalize(vec3(0.,.52,1.));vec3 lightDir=normalize(vec3(-.32,.76,.55));float spec=pow(max(dot(reflect(-lightDir,waveN),viewDir),0.),34.);water+=vec3(.19,.28,.29)*spec*mix(.15,.22,detail);
 float sunTrack=exp(-abs(p.x-sunP.x-.025*sin(depth*4.-t*.28))*5.4);float sunGlint=pow(max(0.,cos(depth*31.-t*1.85+p.x*4.2)),18.);water+=vec3(.96,.51,.26)*sunTrack*sunGlint*exp(-depth*1.1)*.31;
 float lighthouseTrack=exp(-abs(p.x-(.34+.016*sin(depth*5.-t*.4)))*8.6)*exp(-depth*1.4);float beaconGlint=pow(max(0.,cos(depth*28.-t*1.7+p.x*3.)),20.);water+=vec3(.98,.68,.39)*lighthouseTrack*beaconGlint*.22;
 float rayWater=smoothstep(.02,.13,along)*(1.-smoothstep(.012+depth*.025,.032+depth*.055,side))*exp(-max(along,0.)*.92);
 water+=vec3(.96,.58,.32)*rayWater*.19*(.38+.62*crest1);
 float whitecap=pow(max(0.,cos(ph1+1.4)),28.)*smoothstep(.48,.82,nfast(vec2(p.x*26.,depth*22.+t*.4)));water+=vec3(.27,.36,.34)*whitecap*.17;
 float surfaceLine=exp(-abs(p.y-horizon)*120.);water+=vec3(.35,.50,.47)*surfaceLine*.22;
 float sea=1.-smoothstep(horizon-.001,horizon+.001,p.y);c=mix(c,water,sea);
 // Foam gathers around the islet and breaks into short, moving flecks.
 float rockX=p.x-.34;float rockTop=-.205+.020*sin(rockX*9.)+.010*sin(rockX*23.)+.006*(nfast(vec2(rockX*28.,2.))- .5);float foamDist=abs(p.y-rockTop);float foamNoise=nfast(vec2(p.x*34.+t*.11,t*.68+2.));float foam=exp(-foamDist*145.)*(1.-smoothstep(.30,.49,abs(rockX)))*smoothstep(.27,.62,foamNoise);c=mix(c,vec3(.75,.83,.78),foam*.62);
 // A broad, irregular basalt islet with a warm wet rim and layered rock.
 float rockBottom=-.49+.018*sin(rockX*8.+1.)+.009*sin(rockX*19.);float rockV=sat((p.y-rockBottom)/max(.05,rockTop-rockBottom));float rockWidth=.455-.105*abs(2.*rockV-1.)+.016*sin(rockX*16.+p.y*11.)+.008*sin(rockX*31.-p.y*17.);float rockEdge=abs(rockX)-rockWidth+.006*sin(p.y*39.+p.x*17.);float rockMask=edge(rockEdge)*smoothstep(rockBottom-.012,rockBottom+.012,p.y)*(1.-smoothstep(rockTop-.012,rockTop+.012,p.y));
 float stoneN=fb2(vec2(p.x*18.+p.y*2.,p.y*27.));vec3 rock=mix(vec3(.014,.027,.039),vec3(.16,.155,.145),sat(stoneN*.95+(.28-p.y)*.50));
 float strata=sin(p.x*26.+p.y*10.+nfast(p*15.)*2.8);rock+=vec3(.065,.050,.037)*pow(max(0.,strata),16.)*.42;
 float fracture=pow(max(0.,sin(p.x*39.+p.y*7.+nfast(p*23.)*3.)),25.);rock-=vec3(.026,.028,.027)*fracture;
 float lichen=pow(nfast(p*vec2(57.,43.)),9.)*rockMask;rock+=vec3(.12,.13,.095)*lichen*.18*detail;
 float wetRim=exp(-abs(p.y-rockTop)*82.);rock+=vec3(.21,.23,.20)*wetRim;
 c=mix(c,rock,rockMask);
 float outerFoam=exp(-abs(p.y-rockTop)*115.)*(1.-smoothstep(.27,.49,abs(rockX)))*(1.-rockMask)*smoothstep(.22,.70,nfast(vec2(p.x*31.+t*.18,depth*27.)));c=mix(c,vec3(.74,.82,.76),outerFoam*.50);
 // Tapered masonry tower, with painted bands and an illuminated lantern room.
 vec2 q=p-vec2(.34,-.285);float ty=sat((q.y-.015)/.66);float towerHalf=mix(.092,.057,ty);float towerD=max(abs(q.x)-towerHalf,max(.015-q.y,q.y-.675));float tower=edge(towerD);
 vec3 wall=mix(vec3(.39,.35,.32),vec3(.88,.78,.64),sat(q.x*3.5+.48));wall*=.92+.08*nfast(q*vec2(28.,42.));
 float redBand=max(band(q.y,.14,.235),max(band(q.y,.36,.455),band(q.y,.57,.635)));wall=mix(wall,vec3(.30,.075,.065),redBand);
 float mortar=band(q.y,.08,.086)+band(q.y,.29,.296)+band(q.y,.51,.516)+band(q.y,.405,.409);wall=mix(wall,vec3(.28,.25,.22),mortar*.42);
 float blockSeam=band(q.x,-.002,.002)*(band(q.y,.09,.18)+band(q.y,.31,.40)+band(q.y,.53,.62));wall=mix(wall,vec3(.35,.30,.25),blockSeam*.34);
 float masonry=nfast(q*vec2(42.,57.));wall*=.96+.045*masonry;
 float edgeLight=exp(-abs(q.x-towerHalf*.78)*100.)*tower;wall+=vec3(.22,.17,.10)*edgeLight;
 c=mix(c,wall,tower);
 // Stone footing and narrow dark windows.
 float footing=edge(rectD(q-vec2(0,.028),vec2(.108,.025))-.0);c=mix(c,vec3(.22,.22,.20),footing);
 for(int i=0;i<3;i++){float wy=.18+float(i)*.17;float win=edge(rectD(q-vec2(-.012,wy),vec2(.012,.025)));c=mix(c,vec3(.055,.075,.09),win);c+=vec3(.85,.48,.20)*win*.12;}
 // Lantern gallery, glass panes, brass mullions and a compact roof.
 float deck=edge(abs(q.y-.672)-.012)*edge(abs(q.x)-.125);c=mix(c,vec3(.20,.17,.15),deck);
 float railTop=band(q.y,.655,.661)*edge(abs(q.x)-.122);c=mix(c,vec3(.52,.39,.25),railTop);
 for(int j=0;j<7;j++){float rx=-.105+float(j)*.035;float post=edge(rectD(q-vec2(rx,.637),vec2(.0028,.019)));c=mix(c,vec3(.42,.32,.23),post);}
 float lowerRail=band(q.y,.622,.627)*edge(abs(q.x)-.112);c=mix(c,vec3(.40,.30,.22),lowerRail);
 float lantern=edge(max(abs(q.x)-.091,max(.685-q.y,q.y-.795)));vec3 glass=mix(vec3(.15,.20,.22),vec3(1.,.72,.34),.72);float paneGlow=exp(-abs(q.x)*20.)*.42;glass+=vec3(1.,.56,.20)*paneGlow;c=mix(c,glass,lantern);
 float mullion=band(q.x,-.073,-.067)+band(q.x,-.025,-.019)+band(q.x,.023,.029)+band(q.x,.071,.077);c=mix(c,vec3(.17,.13,.10),mullion*lantern);
 float lanternBase=edge(rectD(q-vec2(0,.688),vec2(.105,.014)));c=mix(c,vec3(.26,.18,.12),lanternBase);
 float roofD=max(abs(q.x)-(.13-(q.y-.795)*1.12),max(.795-q.y,q.y-.89));float roof=edge(roofD);c=mix(c,vec3(.055,.075,.09),roof);
 float roofRim=band(q.y,.795,.803)*edge(abs(q.x)-.132);c=mix(c,vec3(.40,.28,.19),roofRim);
 float finial=edge(length(q-vec2(0,.91))-.012);c=mix(c,vec3(.12,.14,.15),finial);
 float lensR=length(q-vec2(0,.744));float lensA=atan(q.y-.744,q.x);float fresnelRings=exp(-abs(fract(lensR*62.)-.5)*26.)*lantern;float opticFlare=pow(max(0.,cos(lensA*10.-t*.4)),12.)*exp(-lensR*8.)*lantern;c+=vec3(.95,.66,.34)*fresnelRings*.09+vec3(1.,.72,.39)*opticFlare*.12;
 float lens=exp(-length(p-lamp)*52.);c+=vec3(1.,.68,.30)*lens*.9;
 // Small gulls provide a quiet scale cue in the open sunset sky.
 for(int b=0;b<2;b++){vec2 bp=vec2(-.12-float(b)*.16,.12+float(b)*.045);float bd=min(seg(p,bp+vec2(-.022,.007),bp),seg(p,bp,bp+vec2(.022,.007)));float gull=1.-smoothstep(.0015,.0045,bd);c=mix(c,vec3(.18,.14,.16),gull*.78);}
 float vignette=1.-.12*smoothstep(.62,1.5,length(p*vec2(.48,.78)));
 float paperGrain=nfast(p*vec2(300.,300.)+vec2(t*.035,11.))-0.5;c=c*vignette+vec3(.012,.009,.006)*paperGrain*detail;
 color=vec4(clamp(c,0.,1.),1.);
}
