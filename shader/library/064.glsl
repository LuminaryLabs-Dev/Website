// Orbital Almanac — a museum-grade brass ephemeris with eccentric Keplerian orbits.
float oaLine(float d,float w){return 1.-smoothstep(w,w+fwidth(d),abs(d));}
float oaA(int i){if(i==0)return .232;if(i==1)return .348;if(i==2)return .468;if(i==3)return .584;return .704;}
float oaE(int i){if(i==0)return .055;if(i==1)return .115;if(i==2)return .075;if(i==3)return .145;return .09;}
float oaF(int i){if(i==0)return .91;if(i==1)return .78;if(i==2)return .88;if(i==3)return .72;return .84;}
float oaRate(int i){if(i==0)return .34;if(i==1)return .22;if(i==2)return .155;if(i==3)return .112;return .082;}
vec2 oaAxis(int i){if(i==0)return vec2(.7248360107,.6889214451);if(i==1)return vec2(.3809248244,.9246060124);if(i==2)return vec2(-.6203616120,.7843159251);if(i==3)return vec2(.9286646356,.3709204694);return vec2(-.2076810016,.9781966068);}
float oaSize(int i){if(i==0)return .026;if(i==1)return .032;if(i==2)return .040;if(i==3)return .035;return .050;}
vec3 oaBase(int i){if(i==0)return vec3(.63,.245,.082);if(i==1)return vec3(.94,.66,.32);if(i==2)return vec3(.10,.43,.64);if(i==3)return vec3(.78,.19,.095);return vec3(.76,.53,.25);}
vec3 oaTint(int i){if(i==0)return vec3(.94,.53,.24);if(i==1)return vec3(1.05,.77,.43);if(i==2)return vec3(.32,.77,.91);if(i==3)return vec3(.95,.36,.20);return vec3(1.02,.73,.40);}
vec2 oaPosition(int i,float t,vec2 axis){
 float a=oaA(i),e=oaE(i),m=mod(t*oaRate(i)+float(i)*1.31,2.*PI),E=m;
 // Newton iteration solves E - e sin(E) = M for each body's eccentric anomaly.
 for(int j=0;j<3;j++)E-=(E-e*sin(E)-m)/max(.08,1.-e*cos(E));
 vec2 p=vec2(a*(cos(E)-e),a*sqrt(1.-e*e)*sin(E));p=vec2(axis.x*p.x-axis.y*p.y,axis.y*p.x+axis.x*p.y);p.y*=oaF(i);return p;
}
float oaOrbitDistance(vec2 p,int i,vec2 axis){
 float a=oaA(i),e=oaE(i),b=a*sqrt(1.-e*e),squash=oaF(i);
 vec2 q=vec2(axis.x*p.x+axis.y*p.y,-axis.y*p.x+axis.x*p.y);q.y/=squash;
 vec2 n=vec2(q.x/a+e,q.y/b);float radius=max(length(n),.0001),field=radius-1.;
 float gx=n.x/(radius*a),gy=n.y/(radius*b*squash);
 return abs(field)*inversesqrt(max(gx*gx+gy*gy,1e-8));
}
vec4 oaPlanet(vec2 p,vec2 center,float radius,vec3 base,float seed,float t){
 vec2 d=(p-center)/radius;float rr=dot(d,d);float mask=1.-smoothstep(.955,1.,rr);if(mask<=.001)return vec4(0.);
 vec2 surface=rot(t*(.075+seed*.021))*d;
 vec3 n=vec3(d,sqrt(max(0.,1.-rr)));vec3 l=normalize(vec3(-.52,.60,.76));vec3 v=vec3(0.,0.,1.);
 float nl=dot(n,l),diffuse=max(0.,nl);
 float warp=uQuality>.5?fb(surface*3.8+vec2(seed*5.,seed*2.)):noise2(surface*4.2+vec2(seed*5.,seed*2.));
 float grain=uQuality>.5?fb(surface*8.5+vec2(seed*13.,seed*7.)):noise2(surface*9.+vec2(seed*13.,seed*7.));
 float micro=uQuality>.5?noise2(surface*31.+vec2(seed*19.,seed*11.)):noise2(surface*17.+vec2(seed*19.,seed*11.));
 float bands=.5+.5*sin(surface.y*(25.+seed*4.)+sin(surface.x*8.+warp*4.+seed)*1.8+t*(.12+seed*.009));
 float filaments=.5+.5*sin(surface.x*37.+sin(surface.y*19.+seed+warp*3.)*1.6+grain*3.5);
 float storm=smoothstep(.68,.88,noise2(surface*12.+vec2(seed*4.,-t*.018)))*smoothstep(.25,.72,abs(sin(surface.x*8.+surface.y*5.+seed)));
 float gas=smoothstep(2.6,3.8,seed);
 float rockyPattern=mix(grain,filaments,.22)*.76+micro*.24;
 float gasPattern=mix(bands,storm,.24+.18*warp);
 float pattern=mix(rockyPattern,gasPattern,gas);
 float polar=smoothstep(.70,.98,abs(surface.y));
 vec3 albedo=base*mix(.58,1.34,pattern);
 albedo=mix(albedo,base*vec3(1.12,1.04,.88),polar*(.12+.12*gas));
 float craterField=smoothstep(.74,.91,micro)*smoothstep(.12,.78,length(d));
 albedo*=1.-craterField*(.10+.08*(1.-gas));
 float spec=pow(max(0.,dot(reflect(-l,n),v)),52.);
 float fres=pow(1.-max(0.,n.z),2.35);
 float day=smoothstep(-.22,.20,nl);
 float twilight=exp(-pow((nl+.055)*3.8,2.));
 vec3 lit=albedo*(.085+.98*diffuse)+vec3(1.0,.86,.66)*spec*.78+base*fres*.48;
 lit=mix(lit,base*.085,1.-day*.72);
 lit+=mix(base*vec3(.42,.58,.72),vec3(.18,.48,.66),gas)*twilight*.20;
 float atmosphere=pow(1.-max(0.,n.z),2.75);
 lit+=mix(base*.30,vec3(.20,.48,.66),gas)*atmosphere*.24;
 float ringShadow=step(3.5,seed)*exp(-abs(d.y-d.x*.15)*48.)*smoothstep(.12,.48,abs(d.x));
 lit*=1.-ringShadow*.22;
 lit+=vec3(.035,.075,.10)*pow(max(0.,1.-rr),3.);
 return vec4(lit,mask);
}
float oaDiamond(vec2 p,vec2 at,float size,float angle){vec2 q=rot(-angle)*(p-at);return 1.-smoothstep(size,size+fwidth(q.x+q.y),abs(q.x)+abs(q.y));}
float oaPanelBar(vec2 p,vec2 center,float lengthValue){vec2 d=p-center;float line=oaLine(d.y,.0015)*(1.-smoothstep(lengthValue,lengthValue+.003,abs(d.x)));float tip=oaLine(length(d-vec2(lengthValue*.5,0.))-.003,.001);return max(line*.7,tip*.65);}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float r=length(p),a=atan(p.y,p.x+.000001);float aspect=uResolution.x/uResolution.y;
 // Deep observatory field with a restrained, sparse star plate.
 vec3 bg=vec3(.0018,.0055,.011)+vec3(.006,.019,.027)*exp(-r*r*1.8);
 bg+=vec3(.08,.14,.18)*star(p*29.)*.30;if(uQuality>.5)bg+=vec3(.04,.09,.13)*star(p*63.)*.14;
 float vignette=1.-smoothstep(.90,1.52,r);bg*=.72+.28*vignette;
 vec3 brass=vec3(.67,.43,.18),gold=vec3(1.18,.79,.36),edge=vec3(.22,.135,.052),silver=vec3(.24,.49,.57);
 float plate=1.-smoothstep(.944,.956,r);bg+=plate*vec3(.0045,.013,.019);
 // Layered bezel and polished concentric channels.
 bg+=edge*oaLine(r-.972,.0021)*.95+gold*oaLine(r-.954,.0022)*.9;
 bg+=brass*oaLine(r-.936,.0011)*.55+gold*oaLine(r-.918,.0017)*.72;
 bg+=edge*oaLine(r-.900,.0016)*.60+brass*oaLine(r-.812,.0014)*.48;
 bg+=vec3(.16,.10,.045)*oaLine(r-.887,.00065)*.72;
 // Guilloche engraving is intentionally low contrast so it reads as machined detail.
 if(uQuality>.5){float rose=pow(.5+.5*cos(a*24.+r*31.),15.)*smoothstep(.27,.34,r)*(1.-smoothstep(.77,.82,r));bg+=vec3(.10,.14,.12)*rose*.065;}
 // Five eccentric projected orbits, their perihelia, and moving ephemeris sweeps.
 vec2 earthPosition=vec2(0.);vec2 orbitalAxes[5];vec2 orbitalPositions[5];mat2 precession=rot(uTime*.00085);
 for(int i=0;i<5;i++){
   vec2 axis=precession*oaAxis(i),position=oaPosition(i,uTime,axis);orbitalAxes[i]=axis;orbitalPositions[i]=position;
   float d=oaOrbitDistance(p,i,axis),line=oaLine(d,.00135),halo=exp(-d*68.);
   float m=mod(oaRate(i)*uTime+float(i)*1.31,2.*PI);
   vec2 local=vec2(axis.x*p.x+axis.y*p.y,-axis.y*p.x+axis.x*p.y);local.y/=oaF(i);
   float e=oaE(i),E=atan(local.y/(oaA(i)*sqrt(1.-e*e)),local.x/oaA(i)+e);
   float meanAtPoint=E-e*sin(E),behind=mod(m-meanAtPoint+2.*PI,2.*PI);
   float sweep=pow(.5+.5*cos(E-m),22.);
   float orbitalSpeed=1./max(.72,1.-e*cos(E));
   float wake=exp(-behind*1.45)*smoothstep(.012,.075,behind)*(1.-smoothstep(1.85,2.25,behind));
   vec3 tint=i==2?silver:brass;
   bg+=tint*(line*.26+halo*.014+sweep*line*1.02+line*wake*(.92+.28*orbitalSpeed));
   float peri=pow(.5+.5*cos(E),36.)*line;bg+=gold*peri*(.30+.08*orbitalSpeed);
   float wakeHead=pow(1.-smoothstep(.0,.12,behind),2.)*line;bg+=gold*wakeHead*.32;
   vec2 periLocal=vec2(oaA(i)*(1.-oaE(i)),0.);vec2 periAt=vec2(axis.x*periLocal.x-axis.y*periLocal.y,axis.y*periLocal.x+axis.x*periLocal.y);periAt.y*=oaF(i);
   float mark=length(p-periAt);bg+=gold*oaLine(mark-.004,.0012)*.24;
 }
 // Precision outer scale: 120 divisions, twelve long indices, and an inner vernier.
 float phase=a/6.28318530718*120.;
 float minor=1.-smoothstep(.038,.038+fwidth(phase),abs(fract(phase+.5)-.5));
 float major=1.-smoothstep(.030,.030+fwidth(phase/10.),abs(fract(phase/10.+.5)-.5));
 float band=smoothstep(.842,.846,r)*(1.-smoothstep(.905,.909,r));
 bg+=brass*minor*band*.43+gold*major*band*.76;
 bg+=gold*oaLine(r-.925,.0013)*.76+edge*oaLine(r-.804,.0015)*.70;
 float vernier=1.-smoothstep(.022,.022+fwidth(phase/6.),abs(fract(phase/6.+.5)-.5));
 bg+=brass*vernier*smoothstep(.762,.767,r)*(1.-smoothstep(.789,.794,r))*.30;
 float innerPhase=a/6.28318530718*60.;
 float innerMinor=1.-smoothstep(.034,.034+fwidth(innerPhase),abs(fract(innerPhase+.5)-.5));
 float innerMajor=1.-smoothstep(.027,.027+fwidth(innerPhase/5.),abs(fract(innerPhase/5.+.5)-.5));
 float innerBand=smoothstep(.722,.725,r)*(1.-smoothstep(.750,.753,r));
 bg+=silver*innerMinor*innerBand*.18+gold*innerMajor*innerBand*.34;
 bg+=edge*oaLine(r-.720,.0009)*.34+gold*oaLine(r-.755,.0009)*.38;
 // Cardinal studs are inset into the bezel, not floating over the face.
 for(int k=0;k<8;k++){
   float ang=float(k)*.78539816339;vec2 at=.874*vec2(cos(ang),sin(ang));float d=length(p-at);
   float size=(k%2==0)?.009:.006;
   bg+=gold*oaLine(d-size,.0014)*.60+vec3(1.0,.70,.32)*exp(-d*145.)*.045;
 }
 // Original rotating index arm, now with a counterpoise, fine spine and jeweled pointer.
 float armAngle=uTime*.17+.18;vec2 armEnd=.822*vec2(cos(armAngle),sin(armAngle));
 float arm=seg(p,vec2(0.),armEnd);bg+=gold*oaLine(arm,.0024)*.82+vec3(1.35,.94,.54)*oaLine(arm,.00065)*.58;
 vec2 counterAt=-.108*vec2(cos(armAngle),sin(armAngle));float counter=length(p-counterAt);
 bg+=brass*oaLine(counter-.012,.0018)*.55+edge*oaLine(counter-.016,.001)*.48;
 bg+=gold*oaDiamond(p,armEnd,.012,armAngle)*.78;
 // Central solar jewel with corona, radial rays, and a retaining collar.
 float sun=length(p);bg+=vec3(1.55,.54,.12)*exp(-sun*48.)*.34;
 float rays=pow(.5+.5*cos(a*32.+uTime*.025),18.)*exp(-sun*7.5);bg+=vec3(.40,.19,.055)*rays*.15;
 bg+=vec3(1.25,.67,.23)*exp(-sun*22.)*.13;
 bg+=gold*oaLine(sun-.108,.0014)*.82+edge*oaLine(sun-.120,.0018)*.48;
 float core=1.-smoothstep(.014,.022,sun);bg=mix(bg,vec3(1.42,.91,.47),core);
 float hubRing=oaLine(sun-.074,.0011)+oaLine(sun-.082,.0007)*.55;
 float hubPhase=a/6.28318530718*24.;
 float hubTick=1.-smoothstep(.035,.035+fwidth(hubPhase),abs(fract(hubPhase+.5)-.5));
 bg+=brass*hubRing*.46+gold*hubTick*smoothstep(.084,.087,sun)*(1.-smoothstep(.095,.098,sun))*.28;
 // Planetary rings are layered behind the outer giant, then its opaque sphere, then the near ring.
 for(int i=0;i<5;i++){
   vec2 axis=orbitalAxes[i],pos=orbitalPositions[i];if(i==2)earthPosition=pos;float size=oaSize(i);vec3 base=oaBase(i);float d=length(p-pos);
   if(i==4){
     vec2 q=rot(-.42)*(p-pos);q.y*=3.5;float rd=length(q),radial=(rd-.071)/.045;
     float ring=oaLine(rd-.071,.0032)*(1.-smoothstep(.108,.116,rd));
     float grooves=.5+.5*cos(radial*58.+noise2(vec2(radial*7.,uTime*.015))*1.4);
     float gap=smoothstep(.48,.51,radial)*(1.-smoothstep(.57,.60,radial));
     bg+=vec3(.82,.61,.36)*ring*(.28+.48*grooves)*(1.-gap*.88);
   }
   vec4 body=oaPlanet(p,pos,size,base,float(i),uTime);bg=mix(bg,body.rgb,body.a);
   bg+=oaTint(i)*oaLine(d-size,.0012)*.58;
   if(i==4){
     vec2 q=rot(-.42)*(p-pos);q.y*=3.5;float rd=length(q),radial=(rd-.071)/.045;
     float front=step((p-pos).y,0.);float ring=oaLine(rd-.071,.0032)*(1.-smoothstep(.108,.116,rd));
     float grooves=.5+.5*cos(radial*58.+noise2(vec2(radial*7.,uTime*.015))*1.4);
     float gap=smoothstep(.48,.51,radial)*(1.-smoothstep(.57,.60,radial));
     bg+=vec3(1.02,.79,.49)*ring*(.30+.58*grooves)*(1.-gap*.88)*front;
   }
 }
 // A small lunar companion tracks the blue planet on an inclined secondary orbit.
 vec2 moon=earthPosition+.064*vec2(cos(-uTime*.31+1.2),.72*sin(-uTime*.31+1.2));
 float moonD=length(p-moon);bg+=vec3(.28,.46,.57)*oaLine(moonD-.010,.0012)*.42;
 vec4 lunar=oaPlanet(p,moon,.010,vec3(.53,.62,.66),7.,uTime*.28);bg=mix(bg,lunar.rgb,lunar.a);
 // Responsive ephemeris rails use the extra viewport width or height without distorting the dial.
 if(aspect>1.42){
   for(int i=0;i<5;i++){
     float y=(float(i)-2.)*.145;float len=.055+float(4-i)*.018;vec3 tint=i==2?silver:brass;
     float l=oaPanelBar(p,vec2(-1.27,y),len);float rr=oaPanelBar(p,vec2(1.27,y),len);
     bg+=tint*(l+rr)*.52;
     bg+=tint*oaLine(length(p-vec2(-1.27-len*.55,y))-.004,.001)*.22;
     bg+=tint*oaLine(length(p-vec2(1.27+len*.55,y))-.004,.001)*.22;
     float m=oaRate(i)*uTime+float(i)*1.31,slide=sin(m)*len*.52;
     vec2 lm=vec2(-1.27+slide,y),rm=vec2(1.27-slide,y);
     bg+=gold*oaLine(length(p-lm)-.0042,.0012)*.82+silver*oaLine(length(p-rm)-.0034,.001)*.42;
   }
   bg+=edge*oaLine(abs(p.x)-1.20,.001)*(1.-smoothstep(.38,.42,abs(p.y)))*.18;
 }else if(aspect<.72){
   for(int i=0;i<5;i++){
     float x=(float(i)-2.)*.145;float len=.055+float(4-i)*.018;vec3 tint=i==2?silver:brass;
     float top=oaPanelBar(p,vec2(x,1.27),len);float bottom=oaPanelBar(p,vec2(x,-1.27),len);
     bg+=tint*(top+bottom)*.52;
     bg+=tint*oaLine(length(p-vec2(x,1.27+len*.55))-.004,.001)*.22;
     bg+=tint*oaLine(length(p-vec2(x,-1.27-len*.55))-.004,.001)*.22;
     float m=oaRate(i)*uTime+float(i)*1.31,slide=sin(m)*len*.52;
     vec2 tm=vec2(x,1.27-slide),bm=vec2(x,-1.27+slide);
     bg+=gold*oaLine(length(p-tm)-.0042,.0012)*.82+silver*oaLine(length(p-bm)-.0034,.001)*.42;
   }
   bg+=edge*oaLine(abs(p.y)-1.20,.001)*(1.-smoothstep(.38,.42,abs(p.x)))*.18;
 }
 color=vec4(tone(bg),1.);
}
