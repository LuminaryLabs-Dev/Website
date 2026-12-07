// Tectonic Cutaway: illustrative geology, not a physical simulation.
float tcBand(float d,float w,float aa){return 1.-smoothstep(w-aa,w+aa,abs(d));}
float tcSurface(float x){
 float land=smoothstep(-.62,-.18,x);
 float cone=.40*exp(-pow(abs(x-.50)/.32,1.35));
 return mix(.02,.31,land)+cone+.023*sin(x*13.)+.012*sin(x*29.+1.);
}
float tcPlate(float x){float a=x+.53;return .015-.92*(.5*(a+sqrt(a*a+.035))-.09);}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float aspect=uResolution.x/uResolution.y;
 float framing=max(1.,1.45/max(aspect,1.));p*=framing; p.y-=.32*(framing-1.);float aa=2.2/min(uResolution.x,uResolution.y)*framing;
 float t=uTime,sea=.19,terrain=tcSurface(p.x),dep=terrain-p.y;
 float land=smoothstep(-.63,-.16,p.x),pl=tcPlate(p.x),d=p.y-pl;
 float n=fb(p*5.2),grain=noise2(p*88.);
 vec3 c=mix(vec3(.82,.81,.70),vec3(.20,.38,.49),smoothstep(.20,1.15,p.y));
 float clouds=fb(vec2(p.x*2.4-t*.012,p.y*8.));
 c=mix(c,vec3(.88,.86,.74),.32*smoothstep(.50,.77,clouds)*smoothstep(.52,.75,p.y));
 float ridge=.43+.12*sin(p.x*3.4)+.045*sin(p.x*11.);
 c=mix(c,vec3(.36,.46,.47),.32*(1.-smoothstep(ridge-aa,ridge+aa,p.y))*smoothstep(-.22,.65,p.y));
 // Stratigraphic coordinates: bend near the trench and thrust zone.
 float foldX=(p.x+.16)*1.5;
 float fold=exp(-foldX*foldX);
 
 float faultX=-.18+.30*(p.y+.20)+.065*sin(5.*p.y);
 float offset=.046*smoothstep(-aa,aa,p.x-faultX)*exp(-max(dep,0.)*1.25);
 float layer=p.y+.10*sin(p.x*2.4)+.16*fold*sin(5.*p.x+2.2*p.y)+.045*(n-.5)+offset;
 float bedding=sin(18.*layer+2.*sin(p.x*4.));
 float phase=layer*6.1+.17*sin(layer*9.);
 float band=fract(phase),silt=sin(layer*57.+1.4*sin(p.x*13.));
 float bedAA=clamp(fwidth(phase),.015,.15);
 float bedTone=smoothstep(.08,.78,band)*(1.-smoothstep(1.-bedAA,1.,band));
 vec3 rock=mix(vec3(.26,.20,.19),vec3(.73,.49,.30),bedTone);
 float lith=smoothstep(-.90,.30,layer+.06*n);
 rock=mix(rock,vec3(.44,.35,.30),.42*lith*(.5+.5*bedding));
 float mineral=noise2(vec2(p.x*43.+7.*layer,layer*135.));
 rock+=vec3(.09,.065,.04)*(mineral-.5);
 // Distinct shale, sandstone and metamorphic strata, with thin laminae.
 float unit=floor(phase);
 float facies=mix(fract(sin((unit-1.)*21.21)*814.53),fract(sin(unit*21.21)*814.53),smoothstep(0.,bedAA,band));
 vec3 shale=vec3(.23,.28,.29),sand=vec3(.71,.49,.32),gneiss=vec3(.49,.36,.31);
 vec3 sediment=mix(shale,sand,smoothstep(.15,.62,facies));
 sediment=mix(sediment,gneiss,smoothstep(.78,.98,facies));
 rock=mix(rock,sediment*(.67+.35*bedTone),.52);
 float lamina=tcBand(sin(layer*95.+1.8*sin(p.x*8.)),.09,max(.025,aa*60.));
 rock=mix(rock,rock*.63,.20*lamina*smoothstep(.4,.85,facies));
 rock=mix(rock,vec3(.41,.32,.23),.38*smoothstep(.4,.8,noise2(p*vec2(12.,3.))));
 rock*=.86+.17*grain+.045*silt;
 rock=mix(rock,vec3(.20,.15,.13),.50*tcBand(band-.04,.022,aa*7.1));
 float fissure=tcBand(p.x-faultX,.006,aa)*smoothstep(.04,.13,dep)*exp(-max(dep,0.)*1.1);
 rock=mix(rock,vec3(.17,.13,.12),.60*fissure);
 float top=1.-smoothstep(.045,.10,dep);
 vec3 soil=mix(vec3(.26,.33,.30),vec3(.40,.48,.26),land)*(.75+.35*noise2(p*43.)+.12*n);
 rock=mix(rock,soil,top);
 rock=mix(rock,vec3(.13,.17,.13),.65*tcBand(dep-.012,.006,aa));
 // Oceanic lithosphere, sediment veneer, mantle-facing rim.
 float slab=tcBand(d,.082,aa);vec3 plate=mix(vec3(.09,.18,.23),vec3(.31,.46,.48),smoothstep(-.075,.07,d));
 plate*=.90+.20*noise2(vec2(p.x*19.,d*76.));
 rock=mix(rock,vec3(.34,.38,.32),.50*tcBand(d-.10,.028,aa));
 rock=mix(rock,plate,slab);rock=mix(rock,vec3(.65,.69,.55),tcBand(d-.066,.012,aa));
 // Chamber sits above the descending plate; continuous feeder reaches the crater.
 vec2 q=p-vec2(.49,-.27);float chamber=length(q*vec2(3.5,6.8))+.27*(noise2(p*vec2(9.,15.))-.5)+.12*sin(q.x*19.+q.y*14.);
 float s3=q.y/max(length(q),.001);
 chamber+=.16*(3.*s3-4.*s3*s3*s3);
 float conduitX=.50+.028*sin((p.y+.27)*12.)+.018*sin((p.y+.27)*23.);
 float pipeD=abs(p.x-conduitX);float pipe=(1.-smoothstep(.027-aa,.042+aa,pipeD))*smoothstep(-.34,-.20,p.y)*(1.-smoothstep(terrain-aa,terrain+aa,p.y));
 float mag=max(1.-smoothstep(.82,1.02,chamber),pipe);
 float margin=max(tcBand(chamber-1.05,.065,aa*5.),tcBand(pipeD-.044,.013,aa)*smoothstep(-.34,-.20,p.y)*(1.-smoothstep(terrain-aa,terrain+aa,p.y)));
 // Upward transport is continuous; spatially coherent pockets pulse within the feeder.
 float travel=p.y*20.-t*2.25;
 float heat=.5+.5*sin(travel+3.5*n+1.5*sin(p.x*15.));
 float core=1.-smoothstep(.003,.024,pipeD);
 heat=sat(heat*.72+.25*core+.12*sin(p.x*29.-t*.64));
 float vesicle=noise2(vec2((p.x-conduitX)*48.,p.y*31.-t*.9));
 float hotSpeck=smoothstep(.67,.87,vesicle)*mag;
 rock=mix(rock,vec3(.41,.18,.11),.38*exp(-max(chamber-1.,0.)*5.));
 rock=mix(rock,vec3(.20,.10,.09),.70*margin);
 vec3 molten=mix(vec3(.65,.085,.022),vec3(1.,.77,.23),smoothstep(.05,.96,heat));
 molten=mix(molten,vec3(1.,.93,.56),hotSpeck*.45);
 rock=mix(rock,molten,mag);
 // A small branching dike ties the intrusion to surrounding fractures.
 float dy=p.y+.18, branchX=.47-.39*max(dy,0.)+.015*sin(dy*29.);
 float branch=tcBand(p.x-branchX,.006,aa)*smoothstep(0.,.06,dy)*(1.-smoothstep(.23,.32,dy));
 rock=mix(rock,vec3(.66,.23,.08)*(.8+.2*sin(travel)),branch*.65);
 c=mix(c,rock,1.-smoothstep(-aa,aa,-dep));
 float water=(1.-smoothstep(sea-aa,sea+aa,p.y))*smoothstep(-aa,aa,-dep);
 vec3 ocean=mix(vec3(.035,.13,.20),vec3(.19,.48,.52),exp(-max(sea-p.y,0.)*6.));
 float rays=.5+.5*sin(18.*p.x+5.*sin(p.y*5.)+.7*sin(t*.4));
 ocean+=vec3(.08,.13,.10)*pow(rays,6.)*exp(-max(sea-p.y,0.)*12.);
 ocean+=.016*sin(p.y*100.+sin(p.x*9.)-t*1.8);
 c=mix(c,ocean,water);c=mix(c,vec3(.82,.89,.78),.45*tcBand(p.y-sea,.003,aa)*water);
 float h=p.y-tcSurface(.5),x=p.x-.5-.48*max(h,0.);
 float rise=max(h,0.);
 x-=.05*sin(rise*9.-t*.42)*smoothstep(0.,.15,rise);
 float plume=exp(-pow(abs(x)/(.024+.36*rise),2.))*smoothstep(0.,.035,h)*(1.-smoothstep(.29,.60,h));
 float ash=fb(vec2(p.x*14.-t*.19,p.y*15.-t*.64));
 float puff=.70+.30*sin(rise*22.-t*1.7);
 c=mix(c,mix(vec3(.35,.32,.30),vec3(.62,.60,.55),ash),plume*puff*(.25+.70*ash));
 // Subtle rim light and depth shading preserve the illustrated cutaway.
 float edge=tcBand(dep,.006,aa)*(1.-water);
 c=mix(c,vec3(.76,.72,.50),edge*.35);
 c*=1.-.12*smoothstep(.8,1.8,length(p*vec2(.54,.82)));
 color=vec4(clamp(c,0.,1.),1.);
}
