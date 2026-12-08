// Camera Obscura — Super Shader: inverted pinhole city, optical chamber and seamless motion.
float coRoundBox(vec2 p,vec2 b,float r){vec2 q=abs(p)-b+r;return length(max(q,0.))+min(max(q.x,q.y),0.)-r;}
float coHash(float x){return fract(sin(x*127.1+311.7)*43758.5453123);}
float coHash2(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
float coLine(float d,float w){return 1.-smoothstep(w*.65,w*1.45,abs(d));}
void coBuilding(inout vec3 c,vec2 p,float phase,float layer,float aspect){
    float L=layer*.5;
    float density=mix(8.4,5.8,L)*clamp(aspect,.62,2.35);
    float drift=sin(phase+layer*1.73)*mix(.012,.034,L);
    float x=(p.x/max(aspect,.1)*.5+.5)*density+drift*density;
    float id=floor(x),local=fract(x);
    float seed=coHash(id+layer*41.);
    float width=mix(.59,.94,fract(seed*17.31));
    float base=mix(-.59,-.745,L);
    float height=mix(.20,.43,fract(seed*37.13))+L*.14;
    float edge=max(fwidth(local)*.8,.0012);
    float side=abs(local-.5);
    float lower=(1.-smoothstep(width*.5-edge,width*.5+edge,side))
               *smoothstep(base-edge,base+edge,p.y)
               *(1.-smoothstep(base+height*.64-edge,base+height*.64+edge,p.y));
    float upperWidth=width*mix(.42,.76,fract(seed*23.71));
    float upper=(1.-smoothstep(upperWidth*.5-edge,upperWidth*.5+edge,side))
               *smoothstep(base+height*.58-edge,base+height*.58+edge,p.y)
               *(1.-smoothstep(base+height-edge,base+height+edge,p.y));
    float full=(1.-smoothstep(width*.5-edge,width*.5+edge,side))
              *smoothstep(base-edge,base+edge,p.y)
              *(1.-smoothstep(base+height-edge,base+height+edge,p.y));
    float crownWidth=upperWidth*mix(.38,.74,fract(seed*41.37));
    float crown=(1.-smoothstep(crownWidth*.5-edge,crownWidth*.5+edge,side))
               *smoothstep(base+height*.90-edge,base+height*.90+edge,p.y)
               *(1.-smoothstep(base+height*1.06-edge,base+height*1.06+edge,p.y));
    float style=fract(seed*61.73);
    float stepped=max(lower,max(upper,crown));
    float domeD=length(vec2(side/max(crownWidth*.5,.04),(p.y-(base+height*.79))/max(height*.22,.04)));
    float dome=(1.-smoothstep(1.-edge*8.,1.+edge*8.,domeD))
              *smoothstep(base+height*.58-edge,base+height*.58+edge,p.y);
    float body=mix(full,stepped,step(.28,style));
    body=mix(body,max(lower,dome),step(.79,style));
    vec3 farA=vec3(.105,.145,.195),farB=vec3(.18,.205,.225);
    vec3 midA=vec3(.035,.075,.115),midB=vec3(.095,.135,.16);
    vec3 nearA=vec3(.018,.038,.065),nearB=vec3(.065,.095,.12);
    vec3 facade=L<.25?mix(farA,farB,seed):L<.75?mix(midA,midB,seed):mix(nearA,nearB,seed);
    float sideShade=smoothstep(.06,.48,local);
    facade*=1.-.20*sideShade;
    float verticalWash=smoothstep(base,base+height,p.y);
    facade*=.86+.14*verticalWash;
    c=mix(c,facade,clamp(body,0.,1.));
    float roofY=base+height;
    float roofLine=coLine(p.y-roofY,edge*2.0)*body;
    float ledge=coLine(p.y-(base+height*.64),edge*1.8)*lower*step(.28,style);
    c+=vec3(.22,.205,.17)*roofLine*.19+vec3(.20,.22,.23)*ledge*.16;
    float windowCols=mix(2.0,3.5,L)+step(.72,seed)*.55;
    vec2 cell=vec2(local*windowCols,(p.y-base)*mix(7.0,11.0,L));
    vec2 f=abs(fract(cell)-.5);
    float wx=max(fwidth(cell.x)*.30,.035),wy=max(fwidth(cell.y)*.30,.045);
    float windows=(1.-smoothstep(.19-wx,.19+wx,f.x))
                 *(1.-smoothstep(.26-wy,.26+wy,f.y))*body;
    vec2 cellId=floor(cell);
    float windowSeed=coHash2(vec2(id*7.+cellId.x*1.91,cellId.y+layer*31.));
    float lit=step(mix(.76,.43,uQuality),windowSeed);
    float pulse=.91+.09*sin(phase*2.+id*.73+cellId.y*.31+cellId.x*.19);
    vec3 warm=mix(vec3(1.,.49,.24),vec3(1.,.82,.55),coHash(id+cellId.y*.21));
    c+=windows*lit*warm*pulse*mix(.56,.88,L);
    float pilaster=coLine(fract(local*4.)-.5,.035)*body*step(.44,seed);
    c+=pilaster*vec3(.12,.15,.17)*.25;
    float balcony=coLine(p.y-(base+height*.38),.0025)*body*step(.72,seed);
    c+=vec3(.19,.22,.23)*balcony*.22;
    float mastX=abs(local-.5);
    float mast=coLine(mastX,.0032)*smoothstep(roofY+.012,roofY+.026,p.y)
              *(1.-smoothstep(roofY+.14,roofY+.17,p.y))*step(.78,seed);
    float beacon=coLine(p.y-(roofY+.145),.0035)*coLine(mastX,.008)*step(.82,seed);
    c+=mast*vec3(.20,.16,.12)*.8+beacon*vec3(1.,.28,.10)*(.6+.4*sin(phase*3.+id));
}

vec3 coCity(vec2 p,float phase,float aspect){
    float horizon=smoothstep(-.36,.48,p.y);
    vec3 c=mix(vec3(.024,.050,.092),vec3(.39,.245,.19),horizon);
    float cloudA=.5+.5*sin(p.x*2.15+sin(p.y*3.1+phase*2.)*.72+phase);
    float cloudB=.5+.5*sin(p.x*4.55-p.y*2.35-phase);
    float cloudC=.5+.5*sin(p.x*7.2+p.y*1.55+phase*2.);
    float cloudD=.5+.5*sin(p.x*1.72+sin(p.y*4.25+phase*2.)*.92+phase);
    float cloudE=.5+.5*sin(p.x*3.15-p.y*2.05+phase*2.);
    float cloudField=cloudA*.24+cloudB*.20+cloudC*.16+cloudD*.25+cloudE*.15;
    float cloud=smoothstep(.38,.70,cloudField);
    float cloudBand=exp(-pow((p.y-.16-.045*sin(p.x*2.2+phase))*3.1,2.));
    float cloudWisps=smoothstep(.54,.76,cloudD*.68+cloudE*.32);
    c+=vec3(.145,.094,.082)*cloud*smoothstep(-.22,.76,p.y);
    c+=vec3(.085,.060,.064)*cloudWisps*smoothstep(-.02,.82,p.y)*.34;
    c+=vec3(.065,.038,.030)*cloudBand*.24;
    vec2 starCoord=p*vec2(27.,18.);
    vec2 starCell=floor(starCoord),starLocal=fract(starCoord)-.5;
    float starSeed=coHash2(starCell);
    vec2 starJitter=vec2(coHash2(starCell+4.1),coHash2(starCell+9.7))*.36-.18;
    float starShape=exp(-dot(starLocal-starJitter,starLocal-starJitter)*1600.);
    float starMask=step(.991,starSeed)*starShape*smoothstep(-.02,.72,p.y);
    float twinkle=.76+.24*sin(phase*2.+starSeed*29.);
    c+=starMask*twinkle*vec3(.64,.72,.82)*.72;
    vec2 moonP=p-vec2((.34+.045*sin(phase))*aspect,.57+.018*cos(phase));
    float moonD=length(moonP);
    float moon=1.-smoothstep(.096,.108,moonD);
    float crater=.5+.5*sin(moonP.x*41.+phase*.08)*sin(moonP.y*35.-phase*.06);
    c+=mix(vec3(.48,.51,.54),vec3(.94,.84,.69),crater)*moon*.88;
    c+=vec3(.24,.15,.095)*exp(-moonD*17.)*.22;
    c+=vec3(.15,.092,.064)*exp(-moonD*7.)*.11;
    float horizonGlow=exp(-pow((p.y+.04)*3.0,2.))*(.75+.25*sin(p.x*2.1+phase));
    c+=vec3(.105,.055,.032)*horizonGlow*.58;
    coBuilding(c,p,phase,0.,aspect);
    coBuilding(c,p,phase,2.,aspect);
    float road=coLine(p.y+.755,.024);
    float lane=fract((p.x/max(aspect,.1)*.5+.5)*5.2+phase*.15915494);
    float head=coLine(lane-.5,.015)*road;
    float tail=exp(-abs(fract(lane+.065)-.5)*48.)*road;
    c+=road*vec3(.018,.030,.042)+head*vec3(1.,.55,.28)*.82+tail*vec3(.42,.13,.06)*.32;
    return c;
}
vec3 coWood(vec2 p){
    float warp=.024*sin(p.x*2.4+p.y*2.1)+.009*sin(p.x*9.1-p.y*1.7);
    float broad=sin(p.y*38.+warp*52.+sin(p.x*3.7+p.y*1.2)*1.8);
    float fine=sin(p.y*118.+warp*126.+sin(p.x*13.2+p.y*2.3)*1.1);
    float pores=sin(p.y*292.+p.x*17.+sin(p.x*4.1)*.7);
    float knot=exp(-abs(sin(p.x*3.4+p.y*1.35))*29.)*.10;
    float grain=.5+.23*broad+.17*fine+.055*pores+knot;
    float join=exp(-abs(fract(p.y*2.65)-.5)*105.);
    float ray=exp(-abs(sin(p.x*1.7+p.y*.45))*18.)*.035;
    vec3 dark=vec3(.022,.010,.007),light=vec3(.205,.087,.034);
    vec3 wood=mix(dark,light,clamp(.23+.34*grain+ray,0.,1.));
    wood+=vec3(.035,.014,.005)*join*.22;
    wood-=vec3(.018,.009,.004)*smoothstep(.78,.98,pores);
    return wood;
}
vec3 coScrew(vec2 p,float r){
    float d=length(p);
    float face=1.-smoothstep(r*.72,r*.91,d);
    float rim=exp(-abs(d-r*.84)*190.);
    float slot=coLine(p.y,r*.105)*coLine(p.x,r*.62);
    float glint=exp(-dot(p-vec2(-r*.22,r*.25),p-vec2(-r*.22,r*.25))*8500.);
    vec3 metal=vec3(.27,.145,.058)*face+vec3(.68,.43,.20)*rim*.65;
    metal-=vec3(.12,.065,.028)*slot*.72;
    metal+=vec3(.82,.64,.38)*glint*.42;
    return metal;
}
void mainImage(out vec4 color,in vec2 px){
    float aspect=uResolution.x/max(1.,uResolution.y);
    float portrait=1.-smoothstep(.72,.98,aspect);
    float phase=6.2831853*fract(uTime/max(uDuration,1.));
    vec2 p=uvp(px);
    float hx=mix(aspect*.84,.80,portrait);
    float hy=mix(.84,1.24,portrait);
    float imageAspect=hx/hy;
    vec2 panel=p/vec2(hx,hy);
    float panelD=coRoundBox(panel,vec2(1.),.032);
    float aa=max(fwidth(panelD),.0012);
    float panelMask=1.-smoothstep(-aa,aa,panelD);
    vec2 frame=p/vec2(hx+.108,hy+.108);
    float frameD=coRoundBox(frame,vec2(1.),.052);
    float frameMask=1.-smoothstep(-.004,.008,frameD);
    vec3 c=coWood(p*vec2(mix(1.45,1.72,portrait),mix(1.38,1.56,portrait)));
    c=mix(c,coWood(p*vec2(2.05,1.82)+vec2(.21,.13))*.70,frameMask*(1.-panelMask));
    float outerBevel=exp(-abs(frameD+.024)*54.);
    float innerBevel=exp(-abs(panelD+.012)*175.);
    float brass=exp(-abs(panelD-.050)*112.);
    float brassBrush=.5+.5*sin(atan(panel.y,panel.x)*76.+dot(panel,panel)*180.);
    c+=vec3(.105,.046,.018)*outerBevel*.58;
    c+=vec3(.40,.205,.075)*brass*(.38+.08*brassBrush);
    c+=vec3(.76,.50,.22)*innerBevel*.34;
    float frameInlay=exp(-abs(frameD+.078)*210.);
    c+=vec3(.34,.17,.062)*frameInlay*.32;
    vec2 screwA=vec2(hx+.061,hy+.061);
    c+=coScrew(p-vec2(screwA.x,screwA.y),.019);
    c+=coScrew(p-vec2(-screwA.x,screwA.y),.019);
    c+=coScrew(p-vec2(screwA.x,-screwA.y),.019);
    c+=coScrew(p+screwA,.019);
    if(panelMask>.001){
        float r2=dot(panel,panel);
        float radialWarp=1.+.024*r2-.004*r2*r2;
        vec2 lens=panel*radialWarp;
        lens.x+=.014*lens.y+.003*sin(phase)*lens.y;
        lens.y+=.009*sin(lens.x*2.8);
        vec2 cityP=-vec2(lens.x*imageAspect*1.035,lens.y*.985)+vec2(.012*imageAspect,.012);
        cityP.x+=sin(phase)*.014*imageAspect;
        vec3 projected=coCity(cityP,phase,imageAspect);
        float radial=dot(panel,panel);
        float falloff=exp(-radial*.48);
        float paper=.5+.5*sin(panel.x*18.+sin(panel.y*9.))*sin(panel.y*21.);
        projected*= (.70+.30*falloff)*(1.+.012*sin(phase*2.));
        projected+=vec3(.012,.009,.006)*(paper-.5);
        float edgeTint=smoothstep(.42,1.25,radial);
        projected+=vec3(.022,.003,-.019)*edgeTint;
        float fresnelEdge=pow(clamp(max(abs(panel.x),abs(panel.y)),0.,1.),5.);
        float glassSheen=pow(max(0.,panel.x*.48-panel.y*.68+.16),18.)*.032;
        float reflectionBand=exp(-pow((panel.x+panel.y*.34-.38)*8.,2.))*.012;
        projected+=vec3(.58,.64,.68)*(glassSheen+reflectionBand);
        projected+=vec3(.026,.014,.008)*fresnelEdge*.42;
        float dustSeed=coHash2(floor(panel*vec2(41.,29.)));
        vec2 dustLocal=fract(panel*vec2(41.,29.))-.5;
        float dust=step(.997,dustSeed)*exp(-dot(dustLocal,dustLocal)*90.);
        projected+=dust*vec3(.40,.27,.16)*.12;
        float ray=exp(-abs(panel.x+.018*panel.y)*54.)*smoothstep(-.55,.92,panel.y);
        projected+=vec3(.11,.055,.022)*ray*(.022+.006*sin(phase*2.));
        c=mix(c,projected,panelMask);
    }
    float apertureY=hy+.116;
    vec2 ap=vec2(p.x/max(aspect,.1),p.y)-vec2(0.,apertureY);
    float aperture=length(ap);
    float plate=1.-smoothstep(.050,.058,aperture);
    float ring=exp(-abs(aperture-.024)*245.);
    float innerRing=exp(-abs(aperture-.012)*330.);
    float hole=exp(-aperture*430.);
    float diffraction=(.5+.5*cos(aperture*430.))*exp(-aperture*24.)/(1.+aperture*18.);
    float aperturePulse=.96+.04*sin(phase*2.);
    c+=vec3(.16,.075,.026)*plate*.42;
    c+=vec3(.56,.31,.12)*ring*.62+vec3(.76,.51,.26)*innerRing*.28;
    c+=vec3(1.0,.68,.34)*hole*.78*aperturePulse+vec3(.35,.18,.07)*diffraction*.12;
    float rays=(exp(-abs(ap.x)*165.)+exp(-abs(ap.y)*190.))*.5;
    c+=vec3(.34,.16,.055)*rays*exp(-aperture*18.)*.13;
    float vignette=1.-.19*smoothstep(.65,1.42,length(p/vec2(max(.3,aspect),1.)));
    c*=vignette;
    color=vec4(tone(c),1.);
}
