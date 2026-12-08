// Iridescent facets carry a slow tide through recursive glass.
vec3 tideglassPalette(float x){return .5+.5*cos(6.2831853*(x+vec3(.015,.345,.675)));}

void locateSierpinski(vec3 bary,float levels,out vec3 cell,out float depth,out float cavity,out float edgeDistance,out vec2 local){
    cell=max(bary,0.);
    float invScale=1.;
    depth=0.;
    cavity=0.;
    edgeDistance=0.;
    local=vec2(0.);
    for(int i=0;i<7;i++){
        if(float(i)>=levels)break;
        float m=max(cell.x,max(cell.y,cell.z));
        if(m<.5){
            cavity=1.;
            depth=float(i+1);
            edgeDistance=(.5-m)/invScale;
            local=vec2(cell.y-cell.z,(cell.x-.5*(cell.y+cell.z))*1.1547005);
            return;
        }
        cell*=2.;
        if(cell.x>=1.)cell.x-=1.;
        else if(cell.y>=1.)cell.y-=1.;
        else cell.z-=1.;
        invScale*=2.;
    }
    depth=levels;
    edgeDistance=min(cell.x,min(cell.y,cell.z))/invScale;
}

vec3 tideglassBackdrop(vec2 p,float t,float radius,float flow){
    float swell=sin(radius*14.2-t*.38+flow*.38+sin(p.x*2.1-p.y*1.4)*.18);
    float caustic=smoothstep(.79,.99,.5+.5*swell);
    float lace=smoothstep(.83,.995,.5+.5*sin(p.x*5.3+sin(p.y*3.7-t*.22)*1.15+t*.16));
    vec3 deep=mix(vec3(.003,.010,.024),vec3(.014,.055,.083),exp(-radius*.92));
    deep+=vec3(.014,.060,.087)*caustic*.14;
    deep+=vec3(.010,.040,.055)*lace*.11;
    float farRing=exp(-abs(radius-(.38+.055*sin(t*.16)))*18.);
    float nearRing=exp(-abs(radius-(.78+.035*sin(t*.13+1.4)))*22.);
    deep+=vec3(.025,.090,.112)*(farRing*.12+nearRing*.085);
    return deep;
}

vec3 tideglassEnvironment(vec2 uv,float t,float depth){
    float causticA=pow(max(0.,sin(uv.x*7.1+sin(uv.y*3.7-t*.18)*1.1+t*.17)),12.);
    float causticB=pow(max(0.,sin(uv.y*8.0+sin(uv.x*3.1+t*.12)*.82-t*.13)),16.);
    float boxA=exp(-pow((uv.x+.34+.07*sin(uv.y*2.4+t*.08))/.075,2.));
    float boxB=exp(-pow((uv.x-.46+.035*sin(uv.y*3.0-t*.07))/.052,2.));
    float horizon=exp(-pow((uv.y-.10-.075*sin(uv.x*2.0+t*.08))/.13,2.));
    float depthFade=exp(-max(depth,0.)*.035);
    vec3 c=mix(vec3(.010,.035,.060),vec3(.055,.20,.25),smoothstep(-.82,.72,uv.y));
    c+=vec3(.42,.80,.89)*boxA*.52;
    c+=vec3(.18,.48,.60)*boxB*.38;
    c+=vec3(.14,.45,.55)*horizon*.15;
    c+=vec3(.24,.72,.82)*(causticA*.31+causticB*.18);
    return c*depthFade;
}

