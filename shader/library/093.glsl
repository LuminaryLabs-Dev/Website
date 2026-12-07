// A revolving vinyl record with a copper label, etched grooves and a suspended tonearm.
float pgRing(float r,float center,float width,float aa){return 1.-smoothstep(width-aa,width+aa,abs(r-center));}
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
    float size=.80;
    vec2 center=vec2(-.065*min(1.,aspect),-.02);
    vec2 q=p-center;
    float r=length(q),a=atan(q.y,q.x);
    float aa=max(fwidth(r/size),.0007);
    float rho=r/size;
    float spin=uTime*3.4906585;
    vec2 radial=q/max(r,.0001);
    vec2 light2=normalize(vec2(-.48,.62));

    float vignette=1.-smoothstep(.45,2.1,length(p*vec2(.78,1.05)));
    float spot=exp(-dot((p-vec2(.25,.18))*vec2(.78,1.1),(p-vec2(.25,.18))*vec2(.78,1.1))*2.4);
    float grain=noise2(p*vec2(47.,61.))-.5;
    vec3 background=vec3(.010,.014,.021)+vec3(.034,.019,.012)*spot;
    background*=.72+.28*vignette;
    background+=grain*.0022;

    float platter=1.-smoothstep(1.055,1.055+aa,rho);
    float rim=pgRing(rho,1.025,.018,aa);
    float rimInner=pgRing(rho,1.002,.0035,aa);
    float rimLight=pow(max(dot(radial,light2),0.),10.)+.22*pow(max(dot(radial,-light2),0.),14.);
    vec3 metal=vec3(.025,.033,.043)+vec3(.22,.27,.32)*rimLight;
    metal+=vec3(.035,.046,.058)*rim;
    vec3 c=mix(background,metal,platter);

    float disc=1.-smoothstep(1.,1.+aa,rho);
    float grooveMask=smoothstep(.275,.292,rho)*(1.-smoothstep(.945,.965,rho));
    float localAngle=a-spin;
    float detailScale=clamp(min(uResolution.x,uResolution.y)/540.,.75,1.5);
    float grooveCount=mix(78.,104.,uQuality)*detailScale;
    float grooveCycles=(rho-.285)*grooveCount+.19*localAngle/(2.*PI);
    grooveCycles+=.018*sin(localAngle*4.+rho*11.)+.005*sin(localAngle*13.-rho*19.);
    float phase=2.*PI*grooveCycles;
    float phaseWidth=fwidth(phase);
    float aaGroove=max(0.,sin(.5*phaseWidth)/max(.5*phaseWidth,.001));
    float grooveWave=.5+.5*cos(phase)*aaGroove;
    float secondary=.5+.5*cos(phase*.5+1.7*sin(localAngle*2.));
    float height=.0028*cos(phase)+.00028*cos(phase*.5+localAngle*2.);
    vec3 normal=normalize(vec3(-dFdx(height)*15.,-dFdy(height)*15.,1.));
    vec3 viewDir=vec3(0.,0.,1.);
    vec3 lightDir=normalize(vec3(-.42,.56,.72));
    float roughness=mix(.25,.39,1.-grooveWave);
    vec3 base=mix(vec3(.0045,.007,.012),vec3(.020,.027,.038),grooveWave);
    base*=.93+.10*noise2(q*vec2(31.,43.));
    vec3 vinyl=brdf(base,.025,roughness,normal,viewDir,lightDir,vec3(3.2,3.6,4.2));
    vinyl+=base*.16;
    float grazing=pow(max(dot(radial,light2),0.),19.)+.16*pow(max(dot(radial,-light2),0.),22.);
    float sheen=.35+.65*grooveWave;
    vinyl+=vec3(.17,.24,.34)*grazing*sheen;
    float softboxCoord=dot(q/size,normalize(vec2(-.30,.95)))-.045;
    float softbox=exp(-pow(softboxCoord/.105,2.))*smoothstep(.29,.39,rho)*(1.-smoothstep(.91,.98,rho));
    float warmBounce=exp(-pow((dot(q/size,normalize(vec2(.86,.50)))-.20)/.18,2.))*smoothstep(.30,.42,rho);
    vinyl+=vec3(.12,.17,.24)*softbox+vec3(.045,.026,.012)*warmBounce;
    vinyl+=vec3(.014,.019,.028)*secondary*.18;
    vinyl+=vec3(.012,.016,.024)*(.5+.5*cos(localAngle*2.+rho*18.));
    c=mix(c,vinyl,disc*grooveMask);
    c=mix(c,vec3(.012,.017,.025)+vec3(.08,.11,.15)*rimLight,disc*(1.-grooveMask));
    c+=vec3(.16,.20,.25)*pgRing(rho,.965,.003,aa)*disc;
    c+=vec3(.08,.11,.15)*pgRing(rho,.285,.003,aa)*disc;
    c+=vec3(.025,.033,.045)*pgRing(rho,.982,.0014,aa)*disc;

    float labelMask=1.-smoothstep(.262,.262+aa,rho);
    vec2 labelPoint=rot(spin)*q;
    float labelAngle=atan(labelPoint.y,labelPoint.x);
    float labelGrain=noise2(labelPoint*vec2(49.,57.)+vec2(4.3,8.1));
    float labelGlow=.5+.5*cos(labelAngle*2.+.35*sin(labelAngle*5.));
    vec3 label=mix(vec3(.22,.047,.025),vec3(.63,.18,.064),smoothstep(.03,.245,rho));
    label*=.88+.12*labelGrain;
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
    float digits=min(pgDigit3(digitPoint-vec2(.023,0.)),pgDigit3(digitPoint+vec2(.023,0.)));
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
    c+=vec3(.34,.39,.43)*spindleLip;

    vec2 pivot=center+vec2(size*1.055,size*.94);
    vec2 tip=center+vec2(size*.405,size*.455);
    float armShadow=seg(p+vec2(size*.012,-size*.012),pivot,tip);
    float shadowMask=1.-smoothstep(size*.014,size*.032,armShadow);
    c=mix(c,c*.42,shadowMask*.62);
    float armDist=seg(p,pivot,tip);
    float armMask=1.-smoothstep(size*.010,size*.010+aa*size,armDist);
    float armHighlight=1.-smoothstep(size*.0025,size*.0025+aa*size,seg(p+vec2(size*.002,size*.002),pivot,tip));
    vec3 armColor=mix(vec3(.17,.20,.23),vec3(.72,.77,.81),armHighlight*.75);
    c=mix(c,armColor,armMask);

    vec2 back=pivot+normalize(pivot-tip)*size*.15;
    float counterStem=seg(p,pivot,back);
    c=mix(c,vec3(.22,.26,.29),1.-smoothstep(size*.020,size*.020+aa*size,counterStem));
    float counter=1.-smoothstep(size*.034,size*.034+aa*size,length(p-back));
    float counterRing=pgRing(length(p-back)/size,.032,.004,aa);
    c=mix(c,vec3(.25,.29,.32)+vec3(.20)*counterRing,counter);
    float pivotBase=1.-smoothstep(size*.073,size*.073+aa*size,length(p-pivot));
    float pivotRing=pgRing(length(p-pivot)/size,.061,.004,aa);
    c=mix(c,vec3(.11,.14,.17)+vec3(.30,.34,.37)*pivotRing,pivotBase);
    float pivotCap=1.-smoothstep(size*.027,size*.027+aa*size,length(p-pivot));
    c=mix(c,vec3(.48,.53,.57),pivotCap);

    vec2 armDir=normalize(tip-pivot);
    float armAngle=atan(armDir.y,armDir.x);
    vec2 head=rot(armAngle)*(p-tip);
    float headshell=max(abs(head.x)-size*.062,abs(head.y)-size*.025);
    float shellMask=1.-smoothstep(0.,aa*size,headshell);
    c=mix(c,vec3(.37,.41,.44),shellMask);
    float cartridge=max(abs(head.x+size*.025)-size*.032,abs(head.y)-size*.019);
    c=mix(c,vec3(.075,.088,.10),1.-smoothstep(0.,aa*size,cartridge));
    float needle=seg(p,tip+armDir*size*.035,tip+armDir*size*.082);
    c=mix(c,vec3(.80,.72,.56),1.-smoothstep(size*.0015,size*.0015+aa*size,needle));

    color=vec4(tone(c),1.);
}