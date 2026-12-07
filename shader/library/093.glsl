// A revolving vinyl record with a copper label, etched grooves and a suspended tonearm.
float pgRing(float r,float center,float width,float aa){return 1.-smoothstep(width-aa,width+aa,abs(r-center));}
float pgSq(float x){return x*x;}
float pgDigit3(vec2 p){
    float d=seg(p,vec2(-.014,.021),vec2(.014,.021));
    d=min(d,seg(p,vec2(-.014,0.),vec2(.014,0.)));
    d=min(d,seg(p,vec2(-.014,-.021),vec2(.014,-.021)));
    d=min(d,seg(p,vec2(.014,.021),vec2(.014,0.)));
    d=min(d,seg(p,vec2(.014,0.),vec2(.014,-.021)));
    return 1.-smoothstep(.0035,.0075,d);
}
void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=uvp(pixel);
    float aspect=uResolution.x/uResolution.y;
    float size=mix(.700,.755,smoothstep(1.,1.34,aspect));
    vec2 center=vec2(mix(-.065,-.09,smoothstep(1.,1.34,aspect)),-.015);
    vec2 q=p-center;
    float r=length(q),a=atan(q.y,q.x+(r<.00001?.00001:0.));
    float aa=max(fwidth(r/size),.0007);
    float rho=r/size;
    float spin=2.*PI*fract(uTime/1.8);
    vec2 radial=q/max(r,.0001);
    vec2 light2=normalize(vec2(-.48,.62));

    float vignette=1.-smoothstep(.45,2.1,length(p*vec2(.78,1.05)));
    float spot=exp(-dot((p-vec2(.25,.18))*vec2(.78,1.1),(p-vec2(.25,.18))*vec2(.78,1.1))*2.4);
    float grain=noise2(p*vec2(47.,61.))-.5;
    vec3 background=vec3(.010,.014,.021)+vec3(.034,.019,.012)*spot;
    background*=.72+.28*vignette;
    background+=grain*.0022;

    // Low-profile, softly bevelled turntable chassis. Rounded box SDF.
    vec2 deck=p-center-vec2(size*.095,0.);
    vec2 box=abs(deck)-vec2(size*1.34,size*1.21)+.10;
    float chassis=length(max(box,0.))+min(max(box.x,box.y),0.)-.10;
    float deckAA=2./min(uResolution.x,uResolution.y);
    float deckMask=1.-smoothstep(-deckAA,deckAA,chassis);
    float shadow=1.-smoothstep(0.,.105,chassis+.012-deck.y*.018);
    background*=1.-.55*shadow;
    float brushed=(noise2(deck*vec2(3.,220.))-.5)*(1.-smoothstep(.004,.014,deckAA));
    vec3 deckColor=vec3(.024,.027,.031)+vec3(.015,.011,.008)*spot;
    deckColor+=vec3(.007,.008,.009)*brushed;
    deckColor+=vec3(.045,.040,.034)*exp(-pgSq((chassis+.012)/.008));
    deckColor*=.88+.12*smoothstep(-size,size,deck.y);
    background=mix(background,deckColor,deckMask);
    // platter contact shadow and machined outer lip
    background*=1.-.72*(1.-smoothstep(1.045,1.15,length(q+vec2(.018,-.018))/size));
    float platter=1.-smoothstep(1.055,1.055+aa,rho);
    float rim=pgRing(rho,1.025,.018,aa);
    float rimInner=pgRing(rho,1.002,.0035,aa);
    float rimLight=pow(max(dot(radial,light2),0.),10.)+.22*pow(max(dot(radial,-light2),0.),14.);
    vec3 metal=vec3(.018,.023,.030)+vec3(.26,.29,.32)*rimLight;
    metal+=vec3(.045,.052,.06)*rim;
    metal+=vec3(.22,.25,.28)*pgRing(rho,1.042,.003,aa)*(.22+.78*rimLight);
    metal+=vec3(.10,.12,.15)*pgRing(rho,1.013,.002,aa);
    float knurl=.5+.5*cos(a*180.);
    metal+=vec3(.045,.048,.050)*pgRing(rho,1.025,.009,aa)*mix(.5,knurl,1.-smoothstep(.007,.021,aa/max(rho,.2)));
    vec3 c=mix(background,metal,platter);

    float disc=1.-smoothstep(1.,1.+aa,rho);
    float grooveMask=smoothstep(.275,.292,rho)*(1.-smoothstep(.945,.965,rho));
    float localAngle=a-spin;
    // Integer winding gives a continuous spiral across the polar branch cut.
    float grooveCount=112.;
    float band=.5+.5*cos(2.*PI*(rho-.285)*7.);
    float wobble=.10*sin(localAngle*5.+rho*43.)+mix(.015,.045,uQuality)*sin(localAngle*11.-rho*71.);
    float phase=2.*PI*(rho-.285)*grooveCount+localAngle+wobble;
    float phaseWidth=2.*PI*grooveCount*aa+aa/max(rho,.25);
    float pgFilter=max(0.,sin(min(.5*phaseWidth,PI))/max(.5*phaseWidth,.001));
    float wave=.5+.5*cos(phase)*pgFilter;
    float slope=-.33*sin(phase)*pgFilter;
    vec3 normal=normalize(vec3(-slope*radial,1.));
    vec3 lightDir=normalize(vec3(-.42,.56,.72));
    vec3 base=mix(vec3(.003,.005,.008),vec3(.012,.018,.026),wave);
    vec3 vinyl=base*.65+brdf(base,.02,.32,normal,vec3(0.,0.,1.),lightDir,vec3(2.1,2.5,3.));
    // Radial microfacet lobes: broad cool softbox and narrow warm bounce.
    float lobe=pow(abs(dot(radial,normalize(vec2(-.86,.51)))),20.);
    float wide=pow(abs(dot(radial,normalize(vec2(-.86,.51)))),5.);
    float warm=pow(max(dot(radial,normalize(vec2(.38,.92))),0.),22.);
    float modulation=(.72+.28*band)*(.75+.25*wave);
    vinyl+=vec3(.19,.27,.38)*lobe*modulation;
    vinyl+=vec3(.018,.028,.044)*wide+vec3(.11,.058,.024)*warm*modulation;
    float track=pow(clamp(.5+.5*cos(2.*PI*(rho-.285)*7.),0.,1.),18.);
    vinyl*=1.-.32*track;
    vinyl+=vec3(.016,.023,.032)*track*wide;
    float grain2=noise2(rot(-spin)*(q/size)*vec2(86.,102.));
    vinyl*=.95+.10*grain2;
    c=mix(c,vinyl,disc*grooveMask);
    c=mix(c,vec3(.012,.017,.025)+vec3(.08,.11,.15)*rimLight,disc*(1.-grooveMask));
    c+=vec3(.16,.20,.25)*pgRing(rho,.965,.003,aa)*disc;
    c+=vec3(.08,.11,.15)*pgRing(rho,.285,.003,aa)*disc;
    c+=vec3(.025,.033,.045)*pgRing(rho,.982,.0014,aa)*disc;

    float labelMask=1.-smoothstep(.262,.262+aa,rho);
    vec2 labelPoint=rot(-spin)*q;
    float labelAngle=atan(labelPoint.y,labelPoint.x+(r<.00001?.00001:0.));
    float labelGrain=noise2(labelPoint*vec2(49.,57.)+vec2(4.3,8.1));
    float labelGlow=.5+.5*cos(labelAngle*2.+.35*sin(labelAngle*5.));
    vec3 label=mix(vec3(.10,.018,.011),vec3(.48,.115,.038),smoothstep(.03,.245,rho));
    label*=.88+.12*labelGrain;
    // Gilt ink rosette within the printed outer border.
    float petal=.132+.018*cos(12.*labelAngle);
    float rosette=pgRing(rho,petal,.0015,aa)*smoothstep(.107,.115,rho);
    label+=vec3(.42,.22,.075)*rosette*.75;
    label+=vec3(.065,.032,.012)*(.5+.5*cos(48.*labelAngle))*pgRing(rho,.244,.006,aa);
    label+=vec3(.07,.025,.009)*labelGlow;
    float labelRingA=pgRing(rho,.238,.0018,aa);
    float labelRingB=pgRing(rho,.204,.0015,aa);
    float labelRingC=pgRing(rho,.112,.0012,aa);
    float tickCell=fract((labelAngle+PI)/(2.*PI)*56.);
    float ticks=(1.-smoothstep(.08,.17,abs(tickCell-.5)))*smoothstep(.218,.222,rho)*(1.-smoothstep(.231,.235,rho));
    float printBand=smoothstep(.151,.155,rho)*(1.-smoothstep(.177,.181,rho));
    float printCell=fract((labelAngle+PI)/(2.*PI)*36.);
    float printMarks=(1.-smoothstep(.20,.31,abs(printCell-.5)))*printBand;
    vec2 digitPoint=labelPoint/size-vec2(0.,.096);
    float digits=max(pgDigit3(digitPoint-vec2(.023,0.)),pgDigit3(digitPoint+vec2(.023,0.)));
    float titleLine=1.-smoothstep(.0025,.006,seg(labelPoint/size,vec2(-.072,.055),vec2(.072,.055)));
    float subLine=1.-smoothstep(.0025,.006,seg(labelPoint/size,vec2(-.052,-.035),vec2(.052,-.035)));
    float markerAngle=abs(atan(sin(labelAngle-.52),cos(labelAngle-.52)));
    float labelMarker=(1.-smoothstep(.018,.032,markerAngle))*smoothstep(.145,.149,rho)*(1.-smoothstep(.185,.189,rho));
    vec2 dotPoint=labelPoint/size-vec2(.195*cos(1.8),.195*sin(1.8));
    float labelDot=1.-smoothstep(.006,.010,length(dotPoint));
    label+=vec3(.78,.49,.25)*(labelRingA*.9+labelRingB*.7+labelRingC*.5+ticks*.85+printMarks*.25+digits*.95+titleLine*.42+subLine*.28);
    label+=vec3(.98,.79,.45)*(labelMarker*.95+labelDot*.8);
    c=mix(c,label,labelMask);

    float spindle=1.-smoothstep(.022,.022+aa,rho);
    float spindleLip=pgRing(rho,.028,.0025,aa);
    c=mix(c,vec3(.008,.010,.014),spindle);
    c+=vec3(.48,.49,.47)*spindleLip;

    vec2 pivot=center+vec2(size*1.055,size*.94);
    // Fixed arm length; small cyclic tracking deviation from record eccentricity.
    vec2 resting=center+vec2(size*.405,size*.455);
    float tracking=.009*sin(spin)+.004*sin(2.*spin+.5);
    vec2 tip=pivot+rot(tracking)*(resting-pivot);
    float armShadow=seg(p+vec2(size*.012,-size*.012),pivot,tip);
    float shadowMask=1.-smoothstep(size*.014,size*.032,armShadow);
    c=mix(c,c*.42,shadowMask*.62);
    float armDist=seg(p,pivot,tip);
    float armMask=1.-smoothstep(size*.012,size*.012+aa*size,armDist);
    float armHighlight=1.-smoothstep(size*.0025,size*.0025+aa*size,seg(p+vec2(size*.002,size*.002),pivot,tip));
    float cylinder=clamp(armDist/(size*.012),0.,1.);
    vec2 armAxis=normalize(tip-pivot);
    float armSide=dot(p-pivot,vec2(-armAxis.y,armAxis.x))/(size*.012);
    float reflection=exp(-pgSq((armSide+.36)/.31));
    vec3 armColor=vec3(.075,.084,.093)+vec3(.62,.65,.67)*reflection+vec3(.15,.12,.08)*pow(cylinder,5.);
    c=mix(c,armColor,armMask);

    vec2 back=pivot+normalize(pivot-tip)*size*.15;
    float counterStem=seg(p,pivot,back);
    c=mix(c,vec3(.22,.26,.29),1.-smoothstep(size*.020,size*.020+aa*size,counterStem));
    float counter=1.-smoothstep(size*.034,size*.034+aa*size,length(p-back));
    float counterRing=pgRing(length(p-back)/size,.032,.004,aa);
    c=mix(c,vec3(.25,.29,.32)+vec3(.20)*counterRing,counter);
    float pivotBase=1.-smoothstep(size*.073,size*.073+aa*size,length(p-pivot));
    float pivotRing=pgRing(length(p-pivot)/size,.061,.004,aa);
    c=mix(c,vec3(.055,.064,.072)+vec3(.47,.49,.50)*pivotRing,pivotBase);
    float pivotCap=1.-smoothstep(size*.027,size*.027+aa*size,length(p-pivot));
    c=mix(c,vec3(.32,.36,.40)+vec3(.18)*pgRing(length(p-pivot)/size,.018,.002,aa),pivotCap);

    vec2 armDir=normalize(tip-pivot);
    float armAngle=atan(armDir.y,armDir.x);
    vec2 head=rot(-armAngle)*(p-tip);
    float headshell=max(abs(head.x)-size*.062,abs(head.y)-size*.025);
    float shellMask=1.-smoothstep(0.,aa*size,headshell);
    vec3 shellColor=mix(vec3(.095,.11,.13),vec3(.34,.39,.43),1.-smoothstep(.007,.025,abs(head.y)/size));
    c=mix(c,shellColor,shellMask);
    float screw=length(head/size-vec2(-.038,0.));
    c+=vec3(.23,.25,.27)*(1.-smoothstep(.006,.009,screw))*shellMask;
    float cartridge=max(abs(head.x-size*.025)-size*.032,abs(head.y)-size*.019);
    c=mix(c,vec3(.075,.088,.10),1.-smoothstep(0.,aa*size,cartridge));
    float needle=seg(p,tip+armDir*size*.035,tip+armDir*size*.082);
    c=mix(c,vec3(.80,.72,.56),1.-smoothstep(size*.002,size*.002+aa*size,needle));

    // Small power indicator and recessed control, deliberately quiet.
    vec2 power=center+size*vec2(1.09,-.89);
    float pr=length(p-power)/size;
    float button=1.-smoothstep(.075,.075+aa,pr);
    c=mix(c,vec3(.013,.018,.022)+vec3(.18,.19,.19)*pgRing(pr,.064,.004,aa),button);
    c+=vec3(.45,.12,.025)*(1.-smoothstep(.010,.010+aa,pr));
    // Warm reflected light remains restrained, not an emitted glow.
    c=max(c,vec3(0.));
    color=vec4(tone(c),1.);
}