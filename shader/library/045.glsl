// The Four Seasons — P03: final seasonal storybook landscape
// Source-faithful single-pass GLSL ES 3.00. No additional host helpers or uniforms.
float seasonDistance(float y,float center){return abs(fract(y-center+.5)-.5);}
vec4 seasonWeights(float y){
    vec4 w=vec4(exp(-104.*seasonDistance(y,.25)*seasonDistance(y,.25)),
                exp(-104.*seasonDistance(y,.50)*seasonDistance(y,.50)),
                exp(-104.*seasonDistance(y,.75)*seasonDistance(y,.75)),
                exp(-104.*seasonDistance(y,0.)*seasonDistance(y,0.)));
    return w/max(dot(w,vec4(1.)),.0001);
}
vec3 seasonal(vec4 w,vec3 spring,vec3 summer,vec3 autumn,vec3 winter){return spring*w.x+summer*w.y+autumn*w.z+winter*w.w;}
float stroke(vec2 p,vec2 a,vec2 b,float r,float aa){return 1.-smoothstep(r-aa,r+aa,seg(p,a,b));}
float ridgeFar(float x){return -.105+.145*exp(-pow((x+.56)*2.7,2.))+.115*exp(-pow((x-.42)*3.0,2.))+.035*sin(x*8.0+.7);}
float ridgeMid(float x){return -.235+.052*sin(x*3.1-1.1)+.025*sin(x*7.3+.4);}
float ridgeFront(float x){return -.485+.055*sin(x*3.0-1.15)+.022*sin(x*8.0+.65);}
void mainImage(out vec4 color,in vec2 px){
    vec2 p=uvp(px);
    float aa=2.0/max(1.,min(uResolution.x,uResolution.y));
    float aspect=uResolution.x/uResolution.y;
    float time=uTime;
    float year=fract(time/max(uDuration,.001));
    vec4 sw=seasonWeights(year);
    float spring=sw.x,summer=sw.y,autumn=sw.z,winter=sw.w;
    float wind=time*.20;
    float detailQuality=mix(.72,1.,clamp(uQuality,0.,1.));
    float nx=p.x/max(aspect,.001);
    float terrainNoise=noise2(p*vec2(64.,74.)+vec2(time*.002,3.));

    // Sky gradient, sun haze and wind-shaped cloud wisps.
    vec3 skyTop=seasonal(sw,vec3(.12,.34,.53),vec3(.045,.23,.48),vec3(.23,.17,.27),vec3(.055,.13,.26));
    vec3 skyNear=seasonal(sw,vec3(.88,.73,.66),vec3(.72,.82,.83),vec3(.96,.55,.31),vec3(.44,.59,.74));
    vec3 scene=mix(skyNear,skyTop,smoothstep(-.24,1.05,p.y));
    vec2 sunPos=vec2(-.78*aspect,.82);
    float sunD=length(p-sunPos);
    vec3 sunColor=seasonal(sw,vec3(1.,.78,.66),vec3(1.,.89,.66),vec3(1.,.59,.31),vec3(.82,.91,1.));
    scene+=sunColor*(.20*exp(-sunD*sunD*4.2)+.54*(1.-smoothstep(.062,.079,sunD)));
    float cloudNoise=noise2(vec2(p.x*1.75+time*.008,p.y*3.1+4.7));
    float cloudBand=1.-smoothstep(.045,.30,abs(p.y-.43));
    float cloudMask=smoothstep(.59,.78,cloudNoise)*cloudBand;
    scene=mix(scene,seasonal(sw,vec3(.98,.88,.82),vec3(.90,.96,.98),vec3(1.,.78,.58),vec3(.78,.88,.98)),cloudMask*.42);
    float cloudEdge=smoothstep(.72,.86,cloudNoise)*cloudBand;
    scene=mix(scene,vec3(1.),cloudEdge*.12);

    // Three distinct terrain planes add distance without competing with the tree.
    float farH=ridgeFar(nx);
    float farMask=1.-smoothstep(farH-aa,farH+aa,p.y);
    vec3 farColor=seasonal(sw,vec3(.40,.56,.58),vec3(.28,.47,.55),vec3(.52,.39,.36),vec3(.40,.55,.68));
    scene=mix(scene,farColor,farMask);
    float midH=ridgeMid(nx);
    float midMask=1.-smoothstep(midH-aa,midH+aa,p.y);
    vec3 midColor=seasonal(sw,vec3(.27,.53,.38),vec3(.19,.45,.32),vec3(.51,.34,.21),vec3(.53,.63,.70));
    scene=mix(scene,midColor*(.94+.10*terrainNoise),midMask);
    float groundH=ridgeFront(nx);
    float groundMask=1.-smoothstep(groundH-aa,groundH+aa,p.y);
    vec3 groundColor=seasonal(sw,vec3(.25,.51,.26),vec3(.17,.40,.21),vec3(.54,.29,.14),vec3(.81,.88,.93));
    groundColor*=.94+.12*terrainNoise;
    scene=mix(scene,groundColor,groundMask);
    float pathCenter=.035*sin(p.y*2.4+.5);
    float pathWidth=mix(.19,.045,smoothstep(-1.,-.34,p.y));
    float pathMask=groundMask*(1.-smoothstep(pathWidth-aa,pathWidth+aa,abs(p.x-pathCenter)));
    vec3 pathColor=seasonal(sw,vec3(.49,.39,.28),vec3(.43,.34,.25),vec3(.42,.27,.17),vec3(.66,.72,.78));
    scene=mix(scene,pathColor,pathMask*.16);


    // Broad, irregular crown made from overlapping leaf clusters.
    float crown=0.;
    crown=max(crown,1.-smoothstep(.91,1.05,length((p-vec2(-.245,.345))/vec2(.205,.205))));
    crown=max(crown,1.-smoothstep(.91,1.05,length((p-vec2(-.155,.505))/vec2(.225,.205))));
    crown=max(crown,1.-smoothstep(.91,1.05,length((p-vec2(.015,.565))/vec2(.225,.205))));
    crown=max(crown,1.-smoothstep(.91,1.05,length((p-vec2(.205,.49))/vec2(.215,.205))));
    crown=max(crown,1.-smoothstep(.91,1.05,length((p-vec2(.265,.335))/vec2(.185,.19))));
    crown=max(crown,1.-smoothstep(.91,1.05,length((p-vec2(-.015,.345))/vec2(.275,.225))));
    float edgeWarp=(terrainNoise-.5)*.11;
    crown*=.88+.12*smoothstep(.18,.78,terrainNoise+edgeWarp);
    float foliage=.018*winter+.96*spring+1.0*summer+.88*autumn;
    float leafNoise=terrainNoise;
    vec3 leafBase=seasonal(sw,vec3(.43,.57,.31),vec3(.12,.38,.15),vec3(.75,.29,.055),vec3(.52,.66,.76));
    vec3 leafLit=seasonal(sw,vec3(.98,.69,.76),vec3(.46,.69,.23),vec3(1.,.68,.18),vec3(.87,.94,1.));
    vec3 leafShade=seasonal(sw,vec3(.22,.43,.23),vec3(.085,.29,.14),vec3(.53,.22,.07),vec3(.38,.51,.62));
    float leafShadeMask=smoothstep(.28,.78,leafNoise);
    float leafMass=crown*foliage;
    scene=mix(scene,leafShade,leafMass*(.16+.13*(1.-leafShadeMask)));
    scene=mix(scene,leafBase,leafMass*(.78+.10*leafShadeMask));
    float fleckNoise=leafNoise;
    float flecks=crown*foliage*smoothstep(.66,.82,fleckNoise);
    scene=mix(scene,leafLit,flecks*.66);
    float blossoms=crown*spring*smoothstep(.69,.84,fleckNoise);
    scene=mix(scene,vec3(1.,.77,.81),blossoms*.72);
    float autumnGold=crown*autumn*smoothstep(.53,.71,leafNoise);
    scene=mix(scene,vec3(.99,.55,.14),autumnGold*.28);
    // Individual leaf clusters break up the crown into readable, wind-touched forms.
    for(int i=0;i<4;i++){
        float fi=float(i);
        float hx=h2(vec2(fi,1.73)),hy=h2(vec2(fi,5.91));
        float cx=(hx-.5)*.55+sin(time*.42+fi)*.003;
        float cy=.315+hy*.34+cos(time*.37+fi*1.4)*.003;
        float inside=1.-smoothstep(.88,1.18,length(vec2(cx/.33,(cy-.46)/.34)));
        float r=.026+.016*hy;
        float d=length(vec2((p.x-cx)/r,(p.y-cy)/(r*.82)));
        float clump=(1.-smoothstep(.50,1.08,d))*inside*foliage;
        vec3 clumpColor=mix(leafBase,leafLit,.18+.60*hx);
        scene=mix(scene,clumpColor,clump*.92);
        float blossomCore=(1.-smoothstep(.18,.62,d))*inside*spring*step(.30,hx);
        scene=mix(scene,vec3(1.,.69,.79),blossomCore*.94);
        float autumnCore=(1.-smoothstep(.20,.62,d))*inside*autumn*step(.45,hy);
        scene=mix(scene,vec3(1.,.52,.09),autumnCore*.68);
    }

    // Natural branching: curved trunk sections and staggered, tapered limbs.
    float branchInk=0.;
    float sway=sin(time*.46)*.008;
    vec2 trunkA=vec2(0.,-.54),trunkB=vec2(.009+sway*.25,-.25),trunkC=vec2(-.006+sway*.6,.08),trunkD=vec2(.012+sway,.48);
    branchInk=max(branchInk,stroke(p,trunkA,trunkB,.022,aa));
    branchInk=max(branchInk,stroke(p,trunkB,trunkC,.018,aa));
    branchInk=max(branchInk,stroke(p,trunkC,trunkD,.013,aa));
    for(int i=0;i<3;i++){
        float f=float(i);
        float y=-.025+f*.112;
        float reach=.17+f*.041;
        for(int side=-1;side<=1;side+=2){
            float s=float(side);
            float jitter=(noise2(vec2(f*2.3,s+3.))-0.5)*.035;
            vec2 start=vec2(sway*.55,y);
            vec2 joint=vec2(s*(.052+f*.007)+jitter,y+.065);
            vec2 tip=vec2(s*reach+jitter+sway,y+.18-f*.008);
            branchInk=max(branchInk,stroke(p,start,tip,.0085-f*.0008,aa));
        }
    }
    vec3 bark=mix(vec3(.14,.068,.043),vec3(.34,.19,.105),smoothstep(-.02,.035,p.x));
    float branchVisibility=.56+.44*winter;
    scene=mix(scene,bark,branchInk*branchVisibility);
    scene=mix(scene,vec3(.82,.91,1.),branchInk*winter*.22);
    float trunk=stroke(p,trunkA,trunkB,.024,aa);
    trunk=max(trunk,stroke(p,trunkB,trunkC,.019,aa));
    trunk=max(trunk,stroke(p,trunkC,trunkD,.014,aa));
    trunk=max(trunk,stroke(p,vec2(-.055,-.49),vec2(0.,-.39),.009,aa));
    trunk=max(trunk,stroke(p,vec2(.055,-.49),vec2(0.,-.39),.009,aa));
    scene=mix(scene,bark,trunk);
    scene+=vec3(.075,.046,.025)*trunk*(leafNoise-.4);

    // Windborne seasonal details: snow, blossom petals, summer pollen and autumn leaves.
    vec3 driftColor=vec3(0.); float drift=0.;
    for(int i=0;i<8;i++){
        float fi=float(i);
        float hx=h2(vec2(fi,3.17)),hy=h2(vec2(fi,8.41));
        float x=mod(hx*2.*aspect+time*(.055+.045*hx)+sin(time*.68+fi*1.7)*.045+aspect,2.*aspect)-aspect;
        float y=.84-mod(hy*1.8+time*(.12+.10*hx),1.9);
        vec2 q=p-vec2(x,y);
        float r=.0075+.0065*hy;
        vec2 leafQ=rot(time*.34+fi*2.1)*q;
        float snow=(1.-smoothstep(r*.42,r,length(q)))*winter;
        float petal=(1.-smoothstep(r*.42,r,length(vec2(leafQ.x*1.35,leafQ.y*.72))))*spring;
        float leaf=(1.-smoothstep(r*.45,r,length(vec2(leafQ.x*1.65,leafQ.y*.60))))*autumn;
        float pollen=(1.-smoothstep(r*.25,r*.60,length(q)))*summer*.18;
        drift+=snow+petal+leaf+pollen;
        driftColor+=vec3(.86,.95,1.)*snow+vec3(1.,.72,.79)*petal+vec3(.98,.46,.12)*leaf+vec3(1.,.84,.48)*pollen;
    }
    scene+=driftColor*.84;

    // Ground texture and seasonal accents, with reduced detail at standard quality.
    float groundDetail=leafNoise;
    float snowSpark=groundMask*winter*smoothstep(.77,.90,groundDetail);
    scene+=vec3(.17,.21,.24)*snowSpark;
    float springBloom=groundMask*spring*smoothstep(.80,.91,groundDetail);
    scene=mix(scene,vec3(.96,.74,.73),springBloom*.52);
    float autumnLitter=groundMask*autumn*smoothstep(.62,.78,groundDetail);
    scene=mix(scene,vec3(.91,.39,.10),autumnLitter*.43);
    float summerGrass=groundMask*summer*smoothstep(.25,.44,groundDetail)*detailQuality;
    scene+=vec3(.035,.085,.025)*summerGrass;

    float vignette=1.-.10*smoothstep(.55,1.58,length(vec2(nx,p.y*.94)));
    color=vec4(tone(scene*vignette),1.);
}