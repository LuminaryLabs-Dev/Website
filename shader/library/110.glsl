// Sgraffito Terracotta — refined ceramic mural with incised arabesque and kiln-lit glaze.
float sgRosette(vec2 q,float phase,float petals){
    q=rot(phase)*q;
    float a=atan(q.y,q.x),r=length(q);
    float flower=abs(r-(.218+.076*cos(petals*a+.105*sin(4.*a))));
    float innerFlower=abs(r-(.126+.027*cos(petals*a+.34+.035*sin(8.*a))));
    float vine=abs(r-(.326+.022*cos(4.*a+.32*sin(2.*a))));
    float innerBead=abs(r-(.079+.006*cos(8.*a)));
    float center=abs(r-.037);
    float scallop=abs(r-(.401+.008*cos(8.*a+.10*sin(4.*a))));
    float rim=abs(r-.438);
    float spokes=abs(sin(4.*a+.04*sin(8.*a)))*r;
    float gate=smoothstep(.108,.130,r)*(1.-smoothstep(.164,.188,r));
    spokes=mix(1.,spokes,gate);
    vec2 corner=abs(q)-vec2(.337);
    float cornerBead=abs(length(corner)-.020);
    return min(min(flower,innerFlower),min(min(vine,innerBead),min(min(center,scallop),min(min(rim,spokes),cornerBead))));
}
float sgTileEdge(vec2 q){
    vec2 d=abs(q)-vec2(.455);
    return length(max(d,0.))+min(max(d.x,d.y),0.)-.018;
}
void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=uvp(pixel);
    float t=uTime;
    vec2 z=rot(.072)*p*1.92;
    vec2 cell=floor(z+.5);
    vec2 q=fract(z+.5)-.5;
    float seed=h2(cell+vec2(13.7,4.1));
    float orientation=floor(h2(cell+vec2(5.3,7.9))*4.)*(PI*.5);
    float focal=exp(-dot(cell,cell)*1.08);
    float phase=mix(floor(seed*4.)*(PI*.5),0.,focal)+.012*(seed-.5)*(1.-focal);
    float edge=sgTileEdge(q)+.0022*(seed-.5);
    float aa=max(fwidth(edge),.001);
    float tileMask=1.-smoothstep(-aa,aa,edge);
    float r=max(abs(q.x),abs(q.y));
    float edgeRimX=(r-.435)/.018;
    float edgeRim=exp(-edgeRimX*edgeRimX);

    float warpA=noise2(z*31.+vec2(7.1,2.4));
    float warpB=noise2(z*33.+vec2(1.8,9.2));
    vec2 warp=vec2(warpA-.5,warpB-.5)*.0032;
    vec2 engraved=rot(orientation)*(q+warp);
    vec2 motif=engraved*mix(1.,.81,focal)*(1.+.010*(seed-.5));
    float petals=mix(8.,10.,focal)+2.*focal;
    float d=sgRosette(motif,phase,petals);
    float stroke=.0071+fwidth(d)*.88;
    float cut=1.-smoothstep(stroke,stroke+aa*1.7,d);
    float grooveShadow=1.-smoothstep(stroke*.68,stroke+aa*4.1,d);
    float grooveLipX=(d-stroke*1.52)/max(.002,stroke*.78);
    float grooveLip=exp(-grooveLipX*grooveLipX);

    float tileDome=.044*(1.-smoothstep(.20,.455,r));
    float bevel=.012*exp(-pow((r-.428)/.018,2.));
    float tileLip=.009*exp(-pow((edge+.008)/.014,2.));
    float h=tileDome+bevel+tileLip-.045*cut+.0055*grooveLip*(1.-cut);
    float grain=.58*noise2(z*7.8)+.27*noise2(z*15.9+vec2(7.0,3.0))+.15*noise2(z*31.7+vec2(4.0,9.0));
    float fine=noise2(z*73.+vec2(3.1,8.7));
    float pores=smoothstep(.86,.98,fine);
    float detail=mix(.55,1.,uQuality);
    h+=detail*(.00145*(grain-.5)+.00065*(fine-.5)-.00115*pores);
    vec2 slope=vec2(dFdx(h),dFdy(h))*(.5*min(uResolution.x,uResolution.y));
    vec3 n=normalize(vec3(-slope*1.08,1.));
    vec3 view=vec3(0.,0.,1.);

    float palette=h2(cell+vec2(7.2,19.1));
    float bodyVariation=h2(cell+vec2(31.7,5.9));
    vec3 clay=mix(vec3(.18,.032,.016),vec3(.39,.078,.033),palette);
    clay=mix(clay,vec3(.47,.112,.045),bodyVariation*.15);
    vec3 slip=mix(vec3(.49,.278,.154),vec3(.74,.535,.332),h2(cell+vec2(23.4,2.8)));
    slip=mix(slip,vec3(.80,.615,.405),focal*.24);
    float mottling=.91+.15*grain+.05*(fine-.5)-.085*pores;
    slip*=mottling;
    clay*=.89+.20*grain-.10*pores;
    vec3 base=mix(slip,clay,cut);
    float rough=mix(.46,.63,cut)+.10*pores;

    vec3 keyDir=normalize(vec3(-.58+.32*sin(t*.145),.62+.16*cos(t*.12),.86));
    vec3 fillDir=normalize(vec3(.72,-.30,.92));
    float ndl=max(dot(n,keyDir),0.);
    float fill=max(dot(n,fillDir),0.);
    float ambient=.31+.065*max(n.y,0.);
    vec3 ceramic=base*(ambient+.64*ndl+.09*fill);
    vec3 halfVector=normalize(keyDir+view);
    float spec=pow(max(dot(n,halfVector),0.),mix(62.,19.,rough));
    ceramic+=vec3(1.0,.77,.55)*spec*(.052+.19*(1.-rough));
    float rimBase=1.-max(dot(n,view),0.);
    float rimLight=rimBase*rimBase*rimBase;
    ceramic+=vec3(.17,.068,.030)*rimLight*.10;

    vec2 dg=vec2(dFdx(d),dFdy(d));
    vec2 grooveNormal=dg/max(length(dg),.00001);
    float bevelLight=max(dot(grooveNormal,normalize(vec2(-.72,.69))),0.);
    ceramic+=slip*bevelLight*(1.-cut)*.16;
    ceramic*=1.-.46*grooveShadow*(1.-cut);
    ceramic+=vec3(.12,.040,.014)*edgeRim;
    ceramic*=1.-detail*.07*pores*(1.-cut);
    ceramic+=vec3(.022,.0075,.0028)*(grain-.5);

    float sweepAxis=dot(p,normalize(vec2(.94,.34)));
    float sweepAX=(sweepAxis-.88*sin(t*.135))/.33;
    float sweepBX=(sweepAxis+.63*sin(t*.092+1.1))/.58;
    float sweepA=exp(-sweepAX*sweepAX);
    float sweepB=exp(-sweepBX*sweepBX);
    float glint=pow(max(dot(reflect(-keyDir,n),view),0.),mix(38.,13.,rough));
    ceramic+=vec3(.27,.15,.078)*sweepA*(.13+.075*(1.-rough));
    ceramic+=vec3(.13,.067,.035)*sweepB*.055;
    ceramic+=vec3(1.0,.78,.57)*glint*sweepA*.14;
    ceramic=pow(max(ceramic,0.),vec3(1./2.2));

    vec3 grout=vec3(.115,.039,.021)*(.90+.16*grain);
    float joint=exp(-pow(max(0.,edge+.005)/.024,2.));
    grout*=1.-.28*joint;
    float tileShadowX=max(0.,edge-.002)/.035;
    float tileShadow=exp(-tileShadowX*tileShadowX);
    vec3 result=mix(grout,ceramic,tileMask);
    result*=1.-tileShadow*.22*(1.-tileMask);

    // A narrow incised border frames the mosaic without changing its tile language.
    vec2 uv=pixel/uResolution;
    float frameD=min(min(pixel.x,uResolution.x-pixel.x),min(pixel.y,uResolution.y-pixel.y))/min(uResolution.x,uResolution.y);
    float frameBand=1.-smoothstep(.062,.067,frameD);
    float along=min(min(uv.x,1.-uv.x),min(uv.y,1.-uv.y))==min(uv.x,1.-uv.x)?uv.y:uv.x;
    float bead=length(vec2((fract(along*42.)-.5)*1.05,(frameD-.043)*48.));
    float frameBead=1.-smoothstep(.20,.46,bead);
    float frameOuter=1.-smoothstep(.0015,.0035,abs(frameD-.017));
    float frameInner=1.-smoothstep(.0015,.0035,abs(frameD-.069));
    vec3 frameClay=vec3(.235,.052,.026)*(.92+.10*grain);
    result=mix(result,frameClay,frameBand);
    result=mix(result,vec3(.72,.49,.29),frameBead*.72);
    result=mix(result,vec3(.105,.030,.018),frameOuter*.86);
    result=mix(result,vec3(.16,.045,.022),frameInner*.88);

    float vignette=1.-.10*smoothstep(.72,1.72,length(p));
    result*=vignette;
    color=vec4(result,1.);
}
