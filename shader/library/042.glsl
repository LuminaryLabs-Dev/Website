// 042 — The Last Seed. A single-pass botanical cutaway.
// Deterministic growth in the original 40-second narrative.
float lsTaper(vec2 p,vec2 a,vec2 b,float r0,float r1){
    vec2 v=b-a; float h=clamp(dot(p-a,v)/max(dot(v,v),1e-6),0.,1.);
    return length(p-a-h*v)-mix(r0,r1,h);
}
float lsGrow(vec2 p,vec2 a,vec2 b,vec2 c,float g,float r){
    if(g<=.0001)return 10.;
    vec2 m=mix(a,b,min(g*2.,1.));
    float d=lsTaper(p,a,m,r,r*mix(1.,.55,min(g*2.,1.)));
    if(g>.5)d=min(d,lsTaper(p,b,mix(b,c,(g-.5)*2.),r*.55,r*.12));
    return d;
}
float lsInk(float d,float aa){return 1.-smoothstep(-aa,aa,d);}
void mainImage(out vec4 color,in vec2 px){
    vec2 p=uvp(px);float aa=2./min(uResolution.x,uResolution.y);
    float t=mod(max(uTime,0.),max(uDuration,1.))/max(uDuration,1.);
    float life=smoothstep(.07,.79,t),rg=smoothstep(.07,.48,t),tg=smoothstep(.16,.57,t),lg=smoothstep(.37,.80,t);
    float reset=smoothstep(.915,1.,t);life*=1.-reset;
    float treeOpacity=1.-reset;
    float horizon=-.32+.018*sin(p.x*3.)+.012*sin(p.x*7.);
    float soil=lsInk(p.y-horizon,aa);
    float light=exp(-dot(p-vec2(-.48,.28),p-vec2(-.48,.28))*1.6);
    vec3 c=mix(vec3(.008,.019,.037),vec3(.046,.115,.16),sat((p.y+.34)*.75));
    c+=light*mix(vec3(.038,.026,.02),vec3(.55,.28,.085),life);
    float ridge=-.10+.075*sin(p.x*2.3+2.)+.05*sin(p.x*6.1)+.028*sin(p.x*11.7);
    c=mix(c,vec3(.034,.067,.085)+life*vec3(.075,.040,.015),lsInk(p.y-ridge,aa)*.52);
    float hill=-.23+.055*sin(2.8*p.x+1.3)+.038*sin(5.7*p.x);
    c=mix(c,vec3(.013,.032,.034)+life*vec3(.034,.054,.026),lsInk(p.y-hill,aa)*.7);
    float depth=max(0.,horizon-p.y),n=fb(vec2(p.x*8.,p.y*12.));
    vec3 earth=mix(vec3(.050,.024,.013),vec3(.009,.008,.012),sat(depth*1.35));
    earth*=.5+1.6*n;earth+=life*vec3(.020,.011,.004);
    float stratum=sin(depth*37.+2.2*noise2(p*5.));earth+=vec3(.016,.010,.005)*smoothstep(.78,1.,stratum);
    c=mix(c,earth,soil);
    vec2 base=vec2(0.,-.32),mid=vec2(-.058,.06),top=vec2(.045,.60);
    // One continuous wind deformation, anchored at ground level.
    vec2 wp=p;float height=max(0.,p.y-base.y);
    wp.x-=height*height*(.032*sin(uTime*.83)+.013*sin(uTime*1.37+.9))*smoothstep(.30,.78,t);
    bool upper=p.y>-.39 && p.y<1.02 && abs(wp.x)<.85;
    bool lower=p.y<-.27 && p.y>-.96 && abs(p.x)<.93;
    float wood=10.,roots=10.,canopy=0.,crownDistance=10.,leafField=.45;
    if(upper)wood=lsGrow(wp,base,mid,top,tg,.055*max(.25,tg));
    if(lower)roots=lsGrow(p,base,vec2(-.045,-.57),vec2(.018,-.86),rg,.036*max(.2,rg));
    if(upper&&p.y>.13&&lg>.001)leafField=uQuality>.5?fb(wp*27.):noise2(wp*28.);
    for(int i=0;i<8;i++){
        float k=float(i),side=mod(k,2.)*2.-1.,h=floor(k*.5)/3.;
        vec2 a=mix(mid,top,h*.78);a=mix(base,a,.96);
        vec2 b=a+vec2(side*(.14+.038*sin(k*2.)),.10+.05*h);
        vec2 e=b+vec2(side*(.24-.19*h),.17+.04*sin(k*2.6));
        float g=smoothstep(.28+h*.15,.64+h*.12,t);
        // Branches wait until the trunk has reached their attachment.
        g*=smoothstep(.34+h*.34,.48+h*.34,tg);
        if(upper)wood=min(wood,lsGrow(wp,a,b,e,g,.022*(1.-.4*h)*max(g,.15)));
        vec2 twig=b+vec2(side*.035,.145);if(upper)wood=min(wood,lsGrow(wp,b,mix(b,twig,.55),twig,smoothstep(.55,1.,g),.008));
        float leaf=smoothstep(.62,1.,g)*lg;
        if(upper&&leaf>.001){
            vec2 q=(wp-e)/vec2(.25-.025*h,.185);
            float d=(length(q)-sqrt(leaf))*.185;
            d+=(leafField-.46)*.085;
            crownDistance=min(crownDistance,d);
            canopy=max(canopy,lsInk(d,aa)*leaf);
        }
        float rootG=smoothstep(.05+h*.06,.43+h*.11,t);
        vec2 rb=base+vec2(side*(.11+.12*h),-.105-.06*sin(k*2.3)),re=base+vec2(side*(.26+.50*h),-.22-.22*(1.-h)+.035*sin(k*4.));
        if(lower)roots=min(roots,lsGrow(p,base,rb,re,rootG,.018*(1.-.35*h)));
        vec2 fork=rb+vec2(side*(.08+.06*sin(k)),-.16+.03*cos(k));if(lower)roots=min(roots,lsGrow(p,rb,mix(rb,fork,.6),fork,smoothstep(.5,1.,rootG),.007));
    }
    // Root cross-sections and differentiated sunlit upper edges.
    float rlight=lsInk(roots+.004,aa);vec3 rootCol=mix(vec3(.16,.068,.022),vec3(.40,.20,.060),rlight);
    c=mix(c,rootCol,lsInk(roots,aa)*soil*treeOpacity);
    float crust=exp(-abs(p.y-horizon)*65.);
    c+=crust*mix(vec3(.046,.022,.009),vec3(.095,.16,.025),life);
    float crown=smoothstep(.91,1.,tg)*smoothstep(.55,.80,t)*lg;
    vec2 apex=(wp-vec2(.025,.65))/vec2(.22,.18);
    float cd=(length(apex)-sqrt(max(crown,0.)))*.18+(leafField-.46)*.085;
    if(upper&&crown>.001){crownDistance=min(crownDistance,cd);canopy=max(canopy,lsInk(cd,aa)*crown);}
    vec2 lp=wp*vec2(65.,83.);vec2 cell=floor(lp),f=fract(lp)-.5;
    float h=0.,leafMark=0.;if(canopy>.001){h=h2(cell);leafMark=1.-smoothstep(.20,.48,length(rot((h-.5)*2.)*f*vec2(.75,1.5)));}
    float lit=sat(.58-p.x*.45+p.y*.36+leafField*.65);
    vec3 foliage=mix(vec3(.012,.075,.025),vec3(.17,.37,.038),lit);
    foliage*=.67+.55*leafField+.23*leafMark;
    foliage+=vec3(.14,.12,.017)*exp(-abs(crownDistance)*30.)*lit;
    float bark=lsInk(wood,aa)*(1.-soil)*treeOpacity;float grain=upper?noise2(wp*vec2(82.,13.)):.45;
    c=mix(c,vec3(.065,.026,.009)+vec3(.16,.085,.026)*grain,bark);
    c=mix(c,foliage,canopy*(1.-soil)*.95*treeOpacity);
    // Sparse, rooted grass appears only in the renewal phase.
    if(abs(p.y-horizon)<.09){
        float cellX=floor(p.x*45.);float x=fract(p.x*45.)-.5;
        float rn=h2(vec2(cellX,17.));float bladeH=(.025+.045*rn)*life;
        float y=p.y-horizon;
        float blade=1.-smoothstep(.045,.13,abs(x-.20*sin(y*22.+rn*5.+uTime)));
        blade*=smoothstep(0.,aa,y)*(1.-smoothstep(bladeH-aa,bladeH+aa,y))*step(.34,rn);
        c=mix(c,vec3(.08,.17,.018)+vec3(.09,.08,.01)*rn,blade*life);
    }
    // The mature tree releases a seed; dissolve the scene, not reverse growth.
    float fall=smoothstep(.865,.986,t);
    float flight=smoothstep(.865,.887,t)*(1.-smoothstep(.986,1.,t));
    vec2 seedPos=vec2(.28*(1.-fall)+.035*sin(fall*PI*3.)*(1.-fall),mix(.55,-.305,fall));
    vec2 falling=rot(-.5+sin(fall*PI*4.)*.55)*(p-seedPos);
    float fd=(length(falling/vec2(.036,.019))-1.)*.019;
    c=mix(c,vec3(.86,.44,.075),lsInk(fd,aa)*flight);
    float seedLife=(1.-smoothstep(.10,.25,t))+smoothstep(.986,1.,t);
    vec2 sp=rot(-.5)*(p-vec2(0.,-.305));float sd=(length(sp/vec2(.048,.027))-1.)*.027;
    c=mix(c,vec3(.72,.38,.075),lsInk(sd,aa)*sat(seedLife));c+=vec3(.24,.10,.014)*exp(-dot(sp,sp)*180.)*sat(seedLife);
    c*=1.-.22*smoothstep(.5,2.4,dot(p,p));
    color=vec4(tone(c),1.);
}
