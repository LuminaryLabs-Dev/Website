float fbLite(vec2 p){float v=0.,a=.5;for(int i=0;i<2;i++){v+=a*noise2(p);p=rot(.57)*p*2.03+7.;a*=.5;}return v;}
float fbMid(vec2 p){float v=0.,a=.5;for(int i=0;i<3;i++){v+=a*noise2(p);p=rot(.57)*p*2.03+7.;a*=.5;}return v;}
float fbTier(vec2 p){if(uQuality>.5)return fbMid(p);return fbLite(p);}
vec2 rotate2(vec2 p,float a){float c=cos(a),s=sin(a);return mat2(c,-s,s,c)*p;}
float ridged(float x){return 1.-abs(2.*x-1.);}

vec3 microWorld(vec2 p,float t){
    float r=length(p);
    float magnification=1.+.58*exp(-r*r*1.55);
    vec2 q=rotate2(p*(4.45+1.55*magnification),.045*sin(t*.19));
    vec2 base=floor(q),f=fract(q);
    float f1=10.,f2=10.;
    for(int y=-1;y<=1;y++)for(int x=-1;x<=1;x++){
        vec2 id=base+vec2(float(x),float(y));
        vec2 jitter=vec2(h2(id+3.1),h2(id+17.7))-.5;
        vec2 center=vec2(float(x),float(y))+.5+jitter*.29+.035*vec2(sin(t*.58+id.y),cos(t*.51+id.x));
        float d=length(f-center);
        if(d<f1){f2=f1;f1=d;}else if(d<f2){f2=d;}
    }
    float membrane=1.-smoothstep(.012,.086,f2-f1);
    float nucleus=exp(-pow(f1*7.8,2.));
    float organelle=exp(-pow((f1-.225)*18.,2.));
    float grain=fbTier(q*4.2+vec2(t*.035,-t*.024));
    float focus=exp(-r*r*2.7);
    float lensRim=exp(-pow((r-.52)*13.,2.));
    vec3 deep=vec3(.003,.009,.024);
    vec3 cell=mix(vec3(.014,.075,.12),vec3(.028,.28,.30),grain);
    vec3 c=mix(deep,cell,.46+.23*organelle);
    c+=vec3(.035,.43,.49)*membrane;
    c+=vec3(.10,.77,.74)*nucleus*.56;
    c+=vec3(.055,.17,.25)*organelle*.46;
    c+=vec3(.08,.29,.34)*focus*.16;
    c+=vec3(.035,.16,.23)*lensRim*.28;
    return c;
}

vec3 organicWorld(vec2 p,float t){
    vec2 q=rotate2(p*3.15,.07*sin(t*.11));
    vec2 warp=vec2(fbTier(q*1.25+vec2(t*.022,3.)),fbTier(q*1.18+vec2(-5.,-t*.019)))-.5;
    q+=warp*.5;
    float a=sin(q.x*3.25+warp.x*6.2);
    float b=cos(q.y*3.1+warp.y*5.8);
    float seam=abs(a+b);
    float network=exp(-seam*10.5);
    float branch=exp(-abs(sin(q.x*6.2+q.y*1.6)+cos(q.y*5.8-q.x*1.45))*15.);
    float tissue=smoothstep(.43,.76,fbTier(q*1.75+vec2(t*.009,0.)));
    float wave=.5+.5*sin(t*1.25-q.x*2.2-q.y*1.55);
    float pulse=pow(wave,18.)*network;
    float node=pow(max(0.,sin(q.x*2.9)*cos(q.y*2.7)),18.)*tissue;
    float depth=fbTier(q*3.2+vec2(-t*.014,4.));
    vec3 c=mix(vec3(.002,.008,.025),vec3(.045,.01,.055),tissue*.78);
    c+=vec3(.27,.035,.19)*network;
    c+=vec3(.48,.16,.32)*branch*.18;
    c+=vec3(.39,.32,.55)*pulse*.78;
    c+=vec3(.10,.48,.49)*node*.19;
    c+=vec3(.055,.15,.23)*depth*.2;
    return c;
}

