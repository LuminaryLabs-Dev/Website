// Euclid Orchard — primitive points bloom as a restrained, rotating number garden.
int gcdEuclid(int a,int b,out int steps){a=abs(a);b=abs(b);steps=0;for(int i=0;i<8;i++){if(b==0)break;int r=a%b;a=b;b=r;steps++;}return a;}
float strokeAA(float d,float width,float aa){return 1.-smoothstep(width-aa,width+aa,d);}
float leafDistance(vec2 p,vec2 center){return length(vec2((p.x-center.x)/.118,(p.y-center.y)/.073));}
void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=uvp(pixel);
    float aspect=uResolution.x/max(1.0,uResolution.y);
    vec2 screenP=p/vec2(max(1.0,aspect),max(1.0,1.0/aspect));
    float edge=max(abs(screenP.x),abs(screenP.y));
    float panel=1.0-smoothstep(.984,.999,edge);

    vec2 q=p*13.0;
    ivec2 lattice=ivec2(floor(q+0.5));
    vec2 f=q-vec2(lattice);
    int euclidSteps;
    int g=gcdEuclid(lattice.x,lattice.y,euclidSteps);
    float d=length(f),r=length(p);
    float aa=max(fwidth(d),.0024);

    float vignette=1.0-.30*smoothstep(.62,1.58,length(screenP));
    vec3 c=mix(vec3(.008,.017,.026),vec3(.024,.050,.060),exp(-1.42*r*r));
    c+=vec3(.008,.018,.020)*exp(-abs(screenP.y)*2.0);

    float gridD=min(.5-abs(f.x),.5-abs(f.y));
    float grid=strokeAA(gridD,.0048,aa*.26);
    c+=panel*grid*vec3(.040,.085,.098);
    float majorX=(lattice.x%5==0)?1.0:0.0;
    float majorY=(lattice.y%5==0)?1.0:0.0;
    float major=max(majorX*strokeAA(.5-abs(f.x),.009,aa*.28),majorY*strokeAA(.5-abs(f.y),.009,aa*.28));
    c+=panel*major*vec3(.065,.135,.145);

    float axes=max(strokeAA(abs(p.x),.0035,aa*.22),strokeAA(abs(p.y),.0035,aa*.22));
    c+=panel*axes*vec3(.19,.30,.30);
    float ringD=abs(fract(r*5.2+.5)-.5)/5.2;
    float rings=strokeAA(ringD,.0024,.0012);
    c+=panel*rings*vec3(.030,.072,.082)*exp(-r*.20);

    float angle=atan(p.y,p.x+1e-7);
    float delta=abs(atan(sin(angle-uTime*.46),cos(angle-uTime*.46)));
    float beam=exp(-delta*delta*165.0);
    float beamCore=exp(-delta*delta*1150.0);
    float pulsePhase=fract(uTime*.038);
    float pulseRadius=.18+.92*pulsePhase;
    float pulseEnvelope=smoothstep(.015,.11,pulsePhase)*(1.0-smoothstep(.87,.985,pulsePhase));
    float pulse=exp(-pow(r-pulseRadius,2.0)*150.0)*pulseEnvelope;
    float surveyArc=strokeAA(abs(r-.91),.009,aa*.25)*beamCore;
    c+=panel*vec3(.032,.10,.105)*beam*exp(-r*.20);
    c+=panel*vec3(.18,.25,.20)*beamCore*exp(-r*.22);
    c+=panel*vec3(.030,.088,.078)*pulse*(.24+.76*beam);
    c+=panel*vec3(.20,.28,.22)*surveyArc*.65;

    float primitive=float(g==1);
    float composite=float(g>1);
    float origin=float(g==0);
    float theta=atan(float(lattice.y),float(lattice.x)+1e-5);
    float euclidDepth=clamp(float(euclidSteps)/7.0,0.0,1.0);
    float phase=float(lattice.x*7+lattice.y*11)*.105+euclidDepth*.65;
    float orientation=.36*theta+.10*sin(phase);
    float breathe=1.0+.045*sin(uTime*1.05+phase);
    float glyphScale=1.10+.22*exp(-r*1.55)+.025*euclidDepth;
    vec2 flower=rot(-orientation)*f*(breathe/glyphScale);
    float d0=leafDistance(flower,vec2(.155,0.0));
    float d1=leafDistance(flower,vec2(-.155,0.0));
    float d2=leafDistance(flower,vec2(0.0,.155));
    float d3=leafDistance(flower,vec2(0.0,-.155));
    float leafD=min(min(d0,d1),min(d2,d3));
    float petals=1.0-smoothstep(.82,1.22,leafD);
    float edgeD=min(min(abs(d0-1.0),abs(d1-1.0)),min(abs(d2-1.0),abs(d3-1.0)));
    float petalEdges=1.0-smoothstep(.075,.13,edgeD);
    float core=strokeAA(length(flower),.055,aa*.34);
    float outer=strokeAA(abs(d-.315),.012,aa*.26);
    float halo=exp(-d*d*13.0);
    float variety=.5+.5*sin(float(lattice.x*5-lattice.y*3)*.19);
    vec3 gold=mix(vec3(1.00,.76,.42),vec3(.69,.82,.58),variety*.15);
    vec3 euclidTint=mix(vec3(.98,.72,.39),vec3(.31,.72,.73),euclidDepth*.78);
    vec3 ivory=vec3(.92,.93,.79);
    float illumination=.44+.56*beam;
    float distanceFade=1.0-.34*smoothstep(.72,1.72,r);
    c+=panel*primitive*mix(gold,euclidTint,.30)*(petals*.82+petalEdges*.22+outer*.14)*illumination*distanceFade;
    c+=panel*primitive*gold*core*illumination*distanceFade;
    c+=panel*primitive*ivory*halo*(.045+.10*beam);

    float factorShade=clamp(log2(float(max(g,2)))*.20,0.0,.70);
    vec3 divisorColor=(g%2==0)?vec3(.18,.46,.51):((g%3==0)?vec3(.24,.48,.39):vec3(.31,.40,.54));
    float divisorRing=strokeAA(abs(d-(.12+.045*factorShade)),.009,aa*.28);
    float divisorCore=strokeAA(d,.031,aa*.28);
    float divisorHalo=exp(-d*d*22.0);
    c+=panel*composite*mix(divisorColor,vec3(.30,.56,.58),euclidDepth*.35)*(divisorRing*.31+divisorCore*.34+divisorHalo*.035)*(.48+.52*beam);

    float originRings=strokeAA(abs(d-.34),.012,aa*.30)+strokeAA(abs(d-.285),.008,aa*.28);
    float compass=max(strokeAA(abs(f.x),.012,aa*.25),strokeAA(abs(f.y),.012,aa*.25));
    c+=panel*origin*vec3(.62,.79,.72)*originRings*.90;
    c+=panel*origin*vec3(.80,.83,.66)*compass*.22;
    c+=panel*origin*vec3(.98,.77,.43)*strokeAA(d,.066,aa*.32);

    float frame=strokeAA(abs(edge-.962),.0024,.0012);
    c+=frame*vec3(.20,.34,.34);
    c*=vignette;
    color=vec4(clamp(c,0.0,1.0),1.0);
}