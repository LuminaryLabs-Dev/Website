// Winter Glass — a refractive alpine snow globe with animated snowfall and localized ice crystals.
// Single-pass GLSL ES 3.00; procedural, deterministic, and texture-free.
float sdRoundBox2(vec2 p,vec2 b,float r){vec2 q=abs(p)-b+r;return length(max(q,0.))+min(max(q.x,q.y),0.)-r;}
float pineShape(vec2 p,float h){float x=abs(p.x),d=10.;for(int j=0;j<3;j++){float k=float(j),top=h-k*h*.23,bot=top-h*.43,w=.092+k*.034;float side=w*sat((top-p.y)/(top-bot));d=min(d,max(max(bot-p.y,p.y-top),x-side));}float trunk=max(abs(p.x)-.014,max(-p.y,p.y-h*.24));return min(d,trunk);}
float pineSnow(vec2 p,float h){float cap=0.;for(int j=0;j<3;j++){float k=float(j),top=h-k*h*.23,bot=top-h*.43,w=.092+k*.034;float ridge=top-abs(p.x)/max(w,.001)*(top-bot);float line=1.-smoothstep(.003,.011,abs(p.y-ridge));float segment=floor((p.x/max(w,.001)+1.)*5.);float broken=step(.36,h2(vec2(segment,k+h*9.)));cap=max(cap,line*broken*step(bot,p.y)*step(p.y,top)*step(abs(p.x),w));}return cap;}
float snowParticle(vec2 p,float scale,float speed,float seed,float density){vec2 q=p*scale,id=floor(q),f=fract(q);float h=h2(id+seed);float phase=fract(uTime*speed+h);float x=.18+.64*h2(id+seed+1.7);float sway=.055*sin(uTime*.48+h*9.+id.x*.71);vec2 center=vec2(x+sway,.94-phase*.88);vec2 delta=f-center;float radius=mix(.025,.125,h2(id+seed+8.3));float d=length(vec2(delta.x,delta.y*1.12));float core=1.-smoothstep(radius*.35,radius,d);float alive=smoothstep(.025,.10,phase)*(1.-smoothstep(.90,.98,phase));float selected=step(1.-density,h);float tail=exp(-dot(delta+vec2(0.,.075),delta+vec2(0.,.075))*900.)*.14;return (core+tail*.35)*alive*selected;}
float frostCrystals(vec2 c,float r,float R,float angle){float inward=R-r;float edge=(1.-smoothstep(.004,.115,inward))*smoothstep(.58,.67,r);float patchNoise=noise2(vec2(angle*4.6,inward*25.)+vec2(1.7,uTime*.001));float patchMask=smoothstep(.38,.72,patchNoise);float a=angle*7.;float spine=1.-smoothstep(.045,.15,abs(sin(a+.30*sin(a*2.)+inward*11.)));float twigA=1.-smoothstep(.035,.115,abs(sin(a*2.1+inward*37.+.42*sin(a))));float twigB=1.-smoothstep(.03,.10,abs(sin(a*3.1-inward*53.+.28*sin(a*2.))));float veins=max(spine,max(twigA*.62,twigB*.34));float facets=smoothstep(.48,.78,noise2(c*23.+vec2(0.,uTime*.002)));return edge*patchMask*(.20+.80*veins)*(.72+.28*facets);}
float iceCrystal(vec2 p,vec2 center,float size){vec2 q=(p-center)/size;float r=length(q);if(r>1.)return 0.;float a=atan(q.y,q.x);float arms=1.-smoothstep(.050,.17,abs(sin(a*3.)));float body=arms*(1.-smoothstep(.62,1.,r));float forkA=1.-smoothstep(.050,.16,abs(sin(a*3.+.88)));float forkB=1.-smoothstep(.050,.16,abs(sin(a*3.-.88)));float branches=max(forkA,forkB)*smoothstep(.25,.42,r)*(1.-smoothstep(.58,.80,r));float hub=1.-smoothstep(.06,.19,r);return max(body,branches*.52)+hub*.45;}
vec3 winterInterior(vec2 p){
 float skyFade=sat(p.y*.72+.48);vec3 col=mix(vec3(.018,.052,.105),vec3(.20,.42,.57),skyFade);
 float curtainA=.5+.5*sin(p.x*8.2+1.25*sin(p.x*2.1+uTime*.065));float auroraA=exp(-pow((p.y-.44-.040*sin(p.x*3.7+uTime*.075))/.105,2.));float curtainB=.5+.5*sin(p.x*5.1+1.7*sin(p.x*1.6-uTime*.05));float auroraB=exp(-pow((p.y-.30-.055*sin(p.x*2.4-uTime*.055))/.17,2.));col+=vec3(.055,.245,.245)*auroraA*(.22+.78*curtainA)+vec3(.035,.135,.22)*auroraB*(.18+.62*curtainB);
 col+=vec3(.10,.24,.34)*star(p*vec2(20.,15.))*.52;
 vec2 moonP=p-vec2(-.34,.36);float moon=1.-smoothstep(.037,.043,length(moonP));col=mix(col,vec3(.76,.87,.90),moon*.68);col+=vec3(.18,.35,.46)*exp(-dot(moonP,moonP)*34.)*.24;
 float farR=.052+.050*sin(p.x*4.2+.7)+.024*sin(p.x*9.6+1.4);float farMask=1.-smoothstep(farR-.010,farR+.010,p.y);col=mix(col,vec3(.14,.29,.41),farMask);float farCap=1.-smoothstep(.002,.013,abs(p.y-(farR-.009)));col=mix(col,vec3(.60,.76,.82),farCap*.30);
 float midR=-.105+.050*sin(p.x*5.0+1.8)+.024*sin(p.x*11.6);float midMask=1.-smoothstep(midR-.012,midR+.012,p.y);col=mix(col,vec3(.065,.18,.27),midMask);float midCap=1.-smoothstep(.002,.014,abs(p.y-(midR-.008)));col=mix(col,vec3(.65,.79,.84),midCap*.22);
 float haze=exp(-pow((p.y-(farR-.012))/.075,2.));col=mix(col,vec3(.30,.50,.60),haze*.16);
 float ground=-.315+.020*sin(p.x*5.0+uTime*.022)+.010*sin(p.x*11.);float snowMask=1.-smoothstep(ground-.012,ground+.012,p.y);vec3 snow=mix(vec3(.48,.69,.76),vec3(.87,.95,.96),sat(p.y+.52));float drift=noise2(p*vec2(10.,22.)+vec2(0.,uTime*.012));float ridge=exp(-pow((p.y-(ground+.018+.006*sin(p.x*8.+uTime*.035)))/.012,2.));snow+=vec3(.018,.045,.065)*(drift-.45)+vec3(.045,.09,.12)*ridge;col=mix(col,snow,snowMask);
 for(int i=0;i<6;i++){float k=float(i),x=(k-2.5)*.185+(h2(vec2(k,8.))-.5)*.025;float h=.21+.16*h2(vec2(k,3.));float depth=h2(vec2(k,7.));vec2 q=p-vec2(x,ground+.004);float d=pineShape(q,h);float mask=1.-smoothstep(-.002,.006,d);vec3 pine=mix(vec3(.014,.050,.068),vec3(.030,.125,.15),depth);col=mix(col,pine,mask);float edge=exp(-abs(d-.004)*95.)*smoothstep(.02,.18,q.y);float cap=pineSnow(q,h);col+=vec3(.16,.32,.39)*edge*.09+vec3(.62,.78,.83)*cap*.22;}
 float flakes=snowParticle(p,12.,.11,1.4,.12)*.88+snowParticle(p,19.,.18,4.7,.15)*.58+snowParticle(p,29.,.29,8.2,.10)*.40;if(uQuality>.75)flakes+=snowParticle(p,39.,.37,11.3,.07)*.24;col+=vec3(.82,.94,1.)*flakes;
 col+=vec3(.025,.060,.085)*noise2(p*24.)*.045;
 return col;
}
void mainImage(out vec4 color,in vec2 pixel){
 float aspect=uResolution.x/max(1.,uResolution.y);float zoom=mix(.86,1.02,smoothstep(.58,1.20,aspect));vec2 p=uvp(pixel)*zoom;
 float R=.74;vec2 c=p-vec2(0.,.11);float r=length(c);float inside=1.-smoothstep(R-.004,R+.004,r);
 vec3 bg=vec3(.008,.015,.027);float halo=exp(-r*r*2.6);bg+=vec3(.018,.048,.070)*halo;float vignette=1.-.32*smoothstep(.32,1.85,length(p));bg*=vignette;
 float shadow=exp(-pow((p.y+.935)/.075,2.)-pow(p.x/.62,2.)*1.5);bg+=vec3(.030,.040,.050)*shadow;
 vec3 glass=bg;
 if(r<R+.055){
  vec2 normalXY=c/max(R,.001);float nz=sqrt(max(0.,1.-dot(normalXY,normalXY)));float angle=atan(c.y,c.x);vec2 tangent=vec2(-c.y,c.x)/max(r,.001);vec2 lensWarp=normalXY*(.010+.045*(1.-nz))+tangent*(.003*sin(angle*4.+uTime*.025))*(1.-nz);vec3 scene=inside>0.?winterInterior(c+lensWarp):vec3(0.);
  float edgeF=pow(1.-nz,5.);vec3 glassTint=vec3(.14,.37,.50);scene=mix(scene,scene*vec3(.94,1.015,1.045)+glassTint*.080,edgeF*.62);
  float innerRim=exp(-pow((r-(R-.020))/.016,2.));scene+=vec3(.14,.36,.47)*innerRim*.11;
  float caustic=exp(-pow((r-(R-.052))/.024,2.))*(.55+.45*sin(angle*13.+uTime*.11));scene+=vec3(.045,.12,.17)*caustic*.20;
  float frost=0.;if(r>R-.20)frost=frostCrystals(c,r,R,angle);scene=mix(scene,vec3(.79,.91,.96),frost*(.32+.12*uQuality));scene+=vec3(.16,.30,.38)*frost*.10;float crystals=iceCrystal(c,vec2(-.54,.40),.064)+iceCrystal(c,vec2(.54,.32),.060)+iceCrystal(c,vec2(-.62,-.17),.057)+iceCrystal(c,vec2(.57,-.27),.062)+iceCrystal(c,vec2(.10,.66),.046);scene+=vec3(.52,.73,.84)*crystals*.24;
  float softbox=exp(-pow((c.x+.34+.17*c.y)/.055,2.)-pow((c.y-.25)/.23,2.));float softboxWide=exp(-pow((c.x+.43+.10*c.y)/.14,2.)-pow((c.y-.34)/.29,2.));scene+=vec3(.60,.79,.88)*softbox*.18+vec3(.18,.39,.49)*softboxWide*.08;float rimArc=exp(-pow((r-.625)/.014,2.))*smoothstep(-.12,.26,c.y)*smoothstep(.0,.22,-c.x);scene+=vec3(.27,.51,.62)*rimArc*.10;float rightReflection=exp(-pow((c.x-.43-.10*c.y)/.028,2.)-pow((c.y-.10)/.30,2.))*smoothstep(.0,.35,c.x);scene+=vec3(.30,.52,.62)*rightReflection*.10;
  float droplet=0.;if(c.y>.28&&r<R-.05){for(int i=0;i<4;i++){float k=float(i);vec2 dp=vec2(-.36+k*.205,.43+.045*sin(k*4.1));vec2 dd=c-dp;float d=length(dd);float bead=1.-smoothstep(.006,.014,d);float shine=exp(-dot(dd-vec2(-.004,.005),dd-vec2(-.004,.005))*2600.);droplet=max(droplet,bead*.20+shine*.10);}}scene+=vec3(.52,.72,.80)*droplet;
  glass=mix(glass,scene,inside);
  float rim=exp(-pow((r-R)/.010,2.));float innerEdge=exp(-pow((r-(R-.012))/.006,2.));float outerGlow=exp(-abs(r-(R+.008))*80.);glass+=vec3(.36,.63,.75)*rim*.55+vec3(.10,.27,.38)*innerEdge*.26+vec3(.14,.34,.45)*outerGlow*.32;
  vec3 chroma=vec3(exp(-abs(r-(R-.003))*110.),exp(-abs(r-R)*110.),exp(-abs(r-(R+.003))*110.));glass+=chroma*vec3(.035,.075,.105)*.34;
  float topGlint=exp(-pow((r-R)/.018,2.))*exp(-pow((c.x+.02)/.09,2.))*exp(-pow((c.y-.72)/.06,2.));glass+=vec3(.84,.96,1.)*topGlint*.55;float lowerCaustic=exp(-pow((r-(R-.022))/.010,2.))*smoothstep(.10,.64,-c.y/R);glass+=vec3(.25,.54,.65)*lowerCaustic*.14;
 }
 if(abs(p.x)<.54&&p.y>-.94&&p.y<-.61){
  float baseTop=sdRoundBox2(p-vec2(0.,-.665),vec2(.39,.043),.025);float baseBody=sdRoundBox2(p-vec2(0.,-.778),vec2(.455,.086),.035);float baseFoot=sdRoundBox2(p-vec2(0.,-.881),vec2(.48,.028),.018);float baseD=min(baseTop,min(baseBody,baseFoot));float baseMask=1.-smoothstep(-.002,.007,baseD);
  vec2 woodP=p-vec2(0.,-.778);float grain=0.;if(baseD<.10){grain=noise2(vec2(woodP.x*11.,woodP.y*46.));}float grainLine=sin(woodP.y*154.+grain*3.2+sin(woodP.x*8.)*1.5);vec3 wood=mix(vec3(.052,.022,.014),vec3(.23,.092,.043),.42+.23*grain+.08*grainLine);wood*=.80+.20*sqrt(max(0.,1.-pow(p.x/.55,2.)));wood+=vec3(.075,.036,.018)*exp(-abs(woodP.y)*19.);
  float topBand=exp(-abs(p.y+.704)*180.),footBand=exp(-abs(p.y+.852)*155.);wood+=vec3(.30,.21,.11)*(topBand*.38+footBand*.23);float bevel=exp(-abs(baseD-.006)*90.);wood+=vec3(.34,.20,.10)*bevel*.22;
  glass=mix(glass,wood,baseMask);float baseOutline=exp(-abs(baseD-.006)*120.);glass+=vec3(.045,.026,.016)*baseOutline*.30;
  float trim=exp(-abs(p.y+.708)*260.)*step(abs(p.x),.37);glass+=vec3(.48,.35,.18)*trim*.38;float sideGroove=exp(-abs(abs(p.x)-.432)*130.)*step(-.85,p.y)*step(p.y,-.70);glass-=vec3(.025,.014,.008)*sideGroove;
 }
 color=vec4(clamp(glass,0.,1.),1.);
}