float landHeight(vec2 p,float t){
    vec2 q=rotate2(p*1.65,.022*sin(t*.055));
    vec2 warp=vec2(fbTier(q*1.02+vec2(t*.006,2.)),fbTier(q*1.06+vec2(-3.,-t*.006)))-.5;
    q+=warp*.16;
    float broad=fbTier(q*1.05+vec2(t*.004,0.));
    float ridge=ridged(fbTier(q*2.25+vec2(7.,3.)));
    float detail=fbTier(q*5.3+vec2(2.,-t*.01));
    float ridgePath=q.y-.17*q.x-.23*sin(q.x*1.18+t*.012)-.08*sin(q.x*3.15)-.06*warp.y;
    float range=exp(-abs(ridgePath)*5.2);
    float riverPath=q.y+.10*q.x+.22*sin(q.x*.95+1.2)+.11*sin(q.x*2.1+q.y*.55)+.11*warp.x;
    float river=exp(-abs(riverPath)*14.)*smoothstep(.30,.72,broad);
    float raw=broad*.50+ridge*.20+range*.24+detail*.06-river*.13;
    return clamp((raw-.30)/.43,0.,1.);
}

float planetHeight(vec2 p,float t){
    vec2 q=p;
    q+=.12*(vec2(fbTier(q*1.35+vec2(t*.008,4.)),fbTier(q*1.42+vec2(-3.,-t*.006)))-.5);
    float broad=fbTier(q*1.75+vec2(t*.004,0.));
    float ridge=ridged(fbTier(q*3.9+vec2(7.,2.)));
    float detail=fbTier(q*8.1+vec2(2.,-t*.008));
    float raw=broad*.58+ridge*.28+detail*.14;
    return clamp((raw-.30)/.45,0.,1.);
}
vec3 terrainWorld(vec2 p,float t){
    float h=landHeight(p,t);
    float shore=smoothstep(.10,.20,h);
    float upland=smoothstep(.25,.42,h);
    float highland=smoothstep(.46,.62,h);
    float alpine=smoothstep(.66,.81,h);
    float snow=smoothstep(.84,.95,h);
    vec3 deepWater=vec3(.004,.025,.07);
    vec3 shallow=vec3(.018,.12,.19);
    vec3 sand=vec3(.29,.24,.14);
    vec3 grass=vec3(.13,.25,.15);
    vec3 forest=vec3(.065,.17,.12);
    vec3 stone=vec3(.34,.27,.19);
    vec3 summit=vec3(.67,.64,.54);
    vec3 c=mix(deepWater,shallow,smoothstep(.025,.16,h));
    c=mix(c,sand,shore);
    c=mix(c,grass,upland);
    c=mix(c,forest,highland*.84);
    c=mix(c,stone,alpine);
    c=mix(c,summit,snow);
    float contour=1.-smoothstep(.009,.03,abs(fract(h*19.)-.5));
    float slopeScale=min(uResolution.x,uResolution.y)*.17;
    vec3 n=normalize(vec3(-dFdx(h)*slopeScale,-dFdy(h)*slopeScale,1.));
    vec3 light=normalize(vec3(-.54,.69,.48));
    float diffuse=.24+.76*max(0.,dot(n,light));
    float slope=1.-n.z;
    float crevice=smoothstep(.16,.55,slope);
    float snowLight=smoothstep(.48,.9,dot(n,light))*snow;
    c*=diffuse*(.88+.12*h);
    c=mix(c,c*vec3(.48,.40,.32),crevice*.42);
    c+=vec3(.10,.15,.14)*contour*.18;
    c+=vec3(.34,.27,.17)*snowLight*.22;
    float river=1.-smoothstep(.008,.045,abs(h-.105));
    c=mix(c,vec3(.012,.085,.13),river*.42);
    float distanceHaze=smoothstep(.42,1.6,length(p));
    c=mix(c,vec3(.025,.055,.095),distanceHaze*.18);
    return c;
}

