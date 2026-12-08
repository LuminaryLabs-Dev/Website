void saltCell(vec2 p,out vec2 cellId,out vec2 nearestVec,out float edge,out float radius){
    vec2 base=floor(p),f=fract(p);
    float d1=1e5,d2=1e5;
    vec2 n1=vec2(0.0),n2=vec2(0.0),id1=vec2(0.0);
    for(int y=-1;y<=1;y++)for(int x=-1;x<=1;x++){
        vec2 g=vec2(float(x),float(y)),id=base+g;
        vec2 jitter=vec2(h2(id+vec2(17.3,5.1)),h2(id+vec2(8.7,29.4)))*.78+.11;
        vec2 o=g+jitter-f;
        float weight=(h2(id+vec2(21.3,9.7))-.5)*.28;
        float d=dot(o,o)-weight;
        if(d<d1){d2=d1;n2=n1;d1=d;n1=o;id1=id;}
        else if(d<d2){d2=d;n2=o;}
    }
    cellId=id1;nearestVec=n1;radius=length(n1);
    edge=max(0.0,(d2-d1)/(2.0*max(length(n2-n1),.0001)));
}

void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=uvp(pixel);
    vec2 macroUV=rot(-.13)*p;
    float basin=noise2(p*.44+vec2(2.7,-4.1));
    float coast=noise2(p*.78+vec2(8.1,3.4));
    float macroBasin=mix(basin,coast,.42);
    float cellScale=mix(2.62,3.26,smoothstep(.18,.82,macroBasin));
    vec2 q=rot(.078)*p*cellScale;
    vec2 lowWarp=vec2(noise2(q*.38+vec2(2.3,7.1)),noise2(q*.38+vec2(13.1,4.7)))-.5;
    vec2 fineWarp=vec2(noise2(q*1.20+vec2(3.7,8.2)),noise2(q*1.20+vec2(12.4,2.6)))-.5;
    q+=lowWarp*.62+fineWarp*.14;

    vec2 id,nearest;float edge,radius;
    saltCell(q,id,nearest,edge,radius);

    float basinPool=1.0-smoothstep(.43,.57,macroBasin);
    float basinShoreDist=(macroBasin-.46)/.030;
    float basinShore=exp(-basinShoreDist*basinShoreDist);
    float regional=smoothstep(-.68,.68,p.x*.46-p.y*.34+(basin-.47)*.38+(coast-.47)*.20+(macroBasin-.5)*.12);
    float wet=noise2(id*.31+vec2(6.4,1.7));
    float cellTone=h2(id+vec2(17.1,9.3));
    float saltCoverage=smoothstep(.32,.76,wet*.64+regional*.22+cellTone*.18);
    float clayZone=smoothstep(.54,.85,regional+cellTone*.15);
    float waterMask=max((1.0-saltCoverage)*(1.0-clayZone*.34),basinPool*.72);

    vec3 brine=mix(vec3(.008,.073,.091),vec3(.045,.31,.33),smoothstep(.18,.81,basin+cellTone*.10));
    vec3 clay=mix(vec3(.31,.18,.13),vec3(.75,.52,.33),smoothstep(.08,.92,wet));
    vec3 salt=mix(vec3(.81,.80,.72),vec3(1.0,.965,.88),cellTone);
    vec3 base=mix(brine,clay,clayZone*.73);
    base=mix(base,salt,saltCoverage*.68);
    base=mix(base,brine,basinPool*.38);

    float plate=smoothstep(.008,.050,edge);
    float fissure=1.0-smoothstep(.002,.013,edge);
    float innerDist=(edge-.026)/.014;
    float outerDist=(edge-.058)/.022;
    float innerLip=exp(-innerDist*innerDist);
    float outerLip=exp(-outerDist*outerDist);
    float cellSeed=h2(id+vec2(31.7,11.9));
    float growth=noise2(nearest*3.6+id*.13);
    growth=mix(.5,growth,saltCoverage*.86);
    float sedimentNoise=noise2(q*3.2+vec2(4.8,9.1));
    float veinField=fb(q*6.0+vec2(cellSeed*4.0,cellSeed*7.0));
    float mineralVein=1.0-smoothstep(.014,.044,abs(veinField-.50));
    float localDeposit=noise2(nearest*9.0+vec2(cellSeed*7.0,4.1));
    float crystalPatch=smoothstep(.65,.84,localDeposit);
    float grain=noise2(q*mix(18.0,30.0,uQuality)+vec2(8.4,2.7));
    float crystal=noise2(q*mix(32.0,54.0,uQuality)+vec2(4.6,12.1));
    float microCrack=1.0-smoothstep(.010,.036,abs(noise2(nearest*14.0+vec2(cellSeed*3.0,6.2))-.51));
    float powder=sedimentNoise;

    float height=plate*(.028+.0032*growth+.0035*crystalPatch+.0013*(crystal-.5)+.0009*(powder-.5))+innerLip*.014+outerLip*.006-mineralVein*.0016*plate-microCrack*.0012*plate;
    vec2 slope=vec2(dFdx(height),dFdy(height))*(uResolution.y/5.92);
    vec3 n=normalize(vec3(-slope*1.12,1.0));
    vec3 l=normalize(vec3(-.55,.38,.74));
    vec3 v=vec3(0.0,0.0,1.0);
    vec3 h=normalize(l+v);
    float ndl=max(dot(n,l),0.0);
    float ndv=max(dot(n,v),0.0);
    float wetness=clamp(waterMask*.82+(1.0-saltCoverage)*.10,0.0,1.0);
    float roughness=mix(.80,.22,wetness);
    float specPower=mix(16.0,48.0,1.0-roughness);
    float fresnelTerm=1.0-ndv;
    float fresnel=.04+.96*fresnelTerm*fresnelTerm*fresnelTerm*fresnelTerm*fresnelTerm;
    float spec=pow(max(dot(n,h),0.0),specPower)*(.045+.42*wetness)*fresnel;
    float ambientOcclusion=mix(.68,1.0,smoothstep(.001,.026,edge));
    float diffuse=.62+.38*ndl;

    vec3 c=base*diffuse*ambientOcclusion;
    c=mix(c,c*.56,fissure*(.22+.34*(1.0-saltCoverage)));
    c=mix(c,c*.84,min(.44,mineralVein*plate*(.12+.20*saltCoverage)));
    c=mix(c,c*.91,microCrack*plate*.12);
    c+=vec3(.90,.86,.73)*innerLip*(.16+.24*saltCoverage);
    c+=vec3(.68,.58,.44)*outerLip*(.08+.11*clayZone);
    c+=vec3(.36,.53,.48)*spec*(.10+.18*saltCoverage);
    c+=vec3(.11,.17,.15)*(growth-.5)*plate*(.025+.045*saltCoverage);
    c=mix(c,c+vec3(.12,.12,.105),crystalPatch*plate*.14);
    c*=.96+.075*grain+.035*(crystal-.5)*mix(.45,1.0,uQuality)+.025*(powder-.5);

    float waterEdge=exp(-edge*22.0)*waterMask;
    float ripple=.5+.5*sin(q.x*2.4+q.y*1.7-uTime*1.12+cellTone*6.28318+basin*3.0);
    float glint=pow(max(0.0,.5+.5*sin(q.x*3.7-q.y*2.3+uTime*1.40+cellTone*5.0+sedimentNoise)),10.0);
    float waveA=sin(q.x*3.0+q.y*1.1+uTime*.82+basin*4.0);
    float waveB=sin(q.x*-1.4+q.y*3.2-uTime*.62+coast*3.0);
    float causticBase=max(0.0,.5+.25*(waveA+waveB));
    float causticBase2=causticBase*causticBase;
    float caustic=causticBase2*causticBase2*causticBase;
    float basinRim=basinShore;
    c+=vec3(.045,.18,.18)*waterEdge*(.08+.18*ripple);
    c+=vec3(.32,.55,.52)*glint*waterMask*.20;
    c+=vec3(.17,.34,.32)*caustic*waterMask*.28;
    c+=vec3(.075,.095,.078)*basinRim*mix(.25,.65,clayZone)*.065;
    c+=vec3(.035,.058,.052)*(crystal-.5)*plate*.10;

    float saltHaze=smoothstep(.50,.92,coast)*clayZone*.12;
    c=mix(c,c+vec3(.10,.085,.065),saltHaze);
    c*=1.035;
    color=vec4(clamp(c,0.0,1.0),1.0);
}
