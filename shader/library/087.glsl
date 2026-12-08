float irisWrap(float a){return mod(a+PI,2.*PI)-PI;}
float irisLine(float d,float width){float aa=max(fwidth(d),.00055);return 1.-smoothstep(width-aa,width+aa,abs(d));}
float irisLineAA(float d,float width,float aa){return 1.-smoothstep(width-aa,width+aa,abs(d));}
float irisRing(float r,float radius,float width){return irisLine(r-radius,width);}

void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=uvp(pixel);
    float r=length(p),a=atan(p.y,p.x);
    // Preserve the original iris cycle's phase, frequency and aperture envelope.
    float phase=uTime*.65-.5;
    float aperture=.26+.19*sin(phase);
    float opening=sat((aperture-.07)/.38);
    float bladeYaw=.035*sin(phase*.5)+.105*(1.-opening);
    float twist=mix(.39,.19,opening);
    float detail=mix(.45,1.,uQuality);
    float aa=max(fwidth(r),.00055);
    float sector=2.*PI/9.;
    float radialWarp=.042*sin(r*5.4);
    float radialSpec=.075*sin(r*5.);

    // Deep anodized housing, floating backplate and concentric machined bezel.
    vec3 col=vec3(.0018,.0032,.0055);
    float plateGlow=1.-smoothstep(.10,1.65,r);
    col+=vec3(.0022,.0052,.0080)*plateGlow;
    float backHalo=1.-smoothstep(0.,.18,abs(r-1.065));
    col+=backHalo*vec3(.0035,.008,.012);
    col+=irisRing(r,1.035,.0024)*vec3(.036,.055,.066)*.74;
    col+=irisRing(r,1.076,.0014)*vec3(.058,.074,.081)*.66;
    float housing=1.-smoothstep(.969-aa,.969+aa,r);
    col=mix(col,vec3(.014,.021,.031),housing);
    col+=irisRing(r,.966,.012)*vec3(.10,.13,.16);
    col+=irisRing(r,.948,.003)*vec3(.46,.31,.16);
    col+=irisRing(r,.934,.009)*vec3(.075,.09,.105);
    col+=irisRing(r,.914,.003)*vec3(.73,.49,.23);
    col+=irisRing(r,.899,.008)*vec3(.12,.15,.17);
    col+=irisRing(r,.876,.003)*vec3(.39,.29,.17);
    col+=irisRing(r,.856,.010)*vec3(.055,.075,.092);
    col+=irisRing(r,.829,.003)*vec3(.31,.23,.14);
    col+=irisRing(r,.811,.008)*vec3(.045,.065,.08);
    col+=irisRing(r,.797,.0016)*vec3(.24,.19,.12)*.52;
    col+=irisRing(r,.787,.0010)*vec3(.11,.16,.18)*.42;
    col+=irisRing(r,.972,.0018)*vec3(.15,.19,.22)*.45;

    // A rotating scale, with long index cuts and short secondary graduations.
    float tickCoord=(a-uTime*.012+PI)*(72./(2.*PI));
    float tickId=floor(tickCoord);
    float tickLocal=fract(tickCoord)-.5;
    float major=1.-step(.5,mod(tickId,6.));
    float tickWidth=mix(.0013,.0027,major);
    float tickLength=mix(.018,.036,major);
    float tick=irisLine(tickLocal,.5*tickWidth/max(r,.01));
    float tickBand=smoothstep(.86,.866,r)*(1.-smoothstep(.86+tickLength,.866+tickLength,r));
    col+=tick*tickBand*vec3(.43,.33,.20);
    float minuteMark=irisRing(r,.889,.0009)*(.5+.5*cos(a*144.));
    col+=minuteMark*vec3(.12,.13,.13)*.22;

    // Nine overlapping iris leaves: curved boundaries, raised laps and beveled tips.
    for(int i=0;i<9;i++){
        float fi=float(i);
        float base=fi*sector+bladeYaw;
        // Rotation preserves radius; subtracting the blade angle avoids nine matrix rotations.
        float br=r;
        float local=irisWrap(a-base+twist*(br-.47)+radialWarp);
        float halfAngle=.431+.010*sin(fi*sector+.38);
        float edgeCoord=clamp(abs(local)/halfAngle,0.,1.);
        float curve=edgeCoord*edgeCoord*(3.-2.*edgeCoord);
        float inner=aperture+.018+.027*curve+.0045*sin(local*5.2+fi*.55);
        float outer=.817-.023*curve+.006*sin(local*2.0+fi*.55);
        float radialIn=smoothstep(inner-aa,inner+aa,br);
        float radialOut=1.-smoothstep(outer-aa,outer+aa,br);
        float side=1.-smoothstep(halfAngle-fwidth(local),halfAngle+fwidth(local),abs(local));
        float mask=radialIn*radialOut*side;

        // A compact directional studio model keeps the 2D leaf lighting inexpensive.
        float diffuse=.58+.24*cos(local*2.7+br*2.1+fi*.42);
        float specA=local+.17+radialSpec;
        float spec=exp(-specA*specA*76.)*.80;
        float alt=.5+.5*cos(fi*2.094);
        vec3 alloy=mix(vec3(.105,.139,.165),vec3(.218,.177,.119),alt*.38);
        float brush=.5+.5*sin(br*310.+local*18.+fi*1.7);
        vec3 face=alloy*(.74+.60*diffuse);
        face*=.90+.092*brush*detail;
        face+=vec3(1.0,.84,.62)*spec*.92;
        float broadSpec=spec*smoothstep(inner+.03,inner+.10,br)*(1.-smoothstep(outer-.08,outer-.02,br));
        face+=broadSpec*vec3(.11,.15,.17);

        // Machined longitudinal channels and a narrow raised overlap lip.
        float localAA=max(fwidth(local),.00055);
        float channelA=irisLineAA(local-.205,.0019,localAA);
        float channelB=irisLineAA(local+.105,.0015,localAA);
        float channelBand=smoothstep(inner+.045,inner+.07,br)*(1.-smoothstep(outer-.055,outer-.025,br));
        float channels=channelA+channelB;
        face*=1.-channels*channelBand*.20*detail;
        face+=channels*channelBand*vec3(.16,.19,.20)*.075*detail;
        float overlapBand=smoothstep(inner+.035,inner+.065,br)*(1.-smoothstep(outer-.065,outer-.035,br));
        float seamShadow=(1.-smoothstep(0.,.020,abs(local+halfAngle*.77)))*overlapBand;
        float leading=1.-smoothstep(0.,.016,abs(abs(local)-halfAngle));
        float innerBevel=1.-smoothstep(0.,.020,abs(br-inner));
        face*=1.-seamShadow*.24*detail;
        face+=leading*vec3(.25,.31,.34)*.58;
        face+=innerBevel*vec3(.72,.78,.75)*.78;
        col=mix(col,face,mask);
    }

    // Repeated blade pivots: a bronze retaining collar around each dark hex socket.
    float pivotLocal=mod(a-bladeYaw+sector*.5,sector)-sector*.5;
    float pivotDist=length(vec2(r-.774,pivotLocal*.774));
    float pivotOuter=irisLine(pivotDist,.017);
    float pivotRim=irisLine(pivotDist,.0115);
    float pivotSocket=irisLine(pivotDist,.0067);
    col+=pivotOuter*vec3(.17,.13,.085)*.82;
    col+=pivotRim*vec3(.61,.43,.22)*.95;
    col=mix(col,vec3(.018,.025,.031),pivotSocket*.96);
    float pivotSlot=irisLine(abs(pivotLocal)-.0017,.0012)*irisLine(r-.774,.006);
    col+=pivotSlot*pivotSocket*vec3(.22,.18,.12);

    // Nine synchronized cam followers ride the outer blade track.
    float camLocal=mod(a-bladeYaw+sector*.5,sector)-sector*.5;
    float camRadius=.844+.0045*sin(phase);
    float camDist=length(vec2(r-camRadius,camLocal*.844));
    float camShadow=irisLine(camDist,.014);
    float camRim=irisLine(camDist,.010);
    float camSocket=irisLine(camDist,.0052);
    col+=camShadow*vec3(.075,.078,.074)*.82;
    col+=camRim*vec3(.72,.52,.27)*.92;
    col=mix(col,vec3(.014,.020,.026),camSocket*.94);
    float camSweep=(1.-smoothstep(0.,.12,abs(irisWrap(a-uTime*.045))))*irisRing(r,.844,.004);
    col+=camSweep*vec3(.10,.20,.24)*.42;

    // Perimeter fasteners and radial mounting recesses.
    float fastLocal=mod(a+sector*.5,sector)-sector*.5;
    float fastDist=length(vec2(r-.924,fastLocal*.924));
    float fastOuter=irisLine(fastDist,.018);
    float fastRim=irisLine(fastDist,.0125);
    float fastSocket=irisLine(fastDist,.0072);
    col+=fastOuter*vec3(.11,.13,.15);
    col+=fastRim*vec3(.66,.47,.24);
    col=mix(col,vec3(.026,.034,.043),fastSocket*.95);
    float fastGlint=1.-smoothstep(0.,.008,abs(fastDist-.011));
    col+=fastGlint*vec3(.85,.67,.37)*.24;

    // Optical glass remains cool and luminous, with a slow moving reflection.
    float lensMask=1.-smoothstep(aperture-aa,aperture+aa,r);
    float lensR=max(r,.0001);
    float glass=.5+.5*cos(lensR*88.-phase*.28+.28*sin(a*9.));
    float film=.5+.5*cos(lensR*146.-phase*.18+.22*sin(a*3.));
    vec3 lens=vec3(.0025,.011,.020)+vec3(.020,.079,.112)*exp(-r*4.2);
    lens+=vec3(.018,.052,.072)*glass*exp(-r*2.6);
    lens+=(film-.5)*vec3(.012,.034,.044)*exp(-r*1.45);
    float reflectionA=exp(-pow((p.y-.13+p.x*.24+.025*sin(phase*.5))*24.,2.))*exp(-r*1.55);
    float reflectionB=exp(-pow((p.y+.21-p.x*.58-.018*cos(phase*.7))*34.,2.))*exp(-r*2.1);
    lens+=vec3(.22,.48,.58)*reflectionA*.32+vec3(.09,.23,.29)*reflectionB*.22;
    float fresnelEdge=pow(sat(lensR/max(aperture,.001)),5.);
    lens+=vec3(.014,.048,.061)*fresnelEdge;
    float reticleRing=irisRing(r,aperture*.34,.0011);
    lens+=reticleRing*vec3(.045,.12,.15)*.24;
    lens+=vec3(.008,.025,.035)*(.5+.5*cos(a*9.+phase*.12))*exp(-r*2.);
    col=mix(col,lens,lensMask);
    col+=irisRing(r,aperture,.0023)*vec3(.54,.65,.66)*.95;
    col+=irisRing(r,aperture+.012,.002)*vec3(.13,.19,.20)*.72;

    // Soft separation and a low-contrast optical bench beyond the housing.
    col+=exp(-abs(r-.972)*42.)*vec3(.032,.052,.072);
    col+=irisRing(r,1.112,.0012)*vec3(.018,.028,.035)*.55;
    float vignette=smoothstep(1.48,.30,r);
    col*=.80+.20*vignette;
    color=vec4(clamp(col,0.,1.),1.);
}