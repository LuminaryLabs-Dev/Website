vec3 solarHue(float x){
    vec3 ember=vec3(1.00,.205,.045);
    vec3 copper=vec3(1.00,.39,.105);
    vec3 gold=vec3(1.00,.70,.30);
    vec3 champagne=vec3(1.00,.84,.56);
    return mix(mix(ember,copper,smoothstep(0.0,.38,x)),mix(gold,champagne,smoothstep(.58,1.0,x)),smoothstep(.28,.84,x));
}

void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=uvp(pixel);
    float aspect=uResolution.x/max(1.0,uResolution.y);
    float portrait=1.0-smoothstep(.60,1.0,aspect);
    float fitX=clamp(aspect/1.78,.56,1.0);
    float fitY=mix(1.0,.61,portrait);
    vec2 q=vec2(p.x/fitX,p.y*fitY);

    float phase=fract(uTime/max(uDuration,1.0));
    float progress=smoothstep(0.0,.80,phase);
    float exposure=1.0-exp(-2.85*progress);
    float cycleFade=1.0-smoothstep(.918,.998,phase);
    float detail=sat(uQuality);

    vec3 zenith=vec3(.007,.011,.028);
    vec3 upperSky=vec3(.018,.027,.066);
    vec3 dusk=vec3(.072,.052,.095);
    vec3 horizon=vec3(.155,.069,.047);
    vec3 skyColor=mix(horizon,dusk,smoothstep(-.55,.12,q.y));
    skyColor=mix(skyColor,upperSky,smoothstep(-.02,.66,q.y));
    skyColor=mix(skyColor,zenith,smoothstep(.52,1.16,q.y));
    float horizonBand=exp(-pow((q.y+.515)/.19,2.0));
    skyColor+=vec3(.070,.024,.011)*horizonBand;
    float highAir=exp(-pow((q.y-.20)/.78,2.0));
    skyColor+=vec3(.008,.008,.024)*highAir;

    vec2 starCoord=q*61.0;
    vec2 starCell=floor(starCoord);
    vec2 starLocal=fract(starCoord)-.5;
    float starSeed=h2(starCell);
    float starField=step(.975,starSeed)*exp(-dot(starLocal,starLocal)*95.0);
    float starTwinkle=.80+.20*sin(uTime*.48+starSeed*24.0);
    float starVisibility=1.0-.72*smoothstep(.18,.78,progress);
    skyColor+=vec3(.34,.37,.50)*starField*starTwinkle*starVisibility;
    float heroStar=step(.993,starSeed)*starField*mix(.35,1.0,detail);
    float starCross=(exp(-abs(starLocal.x)*180.0)+exp(-abs(starLocal.y)*180.0))*.5;
    skyColor+=vec3(.10,.12,.21)*heroStar*starCross*.22;

    vec3 c=skyColor;
    vec2 origin=vec2(0.0,-.785);
    vec2 rel=q-origin;
    float radialDistance=length(rel);
    float angle=atan(rel.y,rel.x);
    float baseAngle=.365;
    float endAngle=baseAngle+2.77*progress;
    float aaAngle=max(fwidth(angle),.0012);
    float angularGate=smoothstep(baseAngle-aaAngle,baseAngle+aaAngle,angle)
                     *(1.0-smoothstep(endAngle-aaAngle,endAngle+aaAngle,angle));
    float along=clamp((angle-baseAngle)/max(endAngle-baseAngle,.001),0.0,1.0);
    float radialAA=max(fwidth(radialDistance),.00085);

    for(int i=0;i<11;i++){
        float k=float(i);
        float radius=.705+k*.086;
        float radial=abs(radialDistance-radius);
        float lineWidth=.00335+.00035*(1.0-k/10.0);
        float core=1.0-smoothstep(lineWidth-radialAA,lineWidth+radialAA,radial);
        float halo=exp(-radial*radial/(.00060+.00005*k));
        vec3 track=solarHue(clamp(.10+.74*along+.16*k/10.0,0.0,1.0));
        float dose=cycleFade*exposure*angularGate;
        c+=track*dose*(core*1.20+halo*.20);

        float da=abs(angle-endAngle);
        da=min(da,6.2831853-da);
        float tipD2=radial*radial+radius*radius*da*da;
        float tipCore=1.0-smoothstep(.000144,.000441,tipD2);
        float tipWeight=mix(.20,.68,k/10.0);
        c+=track*cycleFade*tipWeight*tipCore*.52;
        if(i==10){float tipHalo=exp(-tipD2/.00076);c+=track*cycleFade*tipHalo*.26;}
    }

    float seedRadius=.705;
    float seedAngle=abs(angle-baseAngle);
    float seedD2=pow(radialDistance-seedRadius,2.0)+seedRadius*seedRadius*seedAngle*seedAngle;
    float seedFade=max(1.0-smoothstep(.025,.15,phase),smoothstep(.918,.992,phase));
    float seedHalo=exp(-seedD2/.0022);
    float seedDisc=1.0-smoothstep(.000361,.000961,seedD2);
    c+=vec3(.95,.30,.09)*seedFade*seedHalo*.42;
    c+=vec3(1.0,.78,.47)*seedFade*seedDisc*.90;

    float farRidge=-.485+.045*sin(q.x*2.4+1.2)+.018*sin(q.x*7.0)+.006*sin(q.x*16.0);
    float midRidge=-.585+.044*sin(q.x*3.25+.4)+.018*sin(q.x*10.5);
    c=mix(c,vec3(.043,.050,.079),1.0-smoothstep(farRidge-.006,farRidge+.006,q.y));
    c=mix(c,vec3(.019,.026,.047),1.0-smoothstep(midRidge-.005,midRidge+.005,q.y));
    float cityHaze=exp(-pow((q.y+.59)/.11,2.0))*(.78+.22*sin(q.x*5.0+1.1));
    c+=vec3(.025,.009,.004)*cityHaze;

    float cityBase=-.685+.012*sin(q.x*3.1);
    float cityId=floor((q.x+1.8)/.15);
    float cityX=-1.8+(cityId+.5)*.15;
    float cityRnd=h2(vec2(cityId,17.3));
    float width=.050+.010*cityRnd;
    float landmark=1.0-step(.5,abs(cityId-14.0));
    float landmarkB=1.0-step(.5,abs(cityId-5.0));
    float height=.065+.17*cityRnd+.11*landmark+.04*landmarkB;
    width+=.018*landmark;
    float cityTop=cityBase+height;
    float cityAA=max(fwidth(q.x),.001);
    float bx=1.0-smoothstep(width-cityAA,width+cityAA,abs(q.x-cityX));
    float by=smoothstep(cityBase-.006,cityBase+.006,q.y)
             *(1.0-smoothstep(cityTop-.005,cityTop+.005,q.y));
    float body=bx*by;
    c=mix(c,vec3(.010,.017,.032),body);
    float wx=abs(fract((q.x-cityX+width)/.034)-.5);
    float wy=abs(fract((q.y-cityBase+.018)/.046)-.5);
    float windowShape=(1.0-smoothstep(.22,.34,wx))*(1.0-smoothstep(.20,.33,wy));
    float windowSeed=h2(floor(vec2((q.x-cityX+width)/.034,(q.y-cityBase+.018)/.046))+vec2(cityId*4.1,9.0));
    float lit=step(.64,windowSeed)*step(cityBase+.02,q.y)*step(q.y,cityTop-.015);
    c+=vec3(1.0,.38,.105)*body*windowShape*lit*(.20+.16*starTwinkle);
    float roofEdge=exp(-pow((q.y-cityTop)/.0035,2.0))*bx;
    c+=vec3(.13,.085,.052)*roofEdge*.14;
    float antenna=landmark*exp(-pow((q.x-cityX)/.002,2.0))*step(cityTop,q.y)*step(q.y,cityTop+.055);
    c=mix(c,vec3(.010,.017,.032),antenna);
    float lamp=landmark*exp(-pow((q.x-cityX)/.006,2.0)-pow((q.y-cityTop-.055)/.006,2.0));
    c+=vec3(.92,.24,.065)*lamp*.38;

    float towerBody=(1.0-smoothstep(.043,.047,abs(q.x+.46)))
                   *smoothstep(-.79,-.77,q.y)*(1.0-smoothstep(-.285,-.275,q.y));
    float towerPlatform=(1.0-smoothstep(.088,.092,abs(q.x+.46)))
                       *(1.0-smoothstep(.012,.016,abs(q.y+.275)));
    float domeDistance=length(vec2((q.x+.46)*.92,(q.y+.275)*1.22));
    float towerDome=(1.0-smoothstep(.060,.066,domeDistance))*step(-.275,q.y);
    float tower=max(towerBody,max(towerPlatform,towerDome));
    c=mix(c,vec3(.007,.013,.026),tower);
    float towerWindow=(1.0-smoothstep(.010,.013,abs(q.x+.46)))
                     *(1.0-smoothstep(.022,.026,abs(q.y+.365)));
    c+=vec3(.88,.27,.07)*towerWindow*(.82+.18*sin(uTime*1.25));
    float towerSlit=(1.0-smoothstep(.006,.009,abs(q.x+.46)))
                   *(1.0-smoothstep(.012,.016,abs(q.y+.51)));
    c+=vec3(.42,.17,.055)*towerSlit*.48;
    float mast=exp(-pow(seg(q,vec2(-.46,-.17),vec2(-.46,-.105))/.002,2.0));
    c+=vec3(.08,.10,.13)*mast*.8;
    float beaconD2=pow(q.x+.46,2.0)+pow(q.y+.105,2.0);
    c+=vec3(.95,.19,.045)*exp(-beaconD2/.00018)*(.36+.14*sin(uTime*1.7));

    float roofLine=-.865+.008*sin(q.x*4.0);
    float roofMask=1.0-smoothstep(roofLine-.004,roofLine+.004,q.y);
    c=mix(c,vec3(.006,.011,.022),roofMask);
    float parapet=exp(-pow((q.y-roofLine)/.003,2.0));
    c+=vec3(.032,.047,.068)*parapet*.20;
    float markerX=abs(fract((q.x+1.5)/.5)-.5);
    float marker=exp(-pow((markerX-.0)/.018,2.0)-pow((q.y-roofLine-.025)/.005,2.0));
    c+=vec3(.19,.10,.045)*marker*.24;

    float vignette=1.0-.10*smoothstep(.72,2.35,length(q*vec2(.56,.72)));
    c*=vignette;
    color=vec4(clamp(c,0.0,1.0),1.0);
}