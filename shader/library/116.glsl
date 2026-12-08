// Tidal Reedbed — a quiet estuary at sunset, with wind-bent reeds and broken tidal reflections.
float trHill(float x,float layer){
    float f=2.1+layer*1.75;
    float broad=.024*sin(x*f+layer*1.6);
    float shoulder=.014*sin(x*(f*2.35)+layer*2.7);
    float bank=(noise2(vec2(x*(3.0+layer*1.9),layer*4.3))-.5)*.032;
    return .552+(2.0-layer)*.014+broad+shoulder+bank;
}
void mainImage(out vec4 color,in vec2 pixel){
    vec2 uv=pixel/uResolution;
    float aspect=uResolution.x/uResolution.y;
    float x=(uv.x-.5)*aspect;
    float y=uv.y;
    float t=uTime;
    float tide=.0028*sin(t*.095)+.0012*sin(t*.23);
    float horizon=.584+tide*.18;
    float waterline=.535+tide;

    // Warm horizon scattering falls into a cool, blue-green evening sky.
    float skyY=clamp((y-horizon)/(1.0-horizon),0.0,1.0);
    vec3 c=mix(vec3(.98,.55,.30),vec3(.34,.36,.43),smoothstep(.0,.52,skyY));
    c=mix(c,vec3(.065,.16,.245),smoothstep(.42,1.0,skyY));
    float sunD=length(vec2((x-.135)*.94,(y-.700)*1.04));
    c+=vec3(.43,.19,.065)*exp(-sunD*8.0);
    c+=vec3(.12,.045,.018)*exp(-sunD*2.4);
    c=mix(c,vec3(1.0,.87,.65),1.0-smoothstep(.060,.064,sunD));

    // Layered cloud filaments use warped FBM instead of a repeated noise grid.
    vec2 cloudDomain=vec2(x*2.0+t*.006,(y-horizon)*5.0);
    float cloudWarp=fb(cloudDomain);
    float cloudFine=noise2(vec2(x*4.6-t*.011,(y-horizon)*10.0+4.7));
    float cloud=smoothstep(.45,.70,cloudWarp*.72+cloudFine*.28);
    cloud*=smoothstep(.035,.25,skyY)*(1.0-smoothstep(.87,1.0,skyY));
    float cloudLit=smoothstep(.57,.80,noise2(vec2(x*3.3+t*.008,(y-horizon)*8.2+7.1)));
    vec3 cloudColor=mix(vec3(.27,.26,.34),vec3(.88,.53,.38),cloudLit);
    c=mix(c,cloudColor,cloud*.38);
    c+=vec3(.14,.055,.026)*exp(-abs(y-.592)*16.0);
    float highStreak=noise2(vec2(x*6.1+t*.012,skyY*15.0+noise2(vec2(x*2.0,skyY*4.0))*.45));
    float streakMask=smoothstep(.57,.78,highStreak)*smoothstep(.22,.48,skyY)*(1.0-smoothstep(.80,.98,skyY));
    c=mix(c,vec3(.61,.43,.40),streakMask*.17);

    // Three overlapping island ridges create atmospheric depth without hiding the waterline.
    for(int i=0;i<3;i++){
        float k=float(i);
        float ridge=trHill(x,k);
        float land=1.0-smoothstep(ridge-.0025,ridge+.0025,y);
        vec3 hill=mix(vec3(.43,.31,.36),vec3(.065,.14,.15),k/2.0);
        hill+=vec3(.045,.024,.012)*exp(-abs(y-ridge)*29.0);
        c=mix(c,hill,land);
    }


    // A depth-aware water surface: long swells, cross-ripples, Fresnel sheen and solar glints.
    if(y<waterline){
        float depth=clamp((waterline-y)/waterline,0.0,1.0);
        float d=pow(depth,.76);
        float warp=noise2(vec2(x*3.4+t*.018,d*8.0+1.8))*2.0-1.0;
        float phaseA=d*28.0+x*4.2+t*.39+warp*2.0;
        float phaseB=d*63.0+x*10.0-t*.68+sin(x*4.3+t*.17)*.75;
        float phaseC=d*116.0+x*17.0+t*.92+warp*4.0;
        float swell=sin(phaseA);
        float cross=sin(phaseB);
        float fine=sin(phaseC);
        float fresnelTerm=.12+.70*pow(1.0-d,1.18);
        vec3 reflected=mix(vec3(.91,.50,.29),vec3(.11,.19,.20),d);
        vec3 deep=mix(vec3(.095,.16,.15),vec3(.018,.060,.072),d);
        vec3 water=mix(deep,reflected,fresnelTerm);
        water+=vec3(.022,.062,.061)*(swell*.5+.5)*(.20+.42*d);
        float longRidge=pow(max(0.0,.5+.5*cos(phaseA*1.7+warp)),18.0);
        float crossRidge=pow(max(0.0,.5+.5*cos(phaseB+warp*1.7)),21.0);
        float fineRidge=pow(max(0.0,.5+.5*cos(phaseC)),25.0)*mix(.35,1.0,clamp(uQuality,0.0,1.0));
        float brokenLines=noise2(vec2(x*11.0+d*2.0,t*.045+3.0));
        water+=vec3(.13,.22,.19)*longRidge*(.035+.10*d);
        water+=vec3(.09,.17,.16)*crossRidge*(.035+.13*d)*(.35+.65*brokenLines);
        water+=vec3(.17,.25,.21)*fineRidge*(.018+.075*d);
        float sunColumn=exp(-abs(x-.135)/(.016+d*.078));
        float broken=pow(max(0.0,.5+.5*sin(phaseA*1.18+cross*.78+warp*2.6)),10.0);
        float glint=pow(max(0.0,.5+.5*cos(phaseB*.81+warp*3.0)),16.0);
        float reflection=sunColumn*(.12+.70*broken+.18*glint)*(.18+.82*d);
        water+=vec3(1.0,.55,.29)*reflection*1.02;
        float scattered=pow(max(0.0,.5+.5*cos(phaseC+cross*.42)),22.0);
        water+=vec3(.42,.52,.43)*scattered*(.012+.065*d);
        float shoreSheen=exp(-pow((d-.94)*17.0,2.0));
        water+=vec3(.055,.085,.065)*shoreSheen*(.25+.75*noise2(vec2(x*15.0,t*.06)));
        float siltEdge=exp(-pow(depth*95.0,2.0))*(.35+.65*noise2(vec2(x*19.0,t*.035+4.0)));
        water+=vec3(.075,.082,.060)*siltEdge*.32;
        c=water;
    }

    // Mud and low sedge remain a narrow foreground frame, not a black lower block.
    float bank=.021+.012*(noise2(vec2(x*8.0,2.7))-.5);
    float bankMask=1.0-smoothstep(bank-.005,bank+.008,y);
    vec3 mud=vec3(.016,.038,.034)+vec3(.026,.019,.010)*noise2(vec2(x*10.0,3.0));
    c=mix(c,mud,bankMask);

    // Four staggered reed planes. Jitter, variable spacing and gust phase prevent mechanical rows.
    for(int layer=0;layer<4;layer++){
        if(uQuality<.5&&layer==3)break;
        float k=float(layer)/3.0;
        float density=mix(5.8,14.5,k);
        float offset=float(layer)*2.61;
        float cell=x*density+offset;
        float id=floor(cell);
        float rnd=h2(vec2(id,float(layer)*17.3));
        float jitter=(h2(vec2(id+19.0,float(layer)*7.1))-.5)*.66;
        float root=(id+.5+jitter-offset)/density;
        float base=mix(.475,.052,k)+(.5-rnd)*mix(.018,.042,k);
        float height=mix(.11,.53,k)*(.62+.67*rnd);
        float v=(y-base)/height;
        float valid=step(0.0,v)*step(v,1.075);
        float gust=.25*sin(t*.70+id*.12+float(layer)*.91+x*1.25)
                  +.082*sin(t*1.62+id*.29-float(layer)*.53)
                  +.036*sin(t*.24+id*.041+float(layer)*1.9);
        float bend=gust*pow(clamp(v,0.0,1.0),1.72);
        float qx=(x-root)*density-bend;
        float stemWidth=mix(.009,.016,k);
        float stemD=abs(qx)-stemWidth;
        float stemAA=max(fwidth(stemD),.0025);
        float stem=1.0-smoothstep(-stemAA,stemAA,stemD);
        float leaves=0.0;
        float veins=0.0;
        for(int j=0;j<3;j++){
            float jj=float(j);
            float anchor=.25+jj*.225+.035*(rnd-.5);
            float r=clamp((v-anchor)/.34,0.0,1.0);
            float side=mod(id+jj+float(layer),2.0)<1.0?-1.0:1.0;
            float curve=side*(.085+.27*r+.050*sin(r*PI));
            float width=.205*sin(PI*r)*(1.0-.34*r);
            float bladeD=abs(qx-curve)-width;
            float bladeAA=max(fwidth(bladeD),.003);
            float blade=1.0-smoothstep(-bladeAA,bladeAA,bladeD);
            blade*=step(anchor,v)*step(v,anchor+.34);
            leaves=max(leaves,blade);
            float vein=1.0-smoothstep(.002,.007,abs(qx-curve*.52));
            vein*=step(anchor,v)*step(v,anchor+.34);
            veins=max(veins,vein);
        }
        float headD=length(vec2(qx*1.1,(v-.93)*.55));
        float headAA=max(fwidth(headD),.003);
        float head=(1.0-smoothstep(.045-headAA,.073+headAA,headD))*step(.82,v)*step(v,1.075);
        float awns=0.0;
        for(int j=0;j<3;j++){
            float a=(float(j)-1.0)*.028;
            float awnD=seg(vec2(qx,v),vec2(0.0,.88),vec2(a,.995+abs(a)*.7));
            awns+=exp(-awnD*115.0)*step(.86,v)*step(v,1.075);
        }
        float mask=max(stem,max(leaves,max(head,awns)))*valid;
        float cluster=.35+.65*noise2(vec2(root*6.0,float(layer)*2.8));
        float gap=smoothstep(.02,.18,h2(vec2(id,float(layer)+25.0)));
        mask*=cluster*gap;
        // Preserve a small open window around the sun and its reflection in the distant planes.
        float sunWindow=1.0-.86*exp(-pow((x-.135)/.095,2.0))*exp(-pow((y-.700)/.11,2.0));
        float reflectionWindow=1.0-.34*exp(-pow((x-.135)/(.045+.035*k),2.0))*smoothstep(.49,.24,y);
        mask*=mix(sunWindow*reflectionWindow,1.0,k*.42);
        vec3 reed=mix(vec3(.27,.30,.23),vec3(.018,.045,.042),k);
        reed=mix(reed,vec3(.52,.34,.19),head*.78);
        float sunSide=sign(.135-root);
        float rim=exp(-abs(qx-sunSide*.018)*38.0)*smoothstep(.34,1.0,k)*.24;
        reed+=vec3(.22,.115,.045)*rim;
        reed+=vec3(.055,.052,.027)*veins*valid*gap*.36;
        c=mix(c,reed,clamp(mask,0.0,1.0));
    }

    // Subtle marsh grain and a restrained optical vignette.
    float foreground=1.0-smoothstep(.016,.085,y);
    float groundGrain=noise2(vec2(x*16.0,y*27.0));
    c=mix(c,c*vec3(.58,.61,.51)+vec3(.014,.017,.011)*groundGrain,foreground*.34);
    float vignette=1.0-.105*smoothstep(.34,1.72,length(vec2(x*.45,(y-.54)*.76)));
    c*=vignette;
    color=vec4(clamp(c,0.0,1.0),1.0);
}