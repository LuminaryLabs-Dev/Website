void saltCell(vec2 p,out vec2 cellId,out vec2 nearestVec,out float edge,out float radius){
    vec2 base=floor(p),f=fract(p);
    float d1=1e5,d2=1e5;
    vec2 n1=vec2(0.0),n2=vec2(0.0),id1=vec2(0.0);
    for(int y=-1;y<=1;y++)for(int x=-1;x<=1;x++){
        vec2 g=vec2(float(x),float(y)),id=base+g;
        vec2 jitter=vec2(h2(id+vec2(17.3,5.1)),h2(id+vec2(8.7,29.4)))*.78+.11;
        vec2 o=g+jitter-f;
        float weight=(h2(id+vec2(21.3,9.7))-.5)*.22;
        float d=dot(o,o)-weight;
        if(d<d1){d2=d1;n2=n1;d1=d;n1=o;id1=id;}
        else if(d<d2){d2=d;n2=o;}
    }
    cellId=id1;nearestVec=n1;radius=length(n1);
    edge=max(0.0,(d2-d1)/(2.0*max(length(n2-n1),.0001)));
}

void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=uvp(pixel);
    vec2 q=rot(.078)*p*2.96+vec2(.003*uTime,-.0015*uTime);
    vec2 lowWarp=vec2(noise2(q*.38+vec2(2.3,7.1)),noise2(q*.38+vec2(13.1,4.7)))-.5;
    vec2 fineWarp=vec2(noise2(q*1.20+vec2(3.7,8.2)),noise2(q*1.20+vec2(12.4,2.6)))-.5;
    q+=lowWarp*.58+fineWarp*.12;

    vec2 id,nearest;float edge,radius;
    saltCell(q,id,nearest,edge,radius);

    float basin=noise2(p*.44+vec2(2.7,-4.1));
    float coast=noise2(p*.78+vec2(8.1,3.4));
    float regional=smoothstep(-.68,.68,p.x*.46-p.y*.34+(basin-.47)*.38+(coast-.47)*.20);
    float wet=noise2(id*.31+vec2(6.4,1.7));
    float cellTone=h2(id+vec2(17.1,9.3));
    float saltCoverage=smoothstep(.32,.76,wet*.66+regional*.24+cellTone*.19);
    float clayZone=smoothstep(.54,.85,regional+cellTone*.16);
    float waterMask=(1.0-saltCoverage)*(1.0-clayZone*.34);

    vec3 brine=mix(vec3(.008,.073,.091),vec3(.045,.31,.33),smoothstep(.18,.81,basin+cellTone*.10));
    vec3 clay=mix(vec3(.31,.18,.13),vec3(.75,.52,.33),smoothstep(.08,.92,wet));
    vec3 salt=mix(vec3(.81,.80,.72),vec3(1.0,.965,.88),cellTone);
    vec3 base=mix(brine,clay,clayZone*.73);
    base=mix(base,salt,saltCoverage*.68);

    float plate=smoothstep(.008,.050,edge);
    float fissure=1.0-smoothstep(.002,.013,edge);
    float innerLip=exp(-pow((edge-.026)/.014,2.0));
    float outerLip=exp(-pow((edge-.058)/.022,2.0));
    float cellSeed=h2(id+vec2(31.7,11.9));
    float growth=.5+.5*sin(radius*34.0+cellSeed*5.7+noise2(nearest*3.6+id*.13)*2.5);
    float sedimentNoise=noise2(q*3.2+vec2(4.8,9.1));
    float veinField=fb(q*6.0+vec2(cellSeed*4.0,cellSeed*7.0));
    float mineralVein=1.0-smoothstep(.014,.044,abs(veinField-.50));
    float localDeposit=noise2(nearest*9.0+vec2(cellSeed*7.0,4.1));
    float crystalPatch=smoothstep(.65,.84,localDeposit);
    float grain=noise2(q*mix(20.0,36.0,uQuality)+vec2(8.4,2.7));
    float crystal=noise2(q*mix(34.0,64.0,uQuality)+vec2(4.6,12.1));
    float microCrack=1.0-smoothstep(.012,.040,abs(noise2(nearest*14.0+vec2(cellSeed*3.0,6.2))-.51));

    float height=plate*(.028+.007*growth+.004*crystalPatch)+innerLip*.014+outerLip*.006-mineralVein*.0016*plate-microCrack*.0012*plate;
    vec2 slope=vec2(dFdx(height),dFdy(height))*(uResolution.y/5.92);
    vec3 n=normalize(vec3(-slope*1.10,1.0));
    vec3 l=normalize(vec3(-.40,.57,.72));
    float diffuse=.70+.30*max(dot(n,l),0.0);
    float spec=pow(max(dot(reflect(-l,n),vec3(0.0,0.0,1.0)),0.0),30.0);
    float ambientOcclusion=mix(.68,1.0,smoothstep(.001,.026,edge));

    vec3 c=base*diffuse*ambientOcclusion;
    c=mix(c,c*.56,fissure*(.22+.34*(1.0-saltCoverage)));
    c=mix(c,c*.84,min(.44,mineralVein*plate*(.12+.20*saltCoverage)));
    c=mix(c,c*.91,microCrack*plate*.12);
    c+=vec3(.84,.80,.68)*innerLip*(.15+.23*saltCoverage);
    c+=vec3(.64,.58,.45)*outerLip*(.08+.10*clayZone);
    c+=vec3(.28,.45,.42)*spec*(.10+.19*saltCoverage);
    c+=vec3(.11,.17,.15)*(growth-.5)*plate*(.035+.060*saltCoverage);
    c=mix(c,c+vec3(.12,.12,.105),crystalPatch*plate*.14);
    c*=.94+.11*grain+.045*(crystal-.5)*mix(.45,1.0,uQuality);

    float waterEdge=exp(-edge*22.0)*waterMask;
    float ripple=.5+.5*sin(radius*28.0-uTime*.86+cellTone*6.28318+basin*3.0);
    float glint=pow(max(0.0,sin(radius*24.0-uTime*1.08+cellTone*5.0+sedimentNoise)),14.0);
    c+=vec3(.040,.17,.17)*waterEdge*(.08+.18*ripple);
    c+=vec3(.32,.52,.49)*glint*waterEdge*.18;
    c+=vec3(.035,.058,.052)*(crystal-.5)*plate*.10;

    float saltHaze=smoothstep(.50,.92,coast)*clayZone*.12;
    c=mix(c,c+vec3(.10,.085,.065),saltHaze);
    color=vec4(clamp(c,0.0,1.0),1.0);
}