void mainImage(out vec4 color,in vec2 px){
    float t=uTime;
    vec2 p=uvp(px);
    float slowTide=sin(t*.22);
    p=rot(.020*sin(t*.16))*p;
    p*=1.070+.010*slowTide;
    float current=sin(p.y*3.7-t*.56+sin(p.x*2.25+t*.19)*.46);
    p+=vec2(.008*sin(p.y*2.7-t*.25),.010*current);

    float by=(p.y+.70)/1.48;
    vec3 bary=vec3(by,(1.-by)*.5+p.x/1.70,(1.-by)*.5-p.x/1.70);
    float outer=min(bary.x,min(bary.y,bary.z));
    float outerAA=max(fwidth(outer),.00028);
    float radius=length(p);
    float flow=sin(p.x*2.0+p.y*1.35-t*.18);
    vec3 bg=tideglassBackdrop(p,t,radius,flow);
    float outerLine=exp(-abs(outer)/(outerAA*2.0+.00026));
    bg+=vec3(.16,.40,.49)*outerLine*.13;
    if(outer < -outerAA*1.2){color=vec4(tone(bg),1.);return;}

    vec3 cell;float depth,cavity,edgeDist;vec2 holeLocal;
    float levels=uQuality>.5?6.:5.;
    locateSierpinski(bary,levels,cell,depth,cavity,edgeDist,holeLocal);
    edgeDist=max(edgeDist,0.);
    float edgeAA=max(max(fwidth(bary.x),fwidth(bary.y)),fwidth(bary.z))*.48;
    edgeAA=max(edgeAA,.00010);
    float bevel=1.-smoothstep(edgeAA*.35,edgeAA*1.45,edgeDist);
    float faceInterior=smoothstep(edgeAA*1.05,edgeAA*2.05,edgeDist);
    float edgeLight=exp(-edgeDist/(edgeAA*.95+.00012));
    float edgeRidge=exp(-abs(edgeDist-edgeAA*1.55)/(edgeAA*.60+.00012));
    float level=depth/max(levels,1.);
    float faceWave=sin((cell.x-cell.y)*10.5+(cell.y-cell.z)*8.2+t*.14+depth*.21);
    float facet=sin(cell.x*13.0+cell.y*9.0-cell.z*7.0+depth*.8);
    float tidalFold=sin((cell.x+cell.y*1.7-cell.z*.8)*8.0+t*.60-depth*.38);
    float height=.042*bevel+.015*faceWave+.009*facet+.012*current+.008*tidalFold;
    vec2 slope=vec2(dFdx(height),dFdy(height));
    vec2 rimSlope=vec2(dFdx(bevel),dFdy(bevel));
    vec3 N=normalize(vec3(-slope*25.-rimSlope*2.8,1.));
    vec3 V=normalize(vec3(.30,.18,.94));
    float nv=sat(dot(N,V));
    float fresnelTerm=.04+.96*pow(1.-nv,5.);

    // A single-layer thin-film approximation with depth-dependent optical thickness.
    float opticalThickness=270.+34.*depth+48.*bevel+22.*faceWave;
    vec3 wavelength=vec3(650.,510.,475.);
    vec3 phase=12.5663706*1.38*opticalThickness*max(.14,nv)/wavelength;
    vec3 interference=.5+.5*cos(phase+vec3(.15,1.45,2.85));
    vec3 filmColor=mix(vec3(.045,.17,.23),vec3(.82,.96,.91),interference);

    // Two analytic environment evaluations provide a bounded refraction/reflection approximation.
    vec2 bend=N.xy*(.042+.008*depth+.008*sin(t*.16+p.y*2.2));
    vec3 transmittedField=tideglassEnvironment(p+bend,t,depth);
    vec3 reflectedDirection=reflect(-V,N);
    vec3 reflectedField=tideglassEnvironment(p+reflectedDirection.xy*.22+N.xy*.025,t+.025,depth);
    float opticalPath=.18+.068*depth+.060*bevel;
    vec3 absorption=exp(-vec3(1.10,.40,.15)*opticalPath);
    vec3 waterScatter=vec3(.018,.095,.13)+vec3(.028,.13,.17)*(.35+.65*current);
    vec3 transmitted=transmittedField*absorption+waterScatter*(1.-absorption);

    vec3 keyDirection=normalize(vec3(-.30,-.18,.94));
    vec3 keyHalf=normalize(keyDirection+V);
    float sharpSpec=pow(max(dot(N,keyHalf),0.),58.);
    float broadSpec=pow(max(dot(N,normalize(vec3(.06,.34,.94))),0.),9.);
    float diffuse=.28+.72*max(dot(N,normalize(vec3(-.22,.32,.92))),0.);
    float causticPhase=(cell.x*5.7+cell.y*7.3-cell.z*4.2)*3.0+t*.62+depth*.42+tidalFold*.7;
    float faceCaustic=smoothstep(.67,.96,.5+.5*sin(causticPhase));
    float tideSheen=.5+.5*sin(p.x*2.0+p.y*1.15-t*.42+current*.32+depth*.12);
    float tideBand=smoothstep(.68,.96,.5+.5*sin(p.x*2.6+p.y*2.0-t*.86+depth*.18+tidalFold));
    float facetTint=.62+.18*faceWave+.12*current+.08*facet;
    vec3 glassBase=mix(vec3(.075,.24,.28),vec3(.24,.64,.67),.28+.58*interference);
    vec3 glass=transmitted*(.70+.16*facetTint);
    glass+=reflectedField*(.13+1.25*fresnelTerm);
    glass+=glassBase*(.66+.36*diffuse+.30*faceInterior);
    glass+=vec3(.075,.21,.24)*faceInterior*(.28+.72*tideSheen);
    glass+=vec3(.065,.20,.24)*faceInterior*tideBand*.62;
    glass+=filmColor*(.23+.24*edgeLight);
    glass+=interference*vec3(.10,.14,.16)*(.18+.26*bevel);
    glass+=vec3(.84,.96,1.)*sharpSpec*.82;
    glass+=vec3(.18,.60,.73)*broadSpec*.26;
    glass+=vec3(.22,.70,.80)*faceCaustic*.34;
    glass+=vec3(.035,.13,.17)*(1.-level)*.34;

    vec3 spectralRim=tideglassPalette(.13*depth+.12*faceWave+edgeLight*.18+t*.025);
    glass+=spectralRim*edgeLight*.70;
    glass+=vec3(.35,.76,.82)*edgeRidge*.28;
    glass+=vec3(.38,.69,.52)*bevel*.11;

    float holeRadius=length(holeLocal*vec2(1.,.88));
    float holeWarp=sin(holeLocal.x*6.5+t*.34+sin(holeLocal.y*3.8-t*.24));
    float holeWave=sin(holeRadius*31.-t*.98+depth*.43+flow*.42+holeWarp*.22);
    float holeCaustic=smoothstep(.66,.96,.5+.5*holeWave);
    float holeRim=exp(-abs(holeRadius-(.19+.035*sin(t*.22+depth)))*32.);
    float holeLace=pow(max(0.,sin(holeLocal.x*9.+sin(holeLocal.y*4.5-t*.34)*1.2+t*.54+depth*.4)),8.);
    vec3 hole=bg+vec3(.022,.095,.15)*holeCaustic*(.27+.045*depth);
    hole+=vec3(.012,.037,.055)*sin(holeLocal.x*8.+t*.11)*sin(holeLocal.y*7.-t*.09);
    hole+=vec3(.065,.24,.29)*holeRim*.30;
    hole+=vec3(.035,.15,.20)*holeLace*.24;

    float inside=smoothstep(-outerAA,outerAA,outer);
    vec3 c=mix(bg,hole,inside*cavity);
    c=mix(c,glass,inside*(1.-cavity));
    c+=vec3(.30,.72,.78)*edgeLight*.18*inside;
    c+=tideglassPalette(.13*depth+.12*faceWave+t*.025+.20)*outerLine*.46;
    color=vec4(tone(c),1.);
}