vec3 planetWorld(vec2 p,float t){
    float radius=.72;
    vec2 center=vec2(.10,-.025);
    vec2 pp=p-center;
    float r=length(pp/radius);
    float disk=1.-smoothstep(.994,1.006,r);
    vec3 sphereN=vec3(pp/radius,sqrt(max(0.,1.-r*r)));
    vec2 map=vec2(atan(sphereN.x,sphereN.z),asin(clamp(sphereN.y,-1.,1.)));
    map.x+=t*.052;
    float h=planetHeight(map*vec2(1.25,1.55),t*.3);
    vec3 ocean=vec3(.006,.055,.14);
    vec3 coast=vec3(.19,.27,.18);
    vec3 green=vec3(.085,.24,.17);
    vec3 ochre=vec3(.40,.31,.18);
    vec3 pale=vec3(.66,.60,.46);
    vec3 land=mix(ocean,coast,smoothstep(.10,.18,h));
    land=mix(land,green,smoothstep(.28,.45,h));
    land=mix(land,ochre,smoothstep(.62,.76,h));
    land=mix(land,pale,smoothstep(.84,.93,h));
    float cloud=fbTier(map*8.5+vec2(-t*.024,2.));
    float clouds=smoothstep(.65,.77,cloud)*.23;
    vec3 surface=mix(land,vec3(.60,.72,.78),clouds);
    vec3 light=normalize(vec3(-.52,.62,.60));
    float diffuse=.10+.90*max(0.,dot(sphereN,light));
    float spec=pow(max(0.,dot(reflect(-light,sphereN),vec3(0.,0.,1.))),52.);
    float atmosphere=pow(max(0.,1.-r),3.15);
    float rim=pow(max(0.,1.-r),8.);
    vec3 stars=vec3(1.,.83,.66)*star(p*76.)*.95+vec3(.27,.55,1.)*star(p*146.)*.52;
    float nebula=fbTier(rotate2(p*2.35,.12)+vec2(t*.004,0.));
    vec3 skyColor=vec3(.002,.005,.018)+vec3(.025,.011,.055)*smoothstep(.48,.82,nebula);
    skyColor+=vec3(.012,.032,.065)*smoothstep(.25,.75,nebula);
    skyColor+=stars;
    vec3 lit=surface*diffuse+vec3(.40,.62,.95)*spec*.72;
    lit+=vec3(.035,.12,.20)*clouds;
    vec3 c=mix(skyColor,lit,disk);
    c+=vec3(.11,.40,.78)*atmosphere*.42;
    c+=vec3(.18,.48,.82)*rim*.40;
    return c;
}

void mainImage(out vec4 color,in vec2 px){
    vec2 p=uvp(px);float t=uTime;
    float phase=fract(max(0.,uTime)/uDuration)*4.;
    float blend=smoothstep(.68,1.,fract(phase));
    vec3 c;
    if(phase<1.) c=mix(microWorld(p,t),organicWorld(p,t),blend);
    else if(phase<2.) c=mix(organicWorld(p,t),terrainWorld(p,t),blend);
    else if(phase<3.) c=mix(terrainWorld(p,t),planetWorld(p,t),blend);
    else c=mix(planetWorld(p,t),microWorld(p,t),blend);
    float aspect=uResolution.x/uResolution.y;
    vec2 edge=p/vec2(max(1.,aspect),1.);
    float vignette=1.-.28*smoothstep(.48,1.4,length(edge));
    c*=vignette;
    c+=vec3(.002,.004,.01)*(1.-smoothstep(.1,1.25,length(edge)));
    color=vec4(tone(c),1.);
}
