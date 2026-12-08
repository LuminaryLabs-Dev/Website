float marqWoodGrain(vec2 g,float seed,out float knot,out float pores,out float fibre){
    float warp=fb(vec2(g.y*2.35+seed*6.1,g.x*3.35+seed*11.4));
    float phase=g.x*46.0+1.12*sin(g.y*5.3+seed*4.7)+1.72*(warp-.5);
    fibre=.5+.5*cos(phase);
    float fine=.5+.5*sin(phase*2.18+seed*3.1);
    pores=smoothstep(.81,.97,noise2(vec2(g.y*11.0,g.x*16.0)+seed*5.2));
    float ray=pow(max(0.0,sin(phase*.17+warp*1.2)),16.0)*(.20+.80*noise2(vec2(g.y*7.0,g.x*10.0)+seed*3.4));
    vec2 knotPoint=vec2((h2(vec2(seed,13.7))-.5)*.23,.10+h2(vec2(seed,27.1))*.68);
    vec2 knotQ=(g-knotPoint)*vec2(27.0,6.2);
    float knotGate=step(.77,h2(vec2(seed,41.3)));
    knot=exp(-dot(knotQ,knotQ))*knotGate;
    float knotRings=(.5+.5*cos(length(knotQ)*1.9+seed*7.4))*knot;
    return clamp(.72+.34*(fibre-.5)+.075*(fine-.5)+.016*ray-.018*pores-.065*knot+.018*knotRings,.49,.96);
}
vec3 marqSpecies(float id,float grain){
    vec3 low=vec3(.016,.008,.006),high=vec3(.068,.031,.020);
    if(id<.5){low=vec3(.008,.006,.006);high=vec3(.036,.022,.018);}
    else if(id<1.5){low=vec3(.024,.009,.006);high=vec3(.14,.042,.024);}
    else if(id<2.5){low=vec3(.060,.018,.011);high=vec3(.28,.085,.034);}
    else if(id<3.5){low=vec3(.12,.038,.018);high=vec3(.43,.17,.065);}
    else{low=vec3(.23,.13,.060);high=vec3(.62,.41,.20);}
    return mix(low,high,pow(grain,1.16));
}
void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=uvp(pixel);
    float aspect=uResolution.x/max(1.0,uResolution.y);
    float radius=length(p),angle=atan(p.y,p.x);

    vec2 grid=p*vec2(5.85,3.45);
    vec2 cell=floor(grid),local=fract(grid)-.5;
    float orient=mod(cell.x+cell.y,2.0);
    vec2 grainUV=orient<.5?vec2(local.x,local.y):vec2(local.y,local.x);
    float seamDistance=min(.5-abs(local.x),.5-abs(local.y));
    float cellSeed=h2(cell+vec2(17.3,31.7));
    float species=mod(floor(h2(cell+vec2(7.1,19.4))*5.0),5.0);
    species=mix(species,mod(cell.x+2.0*cell.y,5.0),.32);
    float seed=cellSeed;

    float sectorCoord=(angle+PI)*(16.0/(2.0*PI));
    float sector=floor(sectorCoord);
    float sectorWrapped=mod(sector,16.0);
    float sectorFrac=fract(sectorCoord);
    float sectorLocal=sectorFrac-.5;
    float radialEdge=min(sectorFrac,1.0-sectorFrac)*radius*(2.0*PI/16.0);
    float outerStar=.605+.102*cos(8.0*angle)+.021*cos(16.0*angle);
    float innerStar=.318+.042*cos(8.0*angle+PI/8.0);
    float coreStar=.155+.025*cos(8.0*angle);
    float medallion=1.0-smoothstep(outerStar-.004,outerStar+.004,radius);
    float inlayBand=step(.475,radius)+step(.285,radius);
    if(medallion>.001){
        float bandA=step(.285,radius);
        float bandB=step(.475,radius);
        species=mod(sectorWrapped+bandA*2.0+bandB*3.0,5.0);
        if(radius<innerStar)species=mod(sectorWrapped+1.0,5.0);
        if(radius<coreStar)species=4.0;
        grainUV=vec2(radius*1.85,sectorLocal*radius*2.1);
        seed=sectorWrapped*.137+bandA*.43+bandB*.71;
        seamDistance=abs(radius-outerStar);
        if(radius>.49)seamDistance=min(seamDistance,radialEdge);
        seamDistance=min(seamDistance,abs(radius-innerStar));
        seamDistance=min(seamDistance,abs(radius-.475));
        seamDistance=min(seamDistance,abs(radius-.285));
        seamDistance=min(seamDistance,abs(radius-coreStar));
    }

    float knot=0.0,pores=0.0,fibre=.5;
    float grain=marqWoodGrain(grainUV,seed,knot,pores,fibre);
    vec3 base=marqSpecies(species,grain);
    float edgeWidth=max(.00115,1.15*fwidth(seamDistance));
    float seam=1.0-smoothstep(edgeWidth,edgeWidth*2.3,seamDistance);
    float bevel=smoothstep(edgeWidth*.85,edgeWidth*4.0,seamDistance)*(1.0-smoothstep(edgeWidth*4.0,edgeWidth*8.0,seamDistance));
    float height=.018*smoothstep(edgeWidth,edgeWidth*6.0,seamDistance);
    float grainRelief=(fibre-.5)*.00055-pores*.00008+knot*.00015;
    vec3 normal=normalize(vec3(-dFdx(height)*72.0-dFdx(grainRelief)*130.0,-dFdy(height)*72.0-dFdy(grainRelief)*130.0,1.0));
    vec3 viewDir=vec3(0.0,0.0,1.0);
    vec3 lightDir=normalize(vec3(-.44+.10*sin(uTime*.11),.68+.035*cos(uTime*.08),.78));
    float roughness=clamp(.50+(1.0-grain)*.12+pores*.07,.35,.72);
    vec3 woodDirect=brdf(base,0.0,roughness,normal,viewDir,lightDir,vec3(2.3,1.75,1.25));
    vec3 woodFill=base*vec3(.13,.085,.055)*(.70+.30*max(normal.z,0.0));
    float grainSheen=pow(max(dot(reflect(-lightDir,normal),viewDir),0.0),mix(26.0,60.0,1.0-roughness))*.055;
    vec3 surface=woodDirect+woodFill+vec3(1.0,.82,.63)*grainSheen;
    surface+=base*bevel*.035;
    surface=mix(surface,vec3(.008,.004,.003),seam*.62);
    surface*=1.0-knot*.045;
    float brassOuter=1.0-smoothstep(.0022,.0065,abs(radius-.735));
    float brassInner=1.0-smoothstep(.0018,.0055,abs(radius-.245));
    float starString=medallion*(1.0-smoothstep(.0020,.0060,abs(radius-outerStar)));
    float innerString=medallion*(1.0-smoothstep(.0018,.0052,abs(radius-innerStar)));
    float radialString=medallion*(1.0-smoothstep(.0017,.0048,radialEdge))*step(.49,radius)*step(radius,outerStar-.012);
    float ringString=medallion*(1.0-smoothstep(.0018,.0050,abs(radius-.475)));
    float brassRing=clamp(brassOuter+brassInner+starString+innerString+radialString*.72+ringString*.55,0.0,1.0);
    float brassBrush=.5+.5*sin(angle*92.0+radius*185.0);
    vec3 brassBase=vec3(.38,.16,.036)*(.97+.035*(brassBrush-.5));
    float brassRough=.245+.025*brassBrush;
    vec3 brassSurface=brdf(brassBase,.86,brassRough,normal,viewDir,lightDir,vec3(3.1,2.0,1.0));
    brassSurface+=vec3(.025,.012,.004);
    float brassGlint=pow(max(0.0,cos(angle-uTime*.13)),48.0)*brassOuter;
    brassSurface+=vec3(.26,.15,.05)*brassGlint*.35;
    surface=mix(surface,brassSurface,brassRing*.96);

    float center=1.0-smoothstep(.135,.146,radius);
    float centerRim=1.0-smoothstep(.0018,.0052,abs(radius-.145));
    float centerDot=1.0-smoothstep(.015,.021,radius);
    float centerPetal=1.0-smoothstep(.0015,.0042,abs(radius-(.078+.014*cos(8.0*angle))));
    surface=mix(surface,vec3(.014,.006,.004),center*.94);
    surface=mix(surface,vec3(.43,.19,.045),centerRim*.86);
    surface=mix(surface,vec3(.70,.43,.16),centerDot*.78);
    surface+=vec3(.10,.052,.018)*centerPetal*.08;

    vec2 panel=p/vec2(max(aspect,.0001),1.0);
    float edge=max(abs(panel.x),abs(panel.y));
    float frameShadow=1.0-smoothstep(.004,.014,abs(edge-.966));
    float frameOuter=1.0-smoothstep(.0020,.0055,abs(edge-.948));
    float frameInner=1.0-smoothstep(.0017,.0048,abs(edge-.927));
    float frameFine=1.0-smoothstep(.0015,.0040,abs(edge-.908));
    surface=mix(surface,vec3(.018,.008,.005),frameShadow*.72);
    surface=mix(surface,vec3(.31,.125,.028),frameOuter*.88);
    surface=mix(surface,vec3(.67,.40,.13),frameInner*.82);
    surface=mix(surface,vec3(.12,.043,.016),frameFine*.76);

    vec2 corner=abs(panel)-vec2(.835);
    float diamond=abs(abs(corner.x)+abs(corner.y)-.118);
    float cornerGold=1.0-smoothstep(.0018,.0055,diamond);
    float cornerCore=1.0-smoothstep(.0015,.0045,abs(abs(corner.x)+abs(corner.y)-.078));
    surface=mix(surface,vec3(.38,.17,.036),cornerGold*.78);
    surface=mix(surface,vec3(.028,.011,.006),cornerCore*.78);

    float sweepAxis=p.x*.82+p.y*.28;
    float sweepCenter=.76*sin(uTime*.105);
    float sweepDistance=abs(sweepAxis-sweepCenter);
    float softbox=1.0-smoothstep(.18,.72,sweepDistance);
    float highlightBand=1.0-smoothstep(.032,.145,sweepDistance);
    surface+=base*softbox*.028+vec3(1.0,.79,.54)*highlightBand*.046;
    float vignette=1.0-.105*smoothstep(.72,1.16,edge);
    color=vec4(tone(max(surface*vignette,0.0)),1.0);
}
