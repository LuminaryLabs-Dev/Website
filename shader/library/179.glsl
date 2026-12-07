// Hydrothermal Vent: a living black smoker with mineral-rich, curling plumes.
float ventBubble(vec2 p,float scale,float rise,float seed,float clock){
    vec2 q=vec2(p.x,p.y-clock*rise)*scale;
    vec2 cell=floor(q),f=fract(q)-.5;
    float h=h2(cell+seed);
    vec2 center=vec2(h2(cell+seed+2.3),h2(cell+seed+5.1))*.60-.30;
    float radius=mix(.075,.15,h2(cell+seed+8.7));
    float d=length(f-center);
    float ring=1.-smoothstep(.010,.027,abs(d-radius));
    float glint=exp(-dot(f-center+vec2(radius*.30,radius*.38),f-center+vec2(radius*.30,radius*.38))*900.);
    return (ring*.72+glint*.22)*step(.965,h);
}
void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=uvp(pixel);
    float aspect=uResolution.x/max(1.,uResolution.y);
    p.y*=clamp(aspect,.62,1.);
    float t=uTime;
    float h=p.y+.55;

    // Cold abyss, filtered surface light and restrained moving caustics.
    vec3 col=mix(vec3(.0012,.005,.012),vec3(.003,.022,.034),smoothstep(-.95,1.05,p.y));
    float beam1=exp(-pow((p.x+.72+.11*sin(p.y*2.1+t*.035))*3.2,2.));
    float beam2=exp(-pow((p.x-.92+.07*sin(p.y*2.7-t*.028))*4.0,2.));
    col+=vec3(.007,.037,.050)*(beam1*.36+beam2*.17)*smoothstep(-.05,.98,p.y);
    float caustic=.5+.5*cos(p.x*7.4+sin(p.y*4.2+t*.075)*1.7);
    caustic*=.5+.5*cos(p.x*11.7-sin(p.y*5.4-t*.06)*1.2);
    col+=vec3(.010,.047,.057)*pow(max(0.,caustic),7.)*smoothstep(.0,.95,p.y);

    // A bounded volume: coherent lateral curl, turbulent billows and extinction.
    vec3 volume=vec3(0.);
    float trans=1.;
    int steps=int(mix(10.,16.,uQuality));
    float ds=1.22/float(steps);
    for(int i=0;i<16;i++){
        if(i>=steps||trans<.012)break;
        float z=(float(i)+.5)*ds;
        float center=.043*sin(h*4.3-t*.72+z*2.3)+.026*sin(h*8.6+t*.38+z*4.4);
        float width=.048+.226*smoothstep(-.02,1.0,h);
        float n=noise3(vec3(p.x*8.0+z*1.3+t*.055,h*4.0-t*.56,z*4.1+t*.26));
        float curl=sin(h*6.2-z*4.1+t*1.02+n*5.6);
        float lateral=(p.x-center)/width+(n-.5)*.38+curl*.085;
        float radius=.69+.55*n;
        float profile=1.-smoothstep(radius,radius+.43,abs(lateral));
        float fold=.5+.5*sin(lateral*6.1+h*7.8+z*2.8-t*.96+n*5.0);
        float topHeight=1.19+.105*sin(p.x*5.1-t*.31)+.055*sin(p.x*12.3+t*.57);
        float envelope=smoothstep(-.035,.135,h)*(1.-smoothstep(topHeight,topHeight+.27,h));
        float turbulence=smoothstep(.21,.80,n*.68+fold*.32);
        float density=envelope*profile*(.05+1.38*turbulence);
        float alpha=1.-exp(-density*ds*3.05);
        float thermal=smoothstep(.06,.84,h);
        vec3 emission=mix(vec3(.98,.32,.075),vec3(.12,.58,.63),smoothstep(.28,.94,h));
        emission=mix(emission,vec3(.28,.69,.66),thermal*.22);
        emission+=vec3(.095,.055,.018)*max(0.,1.-abs(lateral))* (1.-thermal);
        emission*=.58+.58*turbulence;
        volume+=trans*alpha*emission;
        trans*=exp(-density*ds*2.28);
    }
    col=volume+trans*col;
    float plumeAxis=.043*sin(h*4.3-t*.72)+.026*sin(h*8.6+t*.38);
    float plumeWidth=.048+.226*smoothstep(-.02,1.0,h);
    float plumeTop=1.19+.105*sin(p.x*5.1-t*.31)+.055*sin(p.x*12.3+t*.57);
    float plumeMask=exp(-pow((p.x-plumeAxis)/plumeWidth,2.)*.58)*smoothstep(-.02,.14,h)*(1.-smoothstep(plumeTop,plumeTop+.27,h));
    float filamentPhase=sin((p.x-plumeAxis)*22.+sin(p.y*5.2-t*.45)*2.1+t*.72);
    float filamentLight=pow(max(0.,.5+.5*filamentPhase),10.);
    float filamentShadow=pow(max(0.,.5-.5*filamentPhase),12.);
    col+=vec3(.014,.050,.052)*filamentLight*plumeMask;
    col*=1.-filamentShadow*plumeMask*.095;

    // A smaller off-axis smoker feeds a warm secondary wisp.
    float sideH=p.y+.52;
    float sideCenter=-.29+.024*sin(sideH*5.2-t*.48);
    float sideWidth=.045+.095*smoothstep(.0,.48,sideH);
    float sideBody=exp(-pow((p.x-sideCenter)/sideWidth,2.));
    float sideEnvelope=smoothstep(-.025,.12,sideH)*(1.-smoothstep(.42,.76,sideH));
    col+=vec3(.38,.18,.060)*sideBody*sideEnvelope*.42;

    // Basalt chimney walls, weathered strata and dark mineral fissures.
    float axis=.016*sin(p.y*8.1)+.009*sin(p.y*18.4+.3);
    float taper=mix(.248,.126,smoothstep(-.84,-.30,p.y));
    float stone=fb(p*vec2(24.,30.)+vec2(1.7,t*.009));
    float grain=noise2(p*74.+vec2(t*.012,0.));
    float warp=grain-.5;
    float chimneyD=abs(p.x-axis)-taper+.014*warp;
    float chimney=(1.-smoothstep(-.010,.012,chimneyD))*smoothstep(-.89,-.84,p.y)*(1.-smoothstep(-.316,-.265,p.y));
    float sideD=abs(p.x+.29+.014*sin((p.y+.64)*10.))-(.101-.032*smoothstep(-.80,-.48,p.y));
    float sideStack=(1.-smoothstep(-.009,.012,sideD))*smoothstep(-.845,-.80,p.y)*(1.-smoothstep(-.525,-.47,p.y));
    float crackField=stone;
    float strata=.5+.5*sin((p.y+.012*sin(p.x*12.))*61.+stone*4.3);
    float cracks=smoothstep(.83,.96,crackField)*smoothstep(.4,.82,grain);
    vec3 rock=mix(vec3(.009,.024,.032),vec3(.094,.132,.139),stone);
    rock+=vec3(.060,.034,.012)*pow(strata,10.)*(.35+.65*stone);
    rock-=vec3(.024,.031,.029)*cracks*.72;
    rock*=.84+.27*grain;

    // Sulfide-stained sediment and scattered rounded basalt fragments.
    float floorY=-.829+.015*sin(p.x*4.2)+.008*sin(p.x*13.1+.4);
    float floorMask=1.-smoothstep(floorY-.009,floorY+.009,p.y);
    float sediment=grain;
    vec3 floorColor=mix(vec3(.006,.018,.025),vec3(.044,.068,.073),sediment);
    float ore=smoothstep(.60,.88,grain)*smoothstep(-.89,-.68,p.y)*(1.-smoothstep(.40,.72,abs(p.x)));
    floorColor+=vec3(.082,.044,.012)*ore;
    float ripple=.5+.5*sin(p.x*30.+sediment*4.);
    floorColor+=vec3(.010,.008,.006)*pow(ripple,14.);
    col=mix(col,floorColor,floorMask);
    col=mix(col,rock,chimney);
    col=mix(col,rock*vec3(.87,1.02,1.04),sideStack);
    float rockAngleA=atan(p.y+.793,p.x+.43);
    float rockAngleB=atan(p.y+.801,p.x-.39);
    float rockShapeA=1.+.10*sin(rockAngleA*5.)+.045*sin(rockAngleA*9.);
    float rockShapeB=1.+.09*sin(rockAngleB*6.)+.04*sin(rockAngleB*11.);
    float boulderA=1.-smoothstep(.0,.10,length(vec2((p.x+.43)/.16,(p.y+.793)/.064))-rockShapeA);
    float boulderB=1.-smoothstep(.0,.10,length(vec2((p.x-.39)/.135,(p.y+.801)/.055))-rockShapeB);
    float boulderC=1.-smoothstep(.0,.10,length(vec2((p.x+.17)/.095,(p.y+.816)/.038))-1.);
    col=mix(col,rock*vec3(.78,.91,.96),max(max(boulderA,boulderB),boulderC)*(1.-floorMask*.12));

    // Sulfur-bright outlet lip, dark throat and heat bleeding into the stone.
    float mouthR=length(vec2(p.x/.148,(p.y+.304)/.033));
    float rim=exp(-pow((mouthR-1.)*5.5,2.));
    float opening=1.-smoothstep(.62,.94,mouthR);
    col=mix(col,vec3(.0018,.005,.008),opening*chimney);
    col+=vec3(.92,.25,.038)*rim*(.36+.25*sin(t*2.1));
    col+=vec3(.14,.060,.015)*exp(-length((p-vec2(0.,-.49))*vec2(1.15,2.35))*18.);

    // Sparse rising bubbles stay close to the active water column.
    float bubbleRegion=exp(-pow((p.x-.025*sin(p.y*3.0-t*.25))/(.16+.17*smoothstep(-.3,.85,p.y)),2.));
    bubbleRegion*=smoothstep(-.58,-.18,p.y);
    float bubbles=ventBubble(p,14.,.12,4.3,t)*bubbleRegion;
    col+=vec3(.19,.56,.60)*bubbles*.82;
    col+=vec3(.12,.32,.38)*star(p*58.+vec2(0.,-t*1.8))*.34;

    float vignette=1.-.30*smoothstep(.58,1.75,length(p*vec2(.54,.78)));
    col=max(col,vec3(0.))*vignette;
    col=pow(col/(1.+col),vec3(1./2.2));
    color=vec4(col,1.);
}
