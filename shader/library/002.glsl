// Silk Aurora — Pass 03: sculpted silk folds, spectral edge light and stable layering.
// Six advected auroral curtains; analytic 2.5D emission, no external state or textures.
void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=uvp(pixel);
    float aspect=uResolution.x/uResolution.y;
    p.y*=min(1.,aspect);
    float t=uTime*.19;
    float x=p.x/max(1.,aspect*.85);

    float warpA=fb(vec2(x*2.15-t*.13,t*.18));
    float warpB=noise2(vec2(x*5.0+t*.105,2.2-t*.09));
    float flow=(warpA-.5)*.105+(warpB-.5)*.031;

    float skyFade=exp(-abs(p.y+.45)*1.55);
    float airV=(p.y+.24)*1.55;
    float airglow=exp(-airV*airV);
    vec3 c=vec3(.0008,.0018,.0075)+vec3(.0022,.0048,.014)*skyFade;
    c+=vec3(.0015,.004,.014)*airglow;
    float upperV=(p.y-.24)*1.45;
    c+=vec3(.004,.0015,.018)*exp(-upperV*upperV);
    float starsA=star(p*48.+vec2(t*.008,0.));
    float starsB=star(p*86.+vec2(-t*.013,t*.005));
    c+=vec3(.62,.75,1.)*starsA*.17;
    c+=vec3(.32,.44,.88)*starsB*.055;

    float trans=1.;
    for(int i=0;i<6;i++){
        float f=float(i),z=f/5.;
        float drift=x-t*.047;
        float a=x*2.45+t*.69+f*.24+flow*3.1;
        float y=-.465+f*.133
            +.238*sin(a)
            +.108*sin(x*5.05+t*.79+f*.43+flow*1.7)
            +.046*sin(x*9.8+t*.42-f*.68)
            +flow*.42;
        float d=p.y-y;
        float height=max(d,0.);
        float slope=abs(dFdx(y));

        float foldWave=.5+.5*sin(x*7.1+f*.94+t*.58+flow*7.5);
        float fold=.25+.75*foldWave*foldWave;
        float phase=drift*51.
            +9.6*sin(drift*3.05+f*.66+t*.23+flow*3.4)
            +3.15*sin(drift*10.8+f*.91-t*.18+flow*2.1)
            +f*7.1+d*(2.25+1.9*sin(x*2.05+f));
        float aa=max(fwidth(phase),.001);
        float carrier=.5+.5*cos(phase);
        float carrier2=carrier*carrier;
        float filament=carrier2*carrier2*sqrt(max(carrier,0.));
        filament=mix(filament,.265,smoothstep(.72,2.35,aa));
        float fine=0.;
        float glint=0.;
        if(uQuality>.25){
            float q=.5+.5*cos(phase*2.13+2.0*sin(drift*18.5+f*.83+flow));
            float q2=q*q;
            fine=q2*q2*q;
            fine=mix(fine,.225,smoothstep(.62,1.95,aa*2.13));
            glint=fine*fine;
        }

        float edge=smoothstep(-.030,.016,d);
        float veil=edge*exp(-height*(3.05+z*1.25));
        float rim=exp(-abs(d)*(55.+15.*fold));
        float inner=exp(-abs(d-.027)*(34.+8.*fold));
        float face=1.-smoothstep(.10,.53,slope);
        float sheen=face*face*(.35+.65*filament);
        float depthV=(z-.38)*2.7;
        float depth=exp(-depthV*depthV);
        float energy=(.30+.70*depth)*(.60+.40*cos(x*.95-.5));
        energy*=.89+.11*sin(t*.58+x*3.2+f*.42);

        vec3 green=mix(vec3(.012,.39,.13),vec3(.042,1.02,.55),1.-z*.58);
        vec3 cyan=vec3(.045,.83,.69);
        vec3 violet=mix(vec3(.18,.022,.48),vec3(.54,.075,.96),z);
        float spectral=smoothstep(.035,.64,height+z*.105+flow*.035);
        vec3 hue=mix(green,cyan,spectral*.27);
        hue=mix(hue,violet,smoothstep(.055,.54,height+z*.18)*.74);

        float density=veil*(.13+.62*filament+.16*fine)*fold;
        float extinction=exp(-density*energy*.36);
        vec3 body=hue*density*1.13;
        vec3 silk=mix(green,vec3(.19,.96,.78),.34*sheen);
        vec3 satin=silk*rim*(.055+.20*fold+.09*glint);
        vec3 ridge= mix(cyan,vec3(.50,.27,.91),z*.48)*inner*(.018+.075*sheen+.025*fine);
        vec3 fineLight=hue*rim*glint*.045;
        c+=trans*(body+satin+ridge+fineLight)*energy;
        trans*=extinction;
    }
    color=vec4(tone(c),1.);
}