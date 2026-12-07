// Iridescent facets carry a slow tide through recursive glass.
vec3 tideglassPalette(float x){return .5+.5*cos(6.28318*(x+vec3(.015,.345,.675)));}
void mainImage(out vec4 color,in vec2 px){
    float t=uTime;
    vec2 p=uvp(px);
    p=rot(.028*sin(t*.17))*p;
    p*=1.045+.014*sin(t*.24);
    float current=sin(p.y*4.0-t*.34+sin(p.x*2.6+t*.12)*.52);
    p+=vec2(.009*sin(p.y*3.0-t*.24),.011*current);
    float by=(p.y+.70)/1.48;
    vec3 b=vec3(by,(1.-by)*.5+p.x/1.70,(1.-by)*.5-p.x/1.70);
    float outer=min(b.x,min(b.y,b.z));
    float outerAA=max(fwidth(outer),.00032);
    float radius=length(p);
    float flow=sin(p.x*2.2+p.y*1.5-t*.21);
    float seaWave=sin(radius*16.5-t*.38+flow*.42);
    float seaCaustic=smoothstep(.79,.99,.5+.5*seaWave);
    float grain=.5+.5*sin(p.x*11.+sin(p.y*8.-t*.12)*1.7);
    vec3 bg=mix(vec3(.005,.014,.031),vec3(.018,.083,.12),exp(-radius*1.05));
    bg+=vec3(.014,.060,.082)*seaCaustic*.20;
    bg+=vec3(.010,.028,.040)*(grain-.5)*.35;
    float tideLace=smoothstep(.78,.99,.5+.5*sin(p.x*6.+sin(p.y*4.-t*.2)*1.3+t*.16));
    bg+=vec3(.012,.038,.052)*tideLace*.20;
    float outerLine=exp(-abs(outer)/(outerAA*2.1+.00024));
    bg+=vec3(.24,.56,.62)*outerLine*.18;
    if(outer < -outerAA*1.2){color=vec4(tone(bg),1.);return;}
    vec3 q=max(b,0.);
    float invScale=1.;
    float depth=0.;
    float cavity=0.;
    float edgeDist=0.;
    vec2 holeLocal=vec2(0.);
    float detailLevel=uQuality>.5?6.:5.;
    for(int i=0;i<7;i++){
        if(float(i)>=detailLevel)break;
        float m=max(q.x,max(q.y,q.z));
        if(m<.5){
            cavity=1.;
            depth=float(i+1);
            edgeDist=(.5-m)/invScale;
            holeLocal=vec2(q.y-q.z,(q.x-.5*(q.y+q.z))*1.1547);
            break;
        }
        q*=2.;
        if(q.x>=1.)q.x-=1.;
        else if(q.y>=1.)q.y-=1.;
        else q.z-=1.;
        invScale*=2.;
    }
    if(cavity<.5){depth=detailLevel;edgeDist=min(q.x,min(q.y,q.z))/invScale;}
    edgeDist=max(edgeDist,0.);
    float edgeAA=max(fwidth(edgeDist),.00024);
    float bevel=1.-smoothstep(edgeAA*.48,edgeAA*5.8,edgeDist);
    float edgeLight=exp(-edgeDist/(edgeAA*2.8+.00034));
    float faceWave=sin((q.x-q.y)*11.+(q.y-q.z)*8.+t*.18);
    float height=.062*bevel+.019*faceWave+.012*current+.006*(grain-.5);
    vec2 slope=vec2(dFdx(height),dFdy(height));
    vec2 rimSlope=vec2(dFdx(bevel),dFdy(bevel));
    vec3 N=normalize(vec3(-slope*38.-rimSlope*4.6,1.));
    vec3 V=normalize(vec3(.34,.20,.92));
    float nv=sat(dot(N,V));
    vec3 F=fresnel(nv,vec3(.045,.05,.06));
    float filmPhase=.075*depth+.22*faceWave+.23*N.x-.17*N.y+p.x*.24+p.y*.18+t*.045;
    vec3 film=tideglassPalette(filmPhase);
    vec2 bend=N.xy*(.035+.012*sin(t*.2+p.y*3.));
    vec2 refractedUV=p+bend;
    float refrPhase=refractedUV.x*5.2+refractedUV.y*4.1-t*.24+sin(refractedUV.y*3.2+t*.13)*.35;
    vec3 dispersion=.5+.5*cos(refrPhase+vec3(.10,1.05,2.0));
    vec3 refracted=vec3(.018,.060,.095)+dispersion*vec3(.075,.22,.27);
    vec3 reflected=mix(vec3(.08,.32,.45),vec3(.92,.98,.91),.28+.72*film);
    float facetTint=.62+.20*faceWave+.15*current+.10*(grain-.5);
    vec3 glass=refracted*(.74+.26*facetTint)+film*(.34+.25*bevel)+reflected*(.14+1.28*F);
    float spec=pow(max(dot(N,normalize(vec3(-.50,.72,.48))),0.),30.);
    float broadSpec=pow(max(dot(N,normalize(vec3(.62,.20,.76))),0.),9.);
    float causticLine=smoothstep(.78,.995,.5+.5*sin(refrPhase*2.4+faceWave*1.3));
    vec3 spectralRim=tideglassPalette(filmPhase+edgeLight*.16);
    glass+=vec3(.78,.91,.86)*spec*.42;
    glass+=vec3(.82,.43,.18)*spec*.11;
    glass+=vec3(.16,.56,.68)*broadSpec*.12;
    glass+=vec3(.22,.68,.74)*causticLine*.16;
    glass+=spectralRim*edgeLight*.72;
    glass+=film*.12;
    glass+=vec3(.30,.74,.80)*edgeLight*.44;
    glass+=vec3(.42,.58,.30)*bevel*.16;
    float holeRadius=length(holeLocal*vec2(1.,.88));
    float holeWarp=sin(holeLocal.x*7.+t*.25+sin(holeLocal.y*4.-t*.18));
    float holeWave=sin(holeRadius*34.-t*.62+depth*.5+flow*.5+holeWarp*.25);
    float holeCaustic=smoothstep(.73,.99,.5+.5*holeWave);
    vec3 hole=bg+vec3(.025,.11,.17)*holeCaustic*(.30+.07*depth);
    hole+=vec3(.012,.040,.060)*sin(holeLocal.x*9.+t*.13)*sin(holeLocal.y*8.-t*.11);
    float inside=smoothstep(-outerAA,outerAA,outer);
    vec3 c=mix(bg,hole,inside*cavity);
    c=mix(c,glass,inside*(1.-cavity));
    c+=vec3(.28,.65,.70)*edgeLight*.14*inside;
    c+=tideglassPalette(filmPhase+.24)*outerLine*.44;
    color=vec4(tone(c),1.);
}
