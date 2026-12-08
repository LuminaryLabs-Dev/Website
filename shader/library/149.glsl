float cardBox(vec2 p,vec2 b,float r){vec2 q=abs(p)-b+r;return length(max(q,0.))+min(max(q.x,q.y),0.)-r;}
float edgeMask(float d,float scale){float w=max(2./max(1.,min(uResolution.x,uResolution.y))*scale,.001);return 1.-smoothstep(-w,w,d);}
float farRidge(float x){float a=max(0.,1.-abs(x+.62)*3.2);float b=max(0.,1.-abs(x-.10)*3.8);float c=max(0.,1.-abs(x-.58)*3.0);return -.035+max(max(a*.19,b*.23),c*.20)+.012*sin(x*17.);}
float middleRidge(float x){return -.245+.08*sin(x*3.1-1.1)+.032*sin(x*8.2+1.1);}
float nearRidge(float x){return -.49+.038*sin(x*4.3+.5);}
float farSlope(float x){return .012*17.*cos(x*17.);}
float middleSlope(float x){return .08*3.1*cos(x*3.1-1.1)+.032*8.2*cos(x*8.2+1.1);}
float fastStar(vec2 p){vec2 i=floor(p),f=fract(p)-.5;float h=h2(i);float d=dot(f,f);return step(.993,h)*(1.-smoothstep(.0005,.024,d));}
vec3 daySky(vec2 q,float t,float field){
    float h=sat(q.y*.5+.5);
    vec3 c=mix(vec3(.985,.69,.50),vec3(.22,.59,.76),smoothstep(.03,.96,h));
    vec2 cloudUV=q*vec2(2.8,4.2)+vec2(t*.006,-t*.002);
    float cloudNoise=noise2(cloudUV);
    float cirrus=.5+.5*sin(q.x*8.5+q.y*3.8+t*.018+cloudNoise*2.4);
    float cloud=smoothstep(.54,.76,cloudNoise+.075*cirrus)*smoothstep(-.12,.48,q.y)*(1.-smoothstep(.48,.82,q.y));
    c=mix(c,vec3(1.,.94,.84),cloud*.18);
    vec2 sunP=vec2(-.56,.43);
    float sunD=length(q-sunP);
    float halo=exp(-sunD*4.8);
    float sun=edgeMask(sunD-.108,1.2);
    c+=vec3(1.,.52,.24)*halo*.22;
    c=mix(c,vec3(1.,.91,.67),sun);
    float haze=1.-smoothstep(.0,.42,abs(q.y+.02));
    c=mix(c,vec3(.96,.69,.51),haze*.08);
    return c;
}
vec3 nightSky(vec2 q,float t,float field){
    float h=sat(q.y*.5+.5);
    vec3 c=mix(vec3(.14,.18,.40),vec3(.014,.024,.09),smoothstep(.02,.98,h));
    vec2 auroraUV=q*vec2(2.7,4.4)+vec2(t*.018,-t*.006);
    float auroraNoise=noise2(auroraUV);
    float aurora=smoothstep(.42,.72,field*.42+auroraNoise*.72);
    float curtain=exp(-pow((q.y-.24-.075*sin(q.x*4.1+t*.095))/.15,2.));
    float filament=.68+.32*sin(q.x*14.-q.y*3.5+t*.17);
    c+=vec3(.045,.34,.39)*aurora*curtain*filament*.54;
    float starA=fastStar(q*vec2(52.,40.));
    float starB=fastStar(q*vec2(91.,67.));
    float twinkle=.78+.22*sin(t*1.7+q.x*13.+q.y*9.);
    c+=vec3(.24,.32,.52)*(starA+starB*.55)*twinkle;
    vec2 moonP=vec2(.55,.43);
    float moonD=length(q-moonP);
    float moon=edgeMask(moonD-.085,1.2);
    float bite=1.-edgeMask(length(q-(moonP+vec2(.034,.012)))-.079,1.2);
    moon*=bite;
    float halo=exp(-moonD*4.0);
    c+=vec3(.34,.48,.80)*halo*.20;
    c=mix(c,vec3(.87,.92,.98),moon);
    return c;
}
vec3 postcardScene(vec2 q,float night,float t,float view){
    vec2 skyQ=q+vec2(view*.015,0.);
    float field=.5+.5*sin(q.x*3.4+q.y*2.3+t*.008);
    vec3 day=daySky(skyQ,t,field);
    vec3 dark=nightSky(skyQ,t,field);
    vec3 c=mix(day,dark,night);
    float twilight=1.-smoothstep(.12,.48,abs(night-.5));
    float horizonGlow=exp(-pow((q.y+.025)/.19,2.));
    c+=vec3(.15,.052,.024)*twilight*horizonGlow;
    float xFar=q.x+view*.036;
    float yFar=farRidge(xFar);
    float aa=max(2./max(1.,min(uResolution.x,uResolution.y))/.56,.0012);
    float farMask=1.-smoothstep(yFar-aa,yFar+aa,q.y);
    vec2 farN=normalize(vec2(-farSlope(xFar),1.));
    float farLight=.34+.66*max(0.,dot(farN,normalize(vec2(-.62,.79))));
    float snowLine=yFar-.078+.010*(field-.5);
    float snow=smoothstep(snowLine-.012,snowLine+.006,q.y)*farMask;
    vec3 farDay=mix(vec3(.31,.52,.58),vec3(.65,.77,.78),farLight);
    vec3 farNight=mix(vec3(.095,.15,.29),vec3(.21,.30,.46),farLight);
    vec3 farColor=mix(farDay,farNight,night);
    float facet=max(0.,dot(farN,normalize(vec2(.55,.84))));
    farColor+=mix(vec3(.05,.09,.10),vec3(.025,.05,.11),night)*facet*facet*.12;
    farColor=mix(farColor,mix(vec3(.94,.92,.84),vec3(.63,.72,.86),night),snow*.92);
    float fog=smoothstep(.11,.39,yFar)*.15;
    farColor=mix(farColor,c,fog);
    c=mix(c,farColor,farMask);
    float xMid=q.x+view*.060;
    float yMid=middleRidge(xMid);
    float midMask=1.-smoothstep(yMid-aa,yMid+aa,q.y);
    float midLight=.40+.60*max(0.,dot(normalize(vec2(-middleSlope(xMid),1.)),normalize(vec2(-.55,.83))));
    vec3 midDay=mix(vec3(.105,.30,.35),vec3(.23,.43,.45),midLight);
    vec3 midNight=mix(vec3(.04,.075,.16),vec3(.095,.16,.29),midLight);
    c=mix(c,mix(midDay,midNight,night),midMask);
    float treeCoord=(q.x+1.)*36.;
    float cell=fract(treeCoord)-.5;
    float index=floor(treeCoord);
    float treeSeed=h2(vec2(index,7.));
    float treeH=.045+.080*treeSeed;
    float treeShape=pow(max(0.,1.-abs(cell)*2.),.72);
    float treeTop=-.414+treeH*treeShape+.008*(h2(vec2(index,19.))-.5);
    float trees=1.-smoothstep(treeTop-aa,treeTop+aa,q.y);
    c=mix(c,mix(vec3(.035,.17,.18),vec3(.014,.036,.088),night),trees);
    float xNear=q.x+view*.084;
    float yNear=nearRidge(xNear);
    float nearMask=1.-smoothstep(yNear-aa,yNear+aa,q.y);
    c=mix(c,mix(vec3(.028,.13,.15),vec3(.012,.03,.077),night),nearMask);
    float lakeMask=1.-smoothstep(-.62,-.47,q.y);
    vec3 lakeDay=mix(vec3(.055,.27,.36),vec3(.13,.40,.48),sat((q.y+.62)*2.));
    vec3 lakeNight=mix(vec3(.015,.045,.12),vec3(.042,.10,.20),sat((q.y+.62)*2.));
    float wave=cos((q.y+.59)*126.+q.x*5.+field*2.+t*.43);
    float ripple=smoothstep(.78,.97,wave)*(.24+.76*(.5+.5*cos(q.x*13.+q.y*4.)));
    float reflectionX=mix(-.56,.55,night);
    float reflection=(1.-smoothstep(0.,.22,abs(q.x-reflectionX)))*(1.-smoothstep(0.,.24,abs(q.y+.70)));
    float reflectedLight=reflection*(.16+.84*(.5+.5*cos((q.y+.72)*80.+t*.35)));
    float shimmer=exp(-abs(q.x-reflectionX)*25.)*(.5+.5*cos((q.y+.70)*142.+t*.8));
    vec3 lake=mix(lakeDay,lakeNight,night);
    lake+=mix(vec3(.22,.40,.45),vec3(.17,.29,.47),night)*ripple*.14;
    lake+=mix(vec3(.90,.63,.39),vec3(.56,.70,.91),night)*reflectedLight*.22;
    lake+=mix(vec3(.28,.47,.49),vec3(.22,.36,.58),night)*shimmer*.045;
    c=mix(c,lake,lakeMask);
    c*=1.-.13*dot(q*vec2(.75,.72),q*vec2(.75,.72));
    return c;
}
void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=rot(.006)*uvp(pixel);
    float outerD=cardBox(p,vec2(.96,.72),.045);
    float cardMask=edgeMask(outerD,1.3);
    float shadowD=max(outerD,0.);
    float shadow=exp(-shadowD*17.)*(1.-smoothstep(0.,.23,shadowD));
    vec3 backdrop=mix(vec3(.014,.020,.034),vec3(.004,.007,.014),shadow*.72);
    float backdropGlow=exp(-dot(p*vec2(.72,1.05),p*vec2(.72,1.05))*1.8);
    backdrop+=vec3(.012,.015,.019)*backdropGlow;
    vec3 paper=vec3(.88,.83,.72);
    float grain=noise2(p*vec2(185.,235.))-.5;
    float fiber=sin(p.y*365.+sin(p.x*53.)*2.1);
    paper+=vec3(1.,.84,.60)*(grain*.018+fiber*.0018);
    paper*=1.-.035*dot(p*vec2(.72,.86),p*vec2(.72,.86));
    vec3 c=mix(backdrop,paper,cardMask);
    float topBevel=exp(-pow((outerD+.010)/.010,2.));
    float lowerBevel=exp(-pow((outerD+.042)/.012,2.));
    c+=vec3(.16,.13,.08)*topBevel*.085*cardMask;
    c-=vec3(.11,.095,.065)*lowerBevel*.055*cardMask;
    float innerKeyline=1.-smoothstep(.001,.003,abs(outerD+.032));
    c=mix(c,vec3(.70,.59,.42),innerKeyline*.14*cardMask);
    vec2 q=p/vec2(.86,.56);
    float artD=cardBox(p,vec2(.86,.56),.018);
    float artMask=edgeMask(artD,1.2);
    float phase=.5-.5*cos(uTime*.34);
    float night=smoothstep(.35,.65,phase);
    float viewAngle=sin(uTime*.34)*.58;
    float lenticule=(q.x*.5+.5)*42.;
    float ribPhase=fract(lenticule);
    float ribAngle=6.2831853*ribPhase;
    float ribSlope=sin(ribAngle);
    float ribCurve=cos(ribAngle);
    vec2 lensNormal=normalize(vec2(-.105*ribSlope,1.));
    vec2 tangent=vec2(lensNormal.y,-lensNormal.x);
    vec2 incident=normalize(vec2(viewAngle*.62,-1.));
    float sinIncident=clamp(dot(incident,tangent),-.90,.90);
    float sinTransmitted=clamp(sinIncident/1.49,-.90,.90);
    float cosIncident=sqrt(max(.06,1.-sinIncident*sinIncident));
    float cosTransmitted=sqrt(max(.06,1.-sinTransmitted*sinTransmitted));
    float lateral=.042*(sinTransmitted/cosTransmitted-sinIncident/cosIncident);
    float viewStrip=mod(floor(lenticule),2.)*2.-1.;
    float viewVisibility=smoothstep(.035,.26,abs(viewAngle));
    float interlaceView=viewStrip*.010*viewVisibility;
    vec2 lensQ=q+tangent*lateral+vec2(interlaceView+viewAngle*.008,0.);
    vec3 scene=postcardScene(lensQ,night,uTime,viewAngle+interlaceView*1.2);
    float inkGrain=noise2(lensQ*vec2(145.,112.))-.5;
    scene+=vec3(.12,.085,.052)*inkGrain*.012;
    float ribShade=.987+.013*(.5+.5*ribCurve);
    float groove=pow(max(0.,-ribCurve),3.);
    vec2 lightDir=normalize(vec2(-.54+viewAngle*.42,.84));
    float specBase=max(0.,dot(lensNormal,lightDir));
    float lensSpec=pow(specBase,9.)*.24+pow(specBase,34.)*.76;
    vec2 viewDir=normalize(vec2(-viewAngle,1.));
    float cosView=sat(dot(lensNormal,viewDir));
    float fresnelOptic=.0389+.9611*pow(1.-cosView,5.);
    float sweep=(1.-smoothstep(.015,.30,abs(q.x-viewAngle*.36)))*smoothstep(-.9,.0,q.y)*.065;
    float film=.5+.5*cos(ribAngle*1.55+viewAngle*2.6+q.y*.48);
    scene*=ribShade-groove*.009;
    scene+=vec3(.24,.33,.45)*lensSpec*.15;
    float glossLine=exp(-pow((q.x-(viewAngle*.34+sin(uTime*.17)*.12))/.022,2.))*smoothstep(-.88,.06,q.y);
    scene+=vec3(.34,.46,.58)*glossLine*.035;
    scene+=vec3(.055,.11,.17)*fresnelOptic*.060;
    scene+=vec3(.25,.39,.50)*sweep;
    scene+=vec3(.10,.045,.025)*(film-.5)*.012;
    c=mix(c,scene,artMask);
    float frameLine=1.-smoothstep(.001,.004,abs(artD+.014));
    c=mix(c,vec3(.48,.37,.25),frameLine*.48*cardMask);
    float innerEmboss=1.-smoothstep(.001,.004,abs(outerD+.024));
    c=mix(c,vec3(.96,.91,.80),innerEmboss*.26*cardMask);
    if(abs(p.x-.73)<.13&&abs(p.y-.635)<.08){
        vec2 stampP=p-vec2(.73,.635);
        float stampD=cardBox(stampP,vec2(.105,.055),.006);
        float stampFill=1.-smoothstep(-.001,.002,stampD);
        c=mix(c,vec3(.92,.86,.74),stampFill*.52*cardMask);
        float stampBorder=edgeMask(abs(stampD+.004)-.0015,1.1);
        c=mix(c,vec3(.57,.39,.27),stampBorder*.66*cardMask);
        float perforation=0.;
        for(int i=0;i<6;i++){
            float x=mix(-.094,.094,float(i)/5.);
            perforation=max(perforation,1.-smoothstep(.001,.003,length(stampP-vec2(x,.052))));
            perforation=max(perforation,1.-smoothstep(.001,.003,length(stampP-vec2(x,-.052))));
        }
        for(int i=0;i<3;i++){
            float y=mix(-.025,.025,float(i)/2.);
            perforation=max(perforation,1.-smoothstep(.001,.003,length(stampP-vec2(.102,y))));
            perforation=max(perforation,1.-smoothstep(.001,.003,length(stampP-vec2(-.102,y))));
        }
        c=mix(c,vec3(.72,.62,.47),perforation*.58*cardMask);
        vec2 stampQ=stampP/vec2(.092,.041);
        float sm1=.015+.19*(1.-abs(stampQ.x+.39)*1.65);
        float sm2=.035+.25*(1.-abs(stampQ.x-.22)*1.75);
        float sm=max(sm1,sm2);
        float smMask=(1.-smoothstep(sm-.015,sm+.015,stampQ.y))*step(abs(stampQ.x),.84)*step(abs(stampQ.y),.80);
        c=mix(c,vec3(.43,.34,.25),smMask*.62*cardMask);
        float stampSun=1.-smoothstep(.004,.007,abs(length(stampQ-vec2(-.60,.40))-.12));
        c=mix(c,vec3(.49,.37,.24),stampSun*.34*cardMask);
    }
    float captionRule=1.-smoothstep(.0015,.0035,abs(p.y+.635));
    float captionFade=(1.-smoothstep(.43,.58,abs(p.x-.02)))*step(abs(p.x),.47);
    c=mix(c,vec3(.66,.55,.39),captionRule*captionFade*.28*cardMask);
    vec2 sealP=p-vec2(.48,-.635);
    float sealR=length(sealP);
    float sealOuter=1.-smoothstep(.0015,.003,abs(sealR-.040));
    float sealInner=1.-smoothstep(.0015,.003,abs(sealR-.030));
    float sealStar=1.-smoothstep(.003,.006,abs(length(sealP-vec2(0.,.001))-.010));
    c=mix(c,vec3(.59,.46,.30),(sealOuter*.38+sealInner*.22+sealStar*.18)*cardMask);
    vec2 postP=p-vec2(-.72,-.635);
    float postR=length(postP);
    if(postR<.10){
        float postRing=edgeMask(abs(postR-.054)-.001,1.0);
        float postRing2=edgeMask(abs(postR-.075)-.001,1.0);
        float postSlash=(1.-smoothstep(.002,.005,abs(postP.y-postP.x*.35)))*(1.-smoothstep(.062,.092,postR));
        float postSlash2=(1.-smoothstep(.002,.005,abs(postP.y+postP.x*.28-.018)))*(1.-smoothstep(.062,.092,postR));
        float postSlash3=(1.-smoothstep(.002,.005,abs(postP.y-postP.x*.28+.024)))*(1.-smoothstep(.062,.092,postR));
        c=mix(c,vec3(.55,.43,.31),(postRing*.45+postRing2*.20+postSlash*.13+postSlash2*.10+postSlash3*.08)*cardMask);
    }
    color=vec4(clamp(c,0.,1.),1.);
}