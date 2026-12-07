// Organic nacre laminae with thin-film color, platelet seams and a traveling pearlescent sheen.
void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=uvp(pixel);
    float aspect=uResolution.x/uResolution.y;
    float fit=min(1.,aspect*1.58);
    p/=max(.5,fit);
    vec2 q=rot(.28)*p;
    vec2 center=aspect>1.15?vec2(-.20,.012):vec2(0.);
    vec2 d=(q-center)*vec2(.88,1.12);
    float r=length(d);
    float a=atan(d.y,d.x);
    float cycle=6.28318*uTime/max(1.,uDuration);

    float edgeNoise=noise2(vec2(cos(a),sin(a))*5.)-.5;
    float shellR=.865+.020*sin(a*4.+.35)+.010*sin(a*7.-1.1)+.004*edgeNoise;
    float field=fb(q*3.2)-.5;
    float warp=r+.038*sin(a*3.+r*6.)*smoothstep(0.,.18,r)+.015*sin(a*8.-r*15.)+.010*field;
    float layer=warp*22.+.20*sin(a*3.)+.06*sin(a*10.);
    float f=fract(layer);
    float ridge=exp(-pow((f-.49)/.17,2.));
    float groove=exp(-pow((f-.95)/.075,2.));
    float shell=1.-smoothstep(shellR-.006,shellR+.010,r);

    float row=floor(layer);
    float column=a*34.+mod(row,2.)*.5+.12*sin(row*1.7+a*2.);
    float cell=fract(column);
    float seamDistance=min(cell,1.-cell);
    float seam=1.-smoothstep(.010,.045,seamDistance);
    float platelet=h2(vec2(row,floor(column)));

    vec2 radial=normalize(d+vec2(.0001));
    float facing=abs(dot(radial,normalize(vec2(.42,.91))));
    float grazing=pow(1.-facing,1.35);
    float filmPhase=layer*.125+platelet*.12+grazing*.27+.045*sin(a*2.+cycle);
    vec3 spectral=.5+.5*cos(6.28318*(filmPhase*vec3(1.,1.20,1.36)+vec3(0.,.07,.14)));
    vec3 filmColor=vec3(.38,.45,.53)+(spectral-.5)*vec3(.34,.28,.36);
    float warmth=.18+.16*(.5+.5*sin(row*.8));
    filmColor=mix(filmColor,vec3(.62,.47,.37),warmth);
    vec3 mineral=mix(vec3(.11,.15,.17),vec3(.52,.39,.31),smoothstep(.06,.90,f));
    vec3 c=mix(mineral,filmColor,ridge*.82);
    c+=(spectral-.5)*ridge*vec3(.075,.060,.085);
    c-=vec3(.034,.027,.024)*groove;

    c*=.94+.09*platelet;
    c-=vec3(.022,.028,.032)*seam*.58;
    float stria=.5+.5*sin(a*162.+layer*2.3+field*3.);
    c*=.975+.025*stria;
    float fineGrain=noise2(q*52.);
    c*=.972+.028*fineGrain;

    vec3 normal=normalize(vec3(-dFdx(warp)*24.,-dFdy(warp)*24.,1.));
    vec3 viewDir=vec3(0.,0.,1.);
    vec3 lightDir=normalize(vec3(-.45,.68,.86));
    vec3 halfDir=normalize(viewDir+lightDir);
    float diffuse=.76+.24*max(0.,dot(normal,lightDir));
    float specular=pow(max(0.,dot(normal,halfDir)),34.);
    float fresnel=pow(1.-max(0.,dot(normal,viewDir)),4.);
    c*=diffuse;
    c+=vec3(1.,.88,.76)*specular*.19;
    c+=filmColor*fresnel*.09;

    float sweepAxis=dot(q,normalize(vec2(-.68,.42)));
    float sweepPosition=.12+.25*sin(cycle);
    float sweep=exp(-pow((sweepAxis-sweepPosition)/.145,2.));
    float glint=pow(.5+.5*cos(layer*.42+a*1.8-cycle*2.0),5.);
    float flowing=.5+.5*sin(layer*.9+a*1.5-cycle);
    c+=vec3(.25,.34,.42)*sweep*(.55+grazing)*.46;
    c+=vec3(.72,.78,.86)*glint*.095;
    c+=filmColor*ridge*flowing*.03;

    float calciteBand=smoothstep(shellR-.12,shellR-.078,r)*(1.-smoothstep(shellR-.016,shellR+.004,r));
    vec3 calcite=vec3(.58,.46,.36)+(spectral-.5)*vec3(.05,.035,.04);
    c=mix(c,calcite,calciteBand*.70);
    float innerLip=exp(-abs(r-(shellR-.058))*72.);
    float outerLip=exp(-abs(r-shellR)*118.);
    c+=vec3(.18,.13,.10)*innerLip*.34;
    c+=vec3(.97,.81,.62)*outerLip*.68;

    float core=1.-smoothstep(.065,.235,r);
    vec3 coreColor=vec3(.31,.38,.43)+(spectral-.5)*.14;
    c=mix(c,coreColor,core*.56);
    vec2 speckCell=floor(q*vec2(24.,20.));
    vec2 speckUv=fract(q*vec2(24.,20.))-.5;
    float inclusion=step(.988,h2(speckCell))*exp(-dot(speckUv,speckUv)*92.);
    c+=vec3(.34,.42,.46)*inclusion*.24;

    vec3 bg=vec3(.008,.014,.024)+vec3(.025,.036,.050)*exp(-dot(p,p)*.6);
    float halo=exp(-pow((length(q-center)-1.05)/.32,2.));
    bg+=vec3(.018,.030,.040)*halo;
    float shadow=exp(-pow((r-shellR-.045)/.052,2.));
    bg-=vec3(.006,.009,.012)*shadow;
    c=mix(bg,c,shell);
    color=vec4(clamp(c,0.,1.),1.);
}
