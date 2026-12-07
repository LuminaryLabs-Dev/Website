// The cycloid's falling bead reaches the shared endpoint first.
const float BR_THETA=3.26864317;
const float BR_DROP=.88;
const float BR_RADIUS=.44178039;
const float BR_G=1.;
vec2 brPath(float q,int kind){
    if(kind==0)return mix(vec2(-.75,.52),vec2(.75,-.36),q);
    float a=BR_THETA*q;
    return vec2(-.75+BR_RADIUS*(a-sin(a)),.52-BR_RADIUS*(1.-cos(a)));
}
vec2 brTangent(float q,int kind){
    if(kind==0)return normalize(vec2(1.5,-.88));
    float a=BR_THETA*q;
    if(a<.015)return vec2(0.,-1.);
    return normalize(vec2(1.-cos(a),-sin(a)));
}
float brDistance(vec2 p,int kind){
    if(kind==0)return seg(p,vec2(-.75,.52),vec2(.75,-.36));
    float yDrop=clamp((.52-p.y)/BR_RADIUS,0.,1.-cos(BR_THETA));
    float theta=acos(clamp(1.-yDrop,-1.,1.));
    for(int i=0;i<2;i++){
        float a=theta;
        vec2 c=vec2(-.75+BR_RADIUS*(a-sin(a)),.52-BR_RADIUS*(1.-cos(a)));
        vec2 d1=BR_RADIUS*vec2(1.-cos(a),-sin(a));
        vec2 d2=BR_RADIUS*vec2(sin(a),-cos(a));
        vec2 delta=c-p;
        float denominator=dot(d1,d1)+dot(delta,d2);
        float stepSize=dot(delta,d1)/max(denominator,.0001);
        theta=clamp(theta-stepSize,0.,BR_THETA);
    }
    vec2 nearest=brPath(theta/BR_THETA,1);
    return min(length(p-nearest),min(length(p-vec2(-.75,.52)),length(p-vec2(.75,-.36))));
}
uint brDigitBits(int digit){
    if(digit==0)return 0x7b6fu;
    if(digit==1)return 0x2c97u;
    if(digit==2)return 0x73e7u;
    if(digit==3)return 0x73cfu;
    if(digit==4)return 0x5bc9u;
    if(digit==5)return 0x79cfu;
    if(digit==6)return 0x79efu;
    if(digit==7)return 0x7249u;
    if(digit==8)return 0x7befu;
    return 0x7bcfu;
}
float brGlyph(vec2 p,vec2 origin,int digit,vec2 size){
    vec2 q=(p-origin)/size;
    if(q.x<0.||q.x>=1.||q.y<0.||q.y>=1.)return 0.;
    ivec2 cell=ivec2(floor(q*vec2(3.,5.)));
    int bitIndex=(4-cell.y)*3+(2-cell.x);
    float on=float((brDigitBits(digit)>>uint(bitIndex))&1u);
    vec2 f=fract(q*vec2(3.,5.));
    float edge=max(abs(f.x-.5),abs(f.y-.5));
    return on*(1.-smoothstep(.34,.46,edge));
}
float brTime(vec2 p,vec2 origin,float value){
    int whole=int(floor(value));
    float fraction=value-float(whole);
    int tenths=int(floor(fraction*10.));
    int hundredths=int(floor(fraction*100.))-tenths*10;
    float d=max(brGlyph(p,origin,whole,vec2(.09,.17)),brGlyph(p,origin+vec2(.12,0.),tenths,vec2(.09,.17)));
    d=max(d,brGlyph(p,origin+vec2(.24,0.),hundredths,vec2(.09,.17)));
    float dotD=length(p-(origin+vec2(.105,.025)));
    return max(d,1.-smoothstep(.010,.020,dotD));
}
float brPercent(vec2 p,vec2 origin,int tens,int ones){
    float d=max(brGlyph(p,origin,tens,vec2(.055,.10)),brGlyph(p,origin+vec2(.075,0.),ones,vec2(.055,.10)));
    float slash=seg(p,origin+vec2(.165,.005),origin+vec2(.225,.105));
    float dotA=length(p-(origin+vec2(.174,.088)));
    float dotB=length(p-(origin+vec2(.216,.018)));
    d=max(d,1.-smoothstep(.006,.014,slash));
    d=max(d,1.-smoothstep(.007,.014,dotA));
    return max(d,1.-smoothstep(.007,.014,dotB));
}
float brRing(vec2 p,vec2 center,float radius){return abs(length(p-center)-radius);}
void mainImage(out vec4 color,in vec2 pixel){
    float aspect=uResolution.x/max(1.,uResolution.y);
    float portrait=1.-smoothstep(.72,.95,aspect);
    float wide=smoothstep(1.10,1.55,aspect);
    float zoomX=mix(1.,1.22,wide);
    float zoomY=mix(1.,1.24,portrait);
    vec2 raw=uvp(pixel);
    vec2 p=vec2(raw.x/zoomX,(raw.y-.12*portrait)/zoomY);
    float aa=2./min(uResolution.x,uResolution.y)/min(zoomX,zoomY);
    vec3 bg=mix(vec3(.006,.014,.024),vec3(.018,.038,.055),sat(.5+.5*p.y));
    float vignette=1.-smoothstep(.30,1.60,length(p*vec2(.66,.88)));
    bg*=.64+.36*vignette;
    vec2 gridCell=fract(p*8.);
    vec2 gridEdge=min(gridCell,1.-gridCell);
    float fineGrid=1.-smoothstep(.008,.026,min(gridEdge.x,gridEdge.y));
    vec2 majorCell=fract(p*2.);
    vec2 majorEdge=min(majorCell,1.-majorCell);
    float majorGrid=1.-smoothstep(.006,.018,min(majorEdge.x,majorEdge.y));
    bg+=vec3(.021,.047,.061)*fineGrid+vec3(.014,.030,.041)*majorGrid;
    float axisY=abs(p.y+.02);
    bg+=vec3(.045,.10,.12)*exp(-axisY*90.)*.16;
    float chordY=mix(.52,-.36,sat((p.x+.75)/1.5));
    bg+=vec3(.035,.024,.010)*exp(-abs(p.y-chordY)*45.)*.08;

    float lineLength=length(vec2(1.5,.88));
    float lineT=sqrt(2.*lineLength*lineLength/(BR_G*BR_DROP));
    float cycloidT=BR_THETA*sqrt(BR_RADIUS/BR_G);
    float cycleLength=lineT+3.15;
    float cycle=mod(uTime,cycleLength);
    float reset=smoothstep(lineT+2.05,cycleLength,cycle);
    float qLine=mix(pow(sat(cycle/lineT),2.),0.,reset);
    float qCycloid=mix(sat(cycle/cycloidT),0.,reset);
    vec3 trackColor[2];
    trackColor[0]=vec3(1.0,.56,.25);
    trackColor[1]=vec3(.20,.91,.78);
    for(int k=0;k<2;k++){
        float q=k==0?qLine:qCycloid;
        vec3 ink=trackColor[k];
        float d=brDistance(p,k);
        float body=1.-smoothstep(.022,.022+aa*1.5,d);
        float core=1.-smoothstep(.006,.006+aa*1.1,d);
        float edge=exp(-abs(d-.019)*105.);
        bg=mix(bg,ink*.16,body*.90);
        bg+=ink*exp(-d*23.)*.13;
        bg+=ink*edge*.11;
        bg=mix(bg,ink*.68,core*.78);

        vec2 marker=brPath(q,k);
        vec2 tangent=brTangent(q,k);
        float speed=sqrt(max(0.,2.*BR_G*(.52-marker.y)));
        float pulse=.82+.18*sin(uTime*3.0-float(k)*.65);
        for(int j=1;j<=3;j++){
            float tq=max(0.,q-float(j)*(.035+.010*speed));
            vec2 ghost=brPath(tq,k);
            float gd=length(p-ghost);
            bg+=ink*exp(-gd*48.)*(.13/float(j))*step(.04,q);
        }
        float md=length(p-marker);
        float radius=.018+.002*speed;
        bg+=ink*exp(-md*19.)*(.22+.05*speed)*pulse;
        bg+=ink*exp(-abs(md-radius)*125.)*.30;
        float ball=1.-smoothstep(radius,radius+aa*1.5,md);
        bg=mix(bg,mix(ink,vec3(.96,1.,1.),.60),ball);
        float nose=seg(p,marker,marker-tangent*(.052+.018*speed));
        bg+=ink*exp(-nose*100.)*.24;
    }

    vec2 start=vec2(-.75,.52),finish=vec2(.75,-.36);
    float startRing=brRing(p,start,.052);
    float finishRing=brRing(p,finish,.052);
    bg+=vec3(.50,.84,.90)*exp(-startRing*95.)*.20;
    bg+=vec3(.95,.70,.42)*exp(-finishRing*95.)*.18;
    bg+=vec3(.22,.72,.75)*exp(-length(p-start)*20.)*.08;
    bg+=vec3(.95,.50,.22)*exp(-length(p-finish)*20.)*.08;
    float startCross=min(seg(p,start+vec2(-.09,0.),start+vec2(.09,0.)),seg(p,start+vec2(0.,-.09),start+vec2(0.,.09)));
    float endCross=min(seg(p,finish+vec2(-.09,0.),finish+vec2(.09,0.)),seg(p,finish+vec2(0.,-.09),finish+vec2(0.,.09)));
    bg+=vec3(.28,.62,.72)*exp(-startCross*115.)*.22;
    bg+=vec3(.90,.58,.31)*exp(-endCross*115.)*.20;

    float gx=mix(.84,1.27,wide);
    float gravityLine=seg(p,vec2(gx,.52),vec2(gx,.13));
    float gravityHead=min(seg(p,vec2(gx,.13),vec2(gx-.055,.205)),seg(p,vec2(gx,.13),vec2(gx+.055,.205)));
    bg+=vec3(.36,.60,.72)*exp(-gravityLine*95.)*.34;
    bg+=vec3(.36,.60,.72)*exp(-gravityHead*95.)*.34;
    for(int i=0;i<5;i++){
        float y=.52-float(i)*.12;
        float tick=seg(p,vec2(gx-.022,y),vec2(gx+.022,y));
        bg+=vec3(.20,.42,.53)*exp(-tick*135.)*.22;
    }
    vec2 advOrigin=vec2(gx-.37,.27);
    int advantageRounded=int(floor(100.*(lineT-cycloidT)/lineT+.5));
    float advantage=brPercent(p,advOrigin,advantageRounded/10,advantageRounded%10);
    bg+=vec3(.22,.91,.78)*advantage*.86;
    float advRing=brRing(p,advOrigin+vec2(.11,.052),.145);
    bg+=vec3(.13,.53,.52)*exp(-advRing*90.)*.16;

    float panelY=mix(-.65,-1.06,portrait);
    panelY=mix(panelY,-.47,wide);
    for(int k=0;k<2;k++){
        float q=k==0?qLine:qCycloid;
        float y=panelY-float(k)*.14;
        vec3 ink=trackColor[k];
        float barEnd=mix(.10,.34,wide);
        float digitX=mix(.25,.50,wide);
        float rail=1.-smoothstep(.003,.003+aa,abs(p.y-y));
        float span=step(-.78,p.x)*step(p.x,barEnd);
        float fill=step(p.x,mix(-.75,barEnd,q));
        bg+=vec3(.11,.23,.30)*rail*span*.58;
        bg+=ink*rail*span*fill*.92;
        float tickPhase=fract((p.x+.75)/(barEnd+.75)*10.);
        float tickX=1.-smoothstep(.035,.11,min(tickPhase,1.-tickPhase));
        float tickY=1.-smoothstep(.002,.018,abs(p.y-y));
        bg+=vec3(.25,.46,.54)*tickX*tickY*span*.28;
        float cap=length(p-vec2(mix(-.75,barEnd,q),y));
        bg+=ink*exp(-cap*85.)*.22;
        float displayTime=k==0?lineT:cycloidT;
        float timeGlyph=brTime(p,vec2(digitX,y-.085),displayTime);
        bg+=ink*timeGlyph*.92;
        bg+=ink*exp(-length(p-vec2(digitX-.055,y))*80.)*.16;
    }
    float launchPulse=exp(-cycle*3.2);
    float finishPulse=exp(-abs(cycle-lineT)*4.2);
    bg+=vec3(.22,.80,.75)*exp(-length(p-start)*27.)*launchPulse*.20;
    bg+=vec3(.22,.80,.75)*exp(-length(p-finish)*26.)*finishPulse*.18;
    color=vec4(clamp(bg,0.,1.),1.);
}
