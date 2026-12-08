// Antarctic Ice Shelf — P03: flowing shelf strata, long rifts and layered polar water.
vec4 shelfVoronoi(vec2 p){
    vec2 id=floor(p),f=fract(p);
    float d1=10.,d2=10.,cell=0.,seed=0.;
    for(int y=-1;y<=1;y++)for(int x=-1;x<=1;x++){
        vec2 k=vec2(x,y);
        vec2 jitter=vec2(h2(id+k+3.1),h2(id+k+17.7))*.77+.115;
        vec2 v=k+jitter-f;
        float d=dot(v,v);
        if(d<d1){d2=d1;d1=d;cell=h2(id+k+31.4);seed=h2(id+k+71.2);}
        else d2=min(d2,d);
    }
    return vec4(sqrt(d1),sqrt(d2)-sqrt(d1),cell,seed);
}

void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=uvp(pixel);
    vec2 q=rot(.285)*p+vec2(uTime*.0085,uTime*.0018);
    vec2 drift=vec2(noise2(q*1.55+vec2(2.7,7.1)),noise2(q*1.55+vec2(9.3,1.4)))-.5;
    vec2 shelfQ=q+drift*.105;

    float coast=.115*sin(q.y*2.55+.35)+.050*sin(q.y*7.5+1.0)
        +.135*(noise2(shelfQ*1.95)-.5)+.032*(noise2(shelfQ*5.4+4.2)-.5);
    float land=q.x-coast;
    float shelf=smoothstep(-.026,.034,land);
    float floeBand=smoothstep(.025,.13,-land)*(1.-smoothstep(.43,.82,-land));

    vec4 cells=shelfVoronoi((shelfQ+drift*.022)*2.85);
    float crackWidth=mix(.006,.015,cells.z);
    float cellCrack=1.-smoothstep(crackWidth,crackWidth+.013,cells.y);
    float floeCore=smoothstep(.065,.155,cells.y)*smoothstep(.42,.69,cells.z);
    float floes=floeBand*floeCore;
    float iceMask=max(shelf,floes);

    // Long, warped rifts cut across the shelf and break the cellular regularity.
    float riftA=abs(q.y-(.24*sin(q.x*1.25+.15)+.060*sin(q.x*3.7+1.35)+.025*(noise2(q*2.7)-.5)));
    float riftB=abs(q.y-(-.38+.125*sin(q.x*1.85-1.1)+.035*sin(q.x*5.4+2.0)));
    float riftC=abs(q.y-(.73+.075*sin(q.x*2.3+1.7)+.025*sin(q.x*6.1)));
    float majorRift=min(riftA,min(riftB,riftC));
    float riftLine=1.-smoothstep(.006,.019,majorRift);
    float riftHalo=exp(-majorRift*18.);
    float fractures=max(cellCrack*.52,riftLine*.94);

    float broad=fb(shelfQ*3.35+vec2(4.1,2.3));
    float fine=noise2(shelfQ*17.5+drift*1.7);
    float snow=noise2(shelfQ*6.4+vec2(5.3,1.2));
    float flowPhase=q.y*21.5+q.x*4.1+drift.x*4.0+noise2(q*2.4)*2.3;
    float sastrugi=pow(max(0.,sin(flowPhase)),17.)*(.45+.55*noise2(q*5.1));
    float pressure=pow(max(0.,sin(q.y*8.1+q.x*1.65+noise2(q*1.7)*2.2)),21.);
    float height=.125*broad+.032*fine+.045*sastrugi+.035*pressure-.052*fractures;
    vec2 slope=vec2(dFdx(height),dFdy(height))*(.5*uResolution.y);
    vec3 normal=normalize(vec3(-slope*1.02,1.));
    vec3 light=normalize(vec3(-.50,.63,.92));
    float diffuse=.46+.54*max(dot(normal,light),0.);
    float specular=pow(max(dot(reflect(-light,normal),vec3(0.,0.,1.)),0.),38.)*(.035+.055*fine);

    vec3 ice=mix(vec3(.035,.17,.29),vec3(.72,.91,.99),sat(.22+.48*broad+.18*cells.z));
    ice=mix(ice,vec3(.86,.96,1.0),smoothstep(.61,.82,snow)*.34);
    ice*=diffuse;
    ice+=vec3(.16,.30,.39)*specular;
    ice=mix(ice,vec3(.012,.052,.092),fractures*.63);
    ice+=vec3(.10,.24,.33)*cellCrack*.09;
    ice=mix(ice,vec3(.10,.28,.38),riftHalo*.10*shelf);
    ice-=vec3(.06,.095,.12)*sastrugi*.30;
    ice+=vec3(.16,.27,.33)*pressure*.24;
    ice*=.94+.10*fine;

    float depth=smoothstep(.025,1.12,-land);
    float waterNoise=.62*broad+.38*noise2(q*3.8+vec2(-uTime*.009,uTime*.007));
    vec3 sea=mix(vec3(.028,.15,.205),vec3(.0025,.016,.038),depth);
    sea*=.78+.38*waterNoise;
    float currentField=noise2(vec2(q.x*1.9+q.y*.72,q.y*6.7-uTime*.014));
    float currentLine=1.-smoothstep(.035,.115,abs(currentField-.49));
    float wave=pow(max(0.,sin(q.y*29.+q.x*10.+noise2(q*3.2)*2.6-uTime*.21)),18.);
    float glint=pow(max(0.,sin(q.y*59.+q.x*15.+noise2(q*4.7)*4.-uTime*.28)),25.);
    sea+=vec3(.025,.095,.13)*currentLine*.13+vec3(.15,.36,.47)*wave*.07+vec3(.20,.43,.55)*glint*.045;

    float floeRim=exp(-cells.y*31.)*floeBand;
    sea*=1.-floeRim*.20;
    vec3 c=mix(sea,ice,iceMask);
    float shelfLip=exp(-abs(land-.004)*34.);
    float undercut=exp(-abs(land+.045)*15.);
    c+=vec3(.10,.32,.43)*shelfLip*.34;
    c-=vec3(.008,.025,.045)*undercut*.50;
    c+=vec3(.09,.23,.31)*riftHalo*riftLine*shelf*.11;
    c=mix(c,vec3(.012,.062,.105),floeRim*.25*(1.-shelf));
    color=vec4(tone(c),1.);
}
