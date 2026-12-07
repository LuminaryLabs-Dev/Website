float marqWoodGrain(vec2 g,float seed,out float knot){
    float warp=fb(vec2(g.y*2.8+seed*6.7,g.x*4.1+seed*12.3));
    float phase=g.x*58.+1.55*sin(g.y*6.4+seed*5.6)+2.25*(warp-.5);
    float bands=.5+.5*sin(phase);
    float fine=.5+.5*sin(phase*2.43+seed*4.1);
    float fleck=noise2(vec2(g.y*9.0,g.x*13.0)+seed*4.);
    float ray=pow(max(0.,sin(phase*.205+warp*1.45)),13.)*(.25+.75*fleck);
    vec2 knotPoint=vec2((h2(vec2(seed,13.7))-.5)*.26,.12+h2(vec2(seed,27.1))*.62);
    vec2 knotQ=(g-knotPoint)*vec2(31.,6.5);
    float knotGate=step(.78,h2(vec2(seed,41.3)));
    knot=exp(-dot(knotQ,knotQ))*knotGate;
    float knotRings=(.5+.5*sin(length(knotQ)*2.1+seed*8.))*knot;
    return clamp(.70+.18*bands+.055*fine+.028*(fleck-.5)+.025*ray-.085*knot+.025*knotRings,.46,1.);
}
vec3 marqSpecies(float id,float grain){
    vec3 low=vec3(.045,.019,.014),high=vec3(.16,.066,.040);
    if(id<.20){low=vec3(.018,.012,.011);high=vec3(.078,.041,.030);}
    else if(id<.43){low=vec3(.062,.023,.015);high=vec3(.285,.096,.045);}
    else if(id<.67){low=vec3(.15,.040,.021);high=vec3(.52,.205,.076);}
    else if(id<.86){low=vec3(.27,.12,.055);high=vec3(.75,.48,.22);}
    else{low=vec3(.39,.23,.11);high=vec3(.88,.67,.39);}
    return mix(low,high,grain);
}
void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=uvp(pixel);
    float aspect=uResolution.x/max(1.,uResolution.y);
    float radius=length(p),angle=atan(p.y,p.x);

    vec2 grid=p*vec2(6.2,3.65);
    vec2 cell=floor(grid),f=fract(grid)-.5;
    float orient=mod(cell.x+cell.y,2.);
    vec2 grainUV=orient<.5?vec2(f.x,f.y):vec2(f.y,f.x);
    float seamDistance=min(.5-abs(f.x),.5-abs(f.y));
    float cellSeed=h2(cell+vec2(17.3,31.7));
    float species=mod(floor(h2(cell+vec2(7.1,19.4))*5.),5.)*.249;
    species=mix(species,mod(cell.x+2.*cell.y,5.)*.249,.34);
    float seed=cellSeed;

    float sectorCoord=(angle+PI)*(16./(2.*PI));
    float sector=floor(sectorCoord);
    float sectorWrapped=mod(sector,16.);
    float sectorLocal=fract(sectorCoord)-.5;
    float outerStar=.585+.105*cos(8.*angle)+.022*cos(16.*angle);
    float innerStar=.265+.045*cos(8.*angle+PI/8.);
    float medallion=1.-smoothstep(outerStar-.003,outerStar+.003,radius);
    float radialEdge=abs(sectorLocal)*radius*(2.*PI/16.);
    if(medallion>.001){
        float inner=1.-smoothstep(innerStar-.004,innerStar+.004,radius);
        float ringBand=step(.395,radius);
        float sectorTone=mod(sectorWrapped,5.)*.199;
        species=mix(sectorTone,mod(sectorWrapped+2.,5.)*.199,ringBand);
        if(inner>.5)species=.14;
        grainUV=vec2(sectorLocal*radius*1.9,radius);
        seed=sectorWrapped*.137+ringBand*.43;
        seamDistance=min(radialEdge,abs(radius-outerStar));
        seamDistance=min(seamDistance,abs(radius-innerStar));
        seamDistance=min(seamDistance,abs(radius-.395));
    }

    float knot=0.;
    float grain=marqWoodGrain(grainUV,seed,knot);
    vec3 base=marqSpecies(species,grain);
    float seamWidth=max(.00135,1.02*fwidth(seamDistance));
    float seam=1.-smoothstep(seamWidth,seamWidth*2.25,seamDistance);
    float bevel=smoothstep(seamWidth*1.05,seamWidth*4.0,seamDistance)*(1.-smoothstep(seamWidth*4.0,seamWidth*8.0,seamDistance));
    float height=.024*smoothstep(seamWidth,seamWidth*7.0,seamDistance);
    vec3 normal=normalize(vec3(-dFdx(height)*74.,-dFdy(height)*74.,1.));
    vec3 lightDir=normalize(vec3(-.48+.14*sin(uTime*.15),.60+.05*cos(uTime*.12),1.));
    vec3 viewDir=vec3(0.,0.,1.);
    float diffuse=.74+.26*max(dot(normal,lightDir),0.);
    float specular=pow(max(dot(reflect(-lightDir,normal),viewDir),0.),31.)*.13;
    float clearcoat=pow(max(dot(reflect(-lightDir,normal),viewDir),0.),110.)*.075;
    float bevelLight=bevel*(.35+.65*max(dot(normal,lightDir),0.));
    vec3 surface=base*diffuse+vec3(1.,.81,.59)*(specular+clearcoat);
    surface+=base*.11*bevelLight;
    surface=mix(surface,vec3(.022,.011,.008),seam*.76);
    surface*=1.-knot*.055;

    float brassOuter=1.-smoothstep(.0022,.0065,abs(radius-.675));
    float brassInner=1.-smoothstep(.0018,.0055,abs(radius-.215));
    float starString=medallion*(1.-smoothstep(.0022,.0068,abs(radius-outerStar)));
    float radialString=medallion*(1.-smoothstep(.0016,.0048,radialEdge))*step(innerStar+.012,radius)*step(radius,outerStar-.012);
    float innerString=medallion*(1.-smoothstep(.0016,.0048,abs(radius-innerStar)));
    float brassRing=clamp(brassOuter+brassInner+starString+radialString*.55+innerString*.55,0.,1.);
    float brassGlint=pow(max(0.,cos(angle-uTime*.155)),30.)*brassOuter;
    vec3 brassColor=vec3(.39,.185,.048)*(.91+.09*grain);
    surface=mix(surface,brassColor,brassRing*.86);
    surface+=vec3(.31,.19,.075)*brassGlint*.64;

    float center=1.-smoothstep(.142,.151,radius);
    float centerEdge=1.-smoothstep(.0018,.006,abs(radius-.148));
    float centerDot=1.-smoothstep(.018,.024,radius);
    float centerRay=(1.-smoothstep(.0015,.004,abs(sin(angle*8.)*radius)))*smoothstep(.055,.070,radius)*(1.-smoothstep(.135,.145,radius));
    surface=mix(surface,vec3(.022,.012,.010),center);
    surface=mix(surface,vec3(.49,.255,.075),centerEdge*.78);
    surface=mix(surface,vec3(.78,.55,.23),centerDot*.78);
    surface+=vec3(.12,.065,.025)*centerRay*.18;

    vec2 panel=p/vec2(max(aspect,.0001),1.);
    float edge=max(abs(panel.x),abs(panel.y));
    float frameShadow=1.-smoothstep(.005,.014,abs(edge-.958));
    float frameOuter=1.-smoothstep(.0022,.006,abs(edge-.944));
    float frameInner=1.-smoothstep(.0018,.005,abs(edge-.918));
    float frameFine=1.-smoothstep(.0015,.0045,abs(edge-.902));
    surface=mix(surface,vec3(.026,.012,.008),frameShadow*.62);
    surface=mix(surface,vec3(.34,.15,.042),frameOuter*.82);
    surface=mix(surface,vec3(.62,.39,.15),frameInner*.78);
    surface=mix(surface,vec3(.16,.065,.025),frameFine*.72);

    vec2 corner=abs(panel)-vec2(.835);
    float diamond=abs(abs(corner.x)+abs(corner.y)-.115);
    float cornerGold=1.-smoothstep(.002,.006,diamond);
    float cornerCore=1.-smoothstep(.0015,.005,abs(abs(corner.x)+abs(corner.y)-.078));
    surface=mix(surface,vec3(.42,.205,.055),cornerGold*.72);
    surface=mix(surface,vec3(.055,.025,.016),cornerCore*.75);

    float sweepAxis=p.x*.82+p.y*.28;
    float sweepCenter=.78*sin(uTime*.12);
    float sweepDistance=abs(sweepAxis-sweepCenter);
    float softbox=1.-smoothstep(.16,.68,sweepDistance);
    float highlightBand=1.-smoothstep(.035,.16,sweepDistance);
    float movingSheen=pow(max(0.,dot(normal,normalize(vec3(-.50+.17*sin(uTime*.18),.65,1.)))),24.)*.105;
    surface+=base*softbox*.055+vec3(1.,.79,.55)*highlightBand*.085;
    surface+=vec3(.17,.098,.041)*movingSheen;
    float vignette=1.-.095*smoothstep(.70,1.14,edge);
    color=vec4(tone(max(surface*vignette,0.)),1.);
}
