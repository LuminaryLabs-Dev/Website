float ec3Ring(float r,float radius,float width,float aa){return 1.-smoothstep(width-aa,width+aa,abs(r-radius));}
float ec3Cross(vec2 p){vec2 q=p*32.;vec2 f=fract(q)-.5;float d=min(abs(f.x-f.y),abs(f.x+f.y))*.70710678;float clip=1.-smoothstep(.30,.35,max(abs(f.x),abs(f.y)));float aa=max(fwidth(d),.004);return (1.-smoothstep(.043,.043+aa,d))*clip;}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float r=length(p),a=atan(p.y,p.x+1e-7);float aa=max(fwidth(r),.001);
 float starR=.40+.10*cos(4.*a)+.09*cos(8.*a);float rose=smoothstep(.13,.165,r)*(1.-smoothstep(starR-.012,starR+.012,r));
 float coarse=noise2(p*8.),grain=h2(floor(p*96.));float freq=min(225.,min(uResolution.x,uResolution.y)*.31);float warp=.5+.5*cos(p.x*freq),weft=.5+.5*cos(p.y*freq);float folds=.5+.5*sin(5.8*p.y+1.6*sin(2.4*p.x)-uTime*.045);float clothShade=.84+.10*(warp+weft)+.065*(grain-.5)+.09*(folds-.5);
 vec3 cloth=mix(vec3(.025,.056,.084),vec3(.055,.126,.153),sat(.22+.42*coarse+.22*folds));cloth*=clothShade;cloth*=1.-.22*smoothstep(.52,1.50,r);
 float crossFill=rose*ec3Cross(p);float spokeLine=1.-smoothstep(.004,.012,r*abs(sin(4.*a)));float spokeRange=smoothstep(.16,.20,r)*(1.-smoothstep(starR-.018,starR+.012,r));float spokeDash=1.-smoothstep(.30,.46,abs(fract(r*46.+.5)-.5));float satin=spokeLine*spokeRange*spokeDash;
 float edge=ec3Ring(r,starR,.007,aa)*smoothstep(.12,.18,r);float innerEdge=ec3Ring(r,.155,.004,aa);float innerRing=ec3Ring(r,.195,.004,aa);float ringA=ec3Ring(r,.665,.004,aa),ringB=ec3Ring(r,.705,.003,aa),ringC=ec3Ring(r,.805,.005,aa),ringD=ec3Ring(r,.872,.004,aa);
 float ringPhase=fract((a+PI)*64./(2.*PI));float ringDash=1.-smoothstep(.22,.35,abs(ringPhase-.5));float ringStitch=ringDash*ec3Ring(r,.825,.009,aa);
 float idx=floor((a+PI)*64./(2.*PI));float local=fract((a+PI)*64./(2.*PI))-.5;float major=1.-step(.5,mod(idx,8.));float tickLen=mix(.012,.038,major);float ticks=(1.-smoothstep(.002,.005,abs(r-(.755+tickLen*.5))))*(1.-smoothstep(.17,.29,abs(local)));
 float markerD=abs(r-.79)+.026*abs(sin(4.*a));float markers=1.-smoothstep(.007,.019,markerD);
 float sweep=pow(max(0.,cos(a-uTime*.28)),26.);float sweepTrail=pow(max(0.,cos(a-uTime*.28-.19)),9.);float ringGlint=(1.-smoothstep(.009,.030,abs(r-.825)))*sweep;
 float bandRadius=.22+.24*(.5+.5*sin(uTime*.16));float movingBand=(1.-smoothstep(.012,.050,abs(r-bandRadius)))*rose;
 vec3 gold=vec3(.90,.51,.20),ivory=vec3(1.0,.83,.59),teal=vec3(.19,.56,.51),rust=vec3(.57,.19,.065);
 float cardinal=sat(.5+.5*cos(4.*a));vec3 dye=mix(teal,gold,smoothstep(.08,.86,cardinal));dye=mix(dye,ivory,.14+.10*cos(8.*a));
 float height=crossFill*.92+satin*.72+edge*.72+ringStitch*.85+ticks*.78+markers*.88;
 vec2 grad=vec2(dFdx(height),dFdy(height));vec3 n=normalize(vec3(-grad*34.,1.));vec3 lightDir=normalize(vec3(-.44,.64,1.));float diffuse=.66+.52*max(dot(n,lightDir),0.);float spec=pow(max(dot(n,normalize(lightDir+vec3(0.,0.,1.))),0.),22.);float fiber=.965+.035*cos((p.x+p.y*.34)*185.);if(uQuality>.5)fiber+=.022*cos(p.x*330.-p.y*68.);
 vec3 raised=dye*diffuse*fiber+vec3(1.,.78,.49)*spec*.32;raised*=1.+.20*sweep+.08*sweepTrail;
 vec3 c=cloth;float edgeShadow=ec3Ring(r,starR+.014,.018,aa);c*=1.-.24*edgeShadow;
 c=mix(c,gold*.74,ringA+ringB*.82+ringC+ringD*.82);
 c=mix(c,raised,crossFill);c=mix(c,raised*.98,satin);
 c=mix(c,ivory*.88,edge+innerEdge);c=mix(c,teal*.82,spokeLine*spokeRange*.36);
 c=mix(c,gold,ringStitch*.82);c=mix(c,ivory,ticks*.86+markers*.92);
 float theta=.012*sin(uTime*.18);vec2 np=rot(theta)*p;float ny=np.y;float nw=.047*(1.-smoothstep(.05,.46,abs(ny)));float needle=(1.-smoothstep(-.003,.007,abs(np.x)-nw))*smoothstep(.045,.075,abs(ny))*(1.-smoothstep(.43,.48,abs(ny)));float north=needle*step(0.,ny),south=needle*(1.-step(0.,ny));
 c=mix(c,rust*(.90+.16*sweep),north);c=mix(c,vec3(.77,.87,.79),south);
 float hub=1.-smoothstep(.077,.098,r);c=mix(c,vec3(.035,.125,.15),hub);c=mix(c,gold,ec3Ring(r,.091,.006,aa));c=mix(c,ivory,ec3Ring(r,.078,.003,aa));
 float miniR=.028+.009*cos(4.*a)+.007*cos(8.*a);float mini=1.-smoothstep(.004,.009,abs(r-miniR));c=mix(c,ivory,mini);float pin=1.-smoothstep(.011,.019,r);c=mix(c,gold,pin);
 c+=vec3(.95,.62,.34)*ringGlint*.78;c+=vec3(.24,.15,.06)*movingBand*.38;
 c*=.94+.06*exp(-dot(p,p)*.72);color=vec4(clamp(c,0.,1.),1.);
}
