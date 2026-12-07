// A blue-hour monsoon crossing: rain, wet steel, amber lamps and one red signal.
float railRain(vec2 uv,float density,float scale,float speed){
    vec2 g=uv*vec2(scale,scale*.60);
    g.x+=g.y*.17+uTime*speed;
    g.y-=uTime*speed*2.55;
    vec2 cell=floor(g),f=fract(g);
    float seed=h2(cell);
    float len=mix(.24,.82,seed);
    float dx=f.x-.5+(f.y-.5)*.13;
    float streak=1.0/(1.0+dx*dx*185.0);
    float body=smoothstep(.01,.075,f.y)*(1.0-smoothstep(len,len+.12,f.y));
    return step(1.0-density,seed)*streak*body;
}
float railBox(vec2 p,vec2 b,float r){
    vec2 d=abs(p)-b+r;
    return length(max(d,0.0))+min(max(d.x,d.y),0.0)-r;
}
void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=uvp(pixel);
    float aspect=uResolution.x/max(1.0,uResolution.y);
    vec2 q=vec2(p.x/max(.1,aspect),p.y);
    float t=uTime;
    float horizon=.112+.003*sin(t*.04);
    float y=q.y;
    float depth=max(.028,horizon-y);
    float z=.36/depth;
    float wx=q.x/depth;
    float groundMask=1.0-smoothstep(horizon-.003,horizon+.003,y);

    // Layered storm clouds leave a warm strip of light above the rails.
    float skyHeight=sat((y-horizon+.02)/1.08);
    vec3 sky=mix(vec3(.0015,.004,.012),vec3(.012,.030,.052),pow(skyHeight,1.08));
    float cloudA=noise2(q*vec2(1.45,4.0)+vec2(t*.009,-t*.003));
    float cloudB=noise2(q*vec2(4.8,9.0)+vec2(-t*.022,t*.007));
    float cloudField=cloudA*.78+cloudB*.22;
    float cloudBottom=.22+.055*sin(q.x*2.1+t*.014)+.035*(cloudA-.5);
    float cloudTop=.79+.045*sin(q.x*2.7-t*.012)+.025*(cloudA-.5);
    float cloudBand=smoothstep(cloudBottom,cloudBottom+.085,y)*(1.0-smoothstep(cloudTop-.055,cloudTop+.045,y));
    float cloudMass=smoothstep(.43,.66,cloudField)*cloudBand;
    sky=mix(sky,vec3(.0022,.0075,.018),cloudMass*.88);
    float cloudRim=smoothstep(.47,.55,cloudField)*(1.0-smoothstep(.64,.73,cloudField))*cloudBand;
    sky+=vec3(.018,.045,.070)*cloudRim*.72;
    float farRidge=horizon+.030*sin(q.x*3.0+.4)+.013*(cloudA-.5);
    float ridgeMask=1.0-smoothstep(farRidge-.011,farRidge+.011,y);
    sky=mix(sky,vec3(.004,.014,.021),ridgeMask);
    float secondRidge=farRidge-.042-.009*sin(q.x*5.0+1.7);
    sky=mix(sky,vec3(.008,.021,.026),1.0-smoothstep(secondRidge-.008,secondRidge+.008,y));
    float hazeCoord=(y-horizon-.075)*12.0;
    float sodiumHaze=1.0/(1.0+hazeCoord*hazeCoord);
    sky+=vec3(.032,.016,.006)*sodiumHaze*(.62+.38*cloudB);
    float mist=1.0/(1.0+abs(y-horizon)*18.0);
    sky+=vec3(.010,.027,.032)*mist;

    // Wet ballast carries broken reflections beneath the receding track.
    vec2 groundUV=vec2(wx*.60,z*1.55);
    float detailFade=smoothstep(.045,.34,depth);
    float gravel=noise2(groundUV*vec2(5.0,7.0));
    float puddleField=noise2(groundUV*vec2(1.15,2.0)+vec2(2.4,-t*.008));
    vec3 ground=vec3(.004,.012,.015)*(0.78+.32*gravel*detailFade);
    ground+=vec3(.004,.010,.012)*(gravel-.42)*detailFade;
    float puddle=smoothstep(.54,.76,puddleField)*detailFade;
    float ripple=.5+.5*cos(z*8.5+wx*1.35+t*.32);
    float puddleSpec=smoothstep(.78,.985,ripple)*puddle;
    ground+=puddle*vec3(.035,.067,.078)*(.28+.72*ripple*ripple);
    ground+=puddleSpec*vec3(.082,.132,.148);

    float railDist=abs(abs(wx)-.79);
    float railBed=1.0-smoothstep(.052,.115,railDist);
    float railSide=1.0-smoothstep(.020,.043,railDist);
    float railTop=1.0-smoothstep(.007,.018,railDist);
    ground=mix(ground,vec3(.014,.025,.029),railBed*.78);
    ground=mix(ground,vec3(.080,.108,.116),railSide*.88);
    ground=mix(ground,vec3(.40,.48,.51),railTop);
    float railGrain=.5+.5*sin(z*13.0+wx*4.0);
    float railGlint=railTop*(.24+.76*railGrain)*(.55+.45*puddle)*(.38+.62*detailFade);
    ground+=vec3(.18,.25,.28)*railGlint;
    float tiePhase=fract(z*1.72);
    float sleeper=1.0-smoothstep(.082,.18,abs(tiePhase-.5));
    sleeper*=1.0-smoothstep(1.02,1.25,abs(wx));
    sleeper*=detailFade;
    ground=mix(ground,vec3(.025,.020,.018)*(1.0+.24*gravel),sleeper*.92);
    ground+=vec3(.024,.043,.049)*sleeper*puddle*(.25+.75*puddleSpec);
    float wetStreak=(1.0/(1.0+abs(wx)*.42))*puddle*smoothstep(.72,.985,sin(z*3.7+t*.18));
    ground+=vec3(.020,.043,.052)*wetStreak;
    if(uQuality>.75){
        float microGrain=noise2(groundUV*vec2(23.0,31.0));
        ground+=vec3(.008,.012,.013)*(microGrain-.5);
    }

    // The lamp line and its reflections converge toward the storm-lit horizon.
    vec3 scene=mix(sky,ground,groundMask);
    for(int i=0;i<6;i++){
        float k=float(i);
        float lampZ=1.22+k*1.62;
        float lampX=-1.12/lampZ;
        float lampBase=horizon-.35/lampZ;
        float lampTop=lampBase+.34/lampZ;
        float lampD=length(q-vec2(lampX,lampTop));
        float pulse=.95+.05*sin(t*1.08+k*1.8);
        float glow=1.0/(1.0+lampD*lampD*lampZ*lampZ*420.0);
        float core=1.0/(1.0+lampD*lampD*lampZ*lampZ*1900.0);core*=core;
        float reflection=(1.0/(1.0+abs(q.x-lampX)*(10.0+lampZ*1.8)))*(1.0/(1.0+abs(y-(lampBase-.30/lampZ))*4.6));
        float reflectionBreak=.35+.65*smoothstep(.42,.98,sin(z*5.2+k+t*.16));
        scene+=vec3(.145,.052,.012)*reflection*reflectionBreak*(.30+.70*puddle);
        scene+=vec3(.20,.072,.018)*glow*.38*pulse*(1.0-groundMask);
        scene+=vec3(.92,.36,.075)*core*.56*pulse*(1.0-groundMask);
        float pole=seg(q,vec2(lampX,lampBase),vec2(lampX,lampTop));
        float poleMask=1.0-smoothstep(.0025,.006,pole);
        scene=mix(scene,vec3(.018,.029,.031),poleMask);
    }

    // The near signal has a weathered housing, rain hood and luminous red lens.
    float signalX=mix(.43,.57,smoothstep(.68,1.55,aspect));
    float signalBase=horizon-.47;
    float signalTop=horizon+.235;
    float headY=signalTop+.035;
    float poleD=seg(q,vec2(signalX,signalBase),vec2(signalX,signalTop));
    float poleMask=1.0-smoothstep(.003,.008,poleD);
    scene=mix(scene,vec3(.012,.020,.025),poleMask);
    float headD=railBox(q-vec2(signalX,headY),vec2(.055,.084),.014);
    float headMask=1.0-smoothstep(.001,.009,headD);
    scene=mix(scene,vec3(.020,.031,.036),headMask);
    float bevel=1.0-smoothstep(.002,.008,abs(headD+.012));
    scene+=vec3(.025,.037,.040)*bevel*.35;
    float hood=1.0-smoothstep(.004,.012,seg(q,vec2(signalX-.057,headY+.068),vec2(signalX+.057,headY+.068)));
    scene=mix(scene,vec3(.052,.066,.068),hood*.72);
    float lensY=headY+.012;
    float lensD=length((q-vec2(signalX,lensY))*vec2(1.0,1.08));
    float lensRing=1.0-smoothstep(.031,.038,lensD);
    float lensGlow=1.0/(1.0+lensD*lensD*260.0);
    float lensCore=1.0/(1.0+lensD*lensD*900.0);lensCore*=lensCore;
    float signalPulse=.91+.09*sin(t*.88+.35);
    scene=mix(scene,vec3(.075,.008,.007),lensRing);
    scene+=vec3(.58,.018,.006)*lensGlow*signalPulse;
    scene+=vec3(1.20,.11,.018)*lensCore*signalPulse;
    float signalReflection=(1.0/(1.0+abs(q.x-signalX)*17.0))*(1.0/(1.0+abs(y-(horizon-.60))*4.2));
    scene+=vec3(.145,.012,.006)*signalReflection*(.30+.70*puddle);

    // Wind slants the rain; the foreground drops are fewer and longer.
    float farRain=railRain(q,.055,92.0,.48);
    float nearRain=railRain(q+vec2(.21,-.13),.102,47.0,.92);
    float rainMask=mix(.34,1.0,groundMask);
    scene+=vec3(.22,.32,.39)*(farRain*.18+nearRain*.30)*rainMask;
    if(uQuality>.75){
        float fineRain=railRain(q+vec2(-.29,.18),.025,138.0,1.24);
        scene+=vec3(.30,.40,.46)*fineRain*.10*rainMask;
    }
    float vignette=1.0-.19*smoothstep(.66,1.42,length(q*vec2(.92,.82)));
    scene*=vignette;
    color=vec4(tone(scene),1.0);
}
