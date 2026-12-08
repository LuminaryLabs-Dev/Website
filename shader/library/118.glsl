// Frost Etching — a lacework of dendrites and refracted ice on dark glass.
float segSq(vec2 p,vec2 a,vec2 b){
    vec2 v=b-a;
    float h=sat(dot(p-a,v)/max(.00001,dot(v,v)));
    vec2 q=p-a-v*h;
    return dot(q,q);
}
float frostTree(vec2 p,float seed,out float nodes){
    float angle=atan(p.y,p.x+(dot(p,p)<1e-12?1e-6:0.));
    float sector=floor((angle+PI/6.)/(PI/3.));
    float folded=angle-sector*PI/3.;
    vec2 q=vec2(cos(folded),sin(folded))*length(p);
    float radius=length(q);
    float d2=segSq(q,vec2(.018,0),vec2(.86,0));
    float hexRadius=.064/max(.86,cos(folded));
    float ring=radius-hexRadius;
    d2=min(d2,ring*ring);
    nodes=0.;
    for(int j=1;j<=5;j++){
        if(uQuality<.5&&j>4)break;
        float x=.075+float(j)*.14;
        float variation=clamp(h2(vec2(float(j)*1.71,seed*11.))+.055*sin(angle*6.+float(j)*.73+seed),0.,1.);
        float len=(.205-.125*x)*mix(.80,1.20,variation);
        float branchAngle=mix(.82,1.10,h2(vec2(float(j)+seed*5.1,3.)))+.022*sin(angle*6.+float(j)*1.1+seed);
        vec2 b=vec2(x,0);
        nodes=max(nodes,exp(-dot(q-b,q-b)*7600.)*.72);
        for(int side=-1;side<=1;side+=2){
            float s=float(side);
            vec2 e=b+vec2(len*cos(branchAngle),s*len*sin(branchAngle));
            d2=min(d2,segSq(q,b,e));
            for(int k=1;k<=2;k++){
                if(uQuality<.5&&k>1)break;
                float u=k==1?.34:.72;
                vec2 twig=mix(b,e,u);
                float twigLen=len*(k==1?.43:.29)*mix(.84,1.16,h2(vec2(float(j*3+k),seed*2.)));
                float twigAngle=branchAngle*.78;
                vec2 tip=twig+vec2(twigLen*cos(twigAngle),s*twigLen*sin(twigAngle));
                d2=min(d2,segSq(q,twig,tip));
            }
        }
    }
    return sqrt(max(d2,0.));
}
float iceCells(vec2 p){
    vec2 n=floor(p),f=fract(p);
    float d1=8.,d2=8.;
    for(int y=-1;y<=1;y++)for(int x=-1;x<=1;x++){
        vec2 g=vec2(float(x),float(y));
        float h=h2(n+g);
        vec2 o=vec2(h,fract(h*27.31+.17))*.78+.11;
        vec2 v=g+o-f;
        float d=dot(v,v);
        if(d<d1){d2=d1;d1=d;}else if(d<d2)d2=d;
    }
    return sqrt(max(d2,0.))-sqrt(max(d1,0.));
}
void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=uvp(pixel);
    float aspect=uResolution.x/uResolution.y;
    float t=uTime*.13;
    float detail=mix(.42,1.,uQuality);
    vec2 warp=vec2(noise2(p*2.0+2.7),noise2(p.yx*2.0-4.3))-.5;
    vec2 glassP=p+warp*.009;
    float cloud=fb(glassP*3.1+vec2(.022*sin(t*.7),-.016*cos(t*.5)));
    float grain=noise2(glassP*12.0+vec2(2.4,-3.1));
    float edgeDistance=min(1.-abs(p.y),aspect-abs(p.x));
    float edgeWidth=.34*min(1.,aspect);
    float edge=1.-smoothstep(.025,edgeWidth,edgeDistance);
    float frostField=noise2(p*6.4+vec2(1.8,4.2));
    float iceVeil=edge*smoothstep(.30,.72,frostField);
    float cellA=1.-smoothstep(.014,.062,iceCells(p*13.5+warp*2.));
    vec3 c=mix(vec3(.006,.018,.039),vec3(.020,.067,.098),cloud*.72);
    c+=vec3(.010,.029,.044)*grain;
    c+=vec3(.055,.15,.21)*cellA*iceVeil*.46*detail;
    c+=vec3(.045,.12,.17)*iceVeil*.28;
    float caustic=pow(max(0.,cos(dot(p,vec2(2.1,1.35))+cloud*1.8-uTime*.17)),18.);
    c+=vec3(.045,.13,.19)*caustic*(.25+iceVeil*.55);
    vec2 centers[3];float sizes[3];
    if(aspect>1.18){
        centers[0]=vec2(.40,.015);sizes[0]=.90;
        centers[1]=vec2(-.85,.40);sizes[1]=.49;
        centers[2]=vec2(-.73,-.62);sizes[2]=.37;
    }else if(aspect<.86){
        centers[0]=vec2(.0,-.015);sizes[0]=.62;
        centers[1]=vec2(-.11,.67);sizes[1]=.32;
        centers[2]=vec2(.11,-.68);sizes[2]=.28;
    }else{
        centers[0]=vec2(.18,.015);sizes[0]=.78;
        centers[1]=vec2(-.59,.47);sizes[1]=.39;
        centers[2]=vec2(-.47,-.59);sizes[2]=.29;
    }
    for(int i=0;i<3;i++){
        float k=float(i);
        vec2 q=rot(.12*k+.018*sin(t+k))*(p-centers[i])/sizes[i];
        float nodes=0.;
        float d=1.2;
        if(length(p-centers[i])<sizes[i])d=frostTree(q,k,nodes);
        float dw=d*sizes[i];
        float aa=clamp(fwidth(dw),.00048,.003);
        float etched=1.-smoothstep(.0026,.0062+aa,dw);
        float core=1.-smoothstep(.0011,.0030+aa,dw);
        float bevel=exp(-pow((dw-.0062)/.0022,2.));
        float groove=exp(-pow((dw-.0092)/.0025,2.));
        float halo=exp(-dw*26.);
        vec2 normal=normalize(vec2(dFdx(dw),dFdy(dw))+vec2(.0001,.0002));
        float bevelLight=.48+.52*max(0.,dot(normal,normalize(vec2(-.62,.78))));
        float radius=length(q);
        float phase=radius*17.5-uTime*1.02+k*1.8;
        float glint=pow(max(0.,cos(phase)),24.);
        float traveling=pow(max(0.,cos(radius*8.5-uTime*.54+k*1.1)),12.);
        float slowLight=.5+.5*sin(radius*9.5-uTime*.42+k*1.4);
        vec3 ice=mix(vec3(.12,.38,.58),vec3(.68,.89,1.),slowLight*.62+.24);
        c-=vec3(.010,.032,.052)*groove;
        c+=vec3(.035,.14,.21)*halo*.46;
        c+=ice*etched*.76;
        c+=vec3(.30,.63,.83)*bevel*bevelLight*.36;
        c+=vec3(.82,.95,1.)*core*.62;
        c+=vec3(.82,.95,1.)*glint*etched*.76;
        c+=vec3(.30,.66,.88)*traveling*etched*.32;
        c+=vec3(.38,.70,.91)*nodes*.18;
        float nucleus=exp(-pow((radius-.064)/.0055,2.));
        c+=vec3(.60,.85,1.)*nucleus*.46;
    }
    float frame=exp(-max(edgeDistance,0.)*32.);
    c+=vec3(.025,.075,.11)*frame;
    c+=vec3(.10,.24,.34)*noise2(pixel*.61)*mix(.030,.038,uQuality);
    c+=vec3(.14,.31,.44)*star(p*34.+5.)*mix(.18,.26,uQuality);
    color=vec4(clamp(c,0.,1.),1.);
}
