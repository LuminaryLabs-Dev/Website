// Camera Obscura — Pass 3: refined optical projection, layered city and coherent motion.
float coRoundBox(vec2 p,vec2 b,float r){vec2 q=abs(p)-b+r;return length(max(q,0.))+min(max(q.x,q.y),0.)-r;}
float coHash(float x){return fract(sin(x*12.9898+78.233)*43758.5453);}
void coLayer(inout vec3 c,vec2 p,float t,float layer,float aspect){
    float count=(6.0+layer*2.4)*aspect;
    float drift=sin(t*.19634954+layer*.72)*(.075+layer*.035);
    float x=(p.x/max(aspect,.1)*.5+.5)*count+drift;
    float id=floor(x),local=fract(x);
    float seed=coHash(id+layer*37.);
    float base=layer<.5?-.64:-.73;
    float height=mix(.24,.56,seed)*(layer<.5?.86:1.0)+layer*.10;
    float width=mix(.55,.91,fract(seed*7.31));
    float edge=.008;
    float body=(1.-smoothstep(width*.5,width*.5+edge,abs(local-.5)))
              *smoothstep(base-edge,base+edge,p.y)
              *(1.-smoothstep(base+height-edge,base+height+edge,p.y));
    float tower=step(.78,seed);
    float upper=(1.-smoothstep(width*.30,width*.30+edge,abs(local-.5)))
               *smoothstep(base+height*.56-edge,base+height*.56+edge,p.y)
               *(1.-smoothstep(base+height+edge,base+height+edge*2.,p.y))*tower;
    float roofY=base+height;
    float crown=(1.-smoothstep(.11,.14,abs(local-.5)))
               *smoothstep(roofY-edge,roofY+edge,p.y)
               *(1.-smoothstep(roofY+.065,roofY+.085,p.y))*step(.67,seed);
    vec3 facade=layer<.5?mix(vec3(.075,.11,.15),vec3(.15,.18,.20),seed):mix(vec3(.020,.045,.075),vec3(.09,.125,.16),seed);
    facade*=1.-.22*smoothstep(.1,.5,local);
    c=mix(c,facade,clamp(body+upper*.8+crown*.75,0.,1.));
    if(body>.001){
        vec2 grid=vec2(local*4.0,(p.y-base)*15.0);
        vec2 f=fract(grid)-.5;
        float win=(1.-smoothstep(.125,.17,abs(f.x)))*(1.-smoothstep(.18,.24,abs(f.y)));
        float row=floor(grid.y),col=floor(grid.x);
        float pattern=fract(id*.173+row*.317+col*.239+layer*.11);
        float lit=step(mix(.70,.43,uQuality),pattern);
        float pulse=.86+.14*sin(t*1.35+id*1.7+row*.13);
        vec3 lamp=mix(vec3(1.0,.48,.20),vec3(1.0,.78,.49),fract(id*.31+row*.17));
        c+=win*lit*lamp*pulse*(.72+.10*layer);
    }
    float spire=step(.80,seed)*(1.-smoothstep(.004,.009,abs(local-.5)))
               *smoothstep(roofY+.015,roofY+.03,p.y)
               *(1.-smoothstep(roofY+.22,roofY+.25,p.y));
    c+=spire*vec3(.58,.32,.13)*.48;
}
vec3 coCity(vec2 p,float t,float aspect){
    float phase=6.2831853*mod(t,max(uDuration,1.))/max(uDuration,1.);
    vec3 c=mix(vec3(.025,.055,.115),vec3(.39,.235,.19),smoothstep(-.30,.82,p.y));
    float cloud=.5+.5*sin(p.x*2.7+sin(p.y*3.7+phase*1.15))*sin(p.y*2.0-p.x*1.5+phase*.62);
    c+=vec3(.085,.070,.060)*smoothstep(.58,.84,cloud)*smoothstep(-.12,.74,p.y);
    float starCell=sin(floor(p.x*34.)*12.9898+floor(p.y*21.)*78.233);
    float stars=step(.997,fract(starCell*43758.5453))*smoothstep(.05,.72,p.y);
    c+=stars*vec3(.68,.72,.76)*.42;
    vec2 moonP=p-vec2((.46+.075*sin(phase*.72))*aspect,.56+.028*cos(phase*.7));
    float moonD=length(moonP);
    float moon=1.-smoothstep(.101,.114,moonD);
    float crater=.5+.5*sin(moonP.x*33.+phase*.2)*sin(moonP.y*29.-phase*.13);
    c+=mix(vec3(.55,.57,.56),vec3(.95,.84,.66),crater)*moon*.86;
    c+=vec3(.24,.16,.105)*exp(-moonD*18.)*.22;
    c+=vec3(.11,.060,.035)*exp(-pow((p.y+.04)*3.2,2.))*0.62;
    coLayer(c,p*vec2(.93,1.),t*.60,0.,aspect);
    coLayer(c,p,t,1.,aspect);
    float road=1.-smoothstep(.012,.038,abs(p.y+.755));
    float traffic=fract((p.x/max(aspect,.1)*.5+.5)*3.4+phase*.55);
    float headlight=(1.-smoothstep(.012,.029,abs(traffic-.5)))*road;
    float tail=exp(-abs(fract(traffic+.06)-.5)*34.)*road;
    c+=road*vec3(.022,.034,.047)+headlight*vec3(1.0,.48,.19)*.92+tail*vec3(.36,.12,.045)*.34;
    return c;
}
vec3 coWood(vec2 p){
    float warp=.018*sin(p.x*2.1+p.y*2.9)+.008*sin(p.x*8.3);
    float grain=.5+.5*sin(p.y*54.+warp*88.+sin(p.x*4.1+p.y*1.3)*1.5);
    float knot=exp(-abs(sin(p.x*3.9+p.y*1.6))*24.)*.055;
    float seam=exp(-abs(fract(p.y*2.8)-.5)*84.);
    vec3 wood=mix(vec3(.028,.013,.009),vec3(.18,.075,.029),.24+.23*grain+knot);
    wood+=vec3(.040,.016,.006)*seam*.24;
    return wood;
}
void mainImage(out vec4 color,in vec2 px){
    float aspect=uResolution.x/max(1.,uResolution.y);
    float phase=6.2831853*mod(uTime,max(uDuration,1.))/max(uDuration,1.);
    vec2 p=uvp(px);
    float hx=aspect*.84,hy=.84;
    vec2 panel=p/vec2(hx,hy);
    float panelD=coRoundBox(panel,vec2(1.),.032);
    float aa=max(fwidth(panelD),.0012);
    float panelMask=1.-smoothstep(-aa,aa,panelD);
    vec2 frame=p/vec2(hx+.108,hy+.108);
    float frameD=coRoundBox(frame,vec2(1.),.052);
    float frameMask=1.-smoothstep(-.004,.008,frameD);
    vec3 c=coWood(p*vec2(1.45,1.38));
    c=mix(c,coWood(p*vec2(2.05,1.82)+vec2(.21,.13))*.67,frameMask*(1.-panelMask));
    float outerBevel=exp(-abs(frameD+.024)*40.);
    c+=vec3(.105,.046,.018)*outerBevel*.56;
    float brass=exp(-abs(panelD-.052)*86.);
    c+=vec3(.40,.205,.075)*brass*.48;
    float innerEdge=exp(-abs(panelD+.005)*150.);
    c+=vec3(.76,.50,.22)*innerEdge*.30;
    if(panelMask>.001){
        vec2 lens=panel*(1.+.032*dot(panel,panel));
        lens*=1.+.012*sin(phase*2.);
        lens.x+=.022*lens.y;
        lens.y+=.012*sin(lens.x*3.1);
        vec2 cityP=-vec2(lens.x*aspect*1.035,lens.y*.985)+vec2(.012*aspect,.012);
        cityP.x+=sin(6.2831853*mod(uTime,max(uDuration,1.))/max(uDuration,1.))*.018;
        vec3 projected=coCity(cityP,uTime,aspect);
        float radial=dot(panel,panel);
        float falloff=exp(-radial*.48);
        float paper=.5+.5*sin(panel.x*18.+sin(panel.y*9.))*sin(panel.y*21.);
        projected*= (.70+.30*falloff)*(1.+.018*sin(phase*2.));
        projected+=vec3(.012,.009,.006)*(paper-.5);
        float edgeTint=smoothstep(.42,1.25,radial);
        projected+=vec3(.022,.003,-.019)*edgeTint;
        float glassSheen=pow(max(0.,panel.x*.42-panel.y*.72+.18),12.)*.025;
        projected+=vec3(.58,.64,.68)*glassSheen;
        projected+=vec3(.042,.021,.009)*exp(-radial*2.3);
        float dust=step(.9995,fract(sin(floor(panel.x*27.+uTime*.08)*17.13+floor(panel.y*19.)*7.7)*43758.5));
        projected+=dust*vec3(.32,.21,.12)*.11;
        c=mix(c,projected,panelMask);
    }
    vec2 ap=vec2(p.x/max(aspect,.1),p.y)-vec2(0.,hy+.116);
    float aperture=length(ap);
    float plate=1.-smoothstep(.050,.058,aperture);
    float ring=exp(-abs(aperture-.024)*210.);
    float hole=exp(-aperture*390.);
    c+=vec3(.16,.075,.026)*plate*.42+vec3(.56,.31,.12)*ring*.62+vec3(1.0,.68,.34)*hole*.72;
    float rays=(exp(-abs(ap.x)*165.)+exp(-abs(ap.y)*190.))*.5;
    c+=vec3(.34,.16,.055)*rays*exp(-aperture*18.)*.13;
    float vignette=1.-.19*smoothstep(.65,1.42,length(p/vec2(max(.3,aspect),1.)));
    c*=vignette;
    color=vec4(tone(c),1.);
}
