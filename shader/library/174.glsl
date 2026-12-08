// Three phase-locked satin strands cross, lift and pass beneath one another.
// The 3:4:5 voices cycle over eight beats; the half-phase envelope closes at sixteen.
const float LOOM_TAU=6.28318530718;
float loomPhase(float rate){return LOOM_TAU*mod(uTime*uBpm/60.*rate*.125,2.);}
// Give each voice a distinct spatial harmonic and analytic tangent/curvature.
void loomFrame(float x,float j,float phase,float coupling,float spread,out float y,out float slope,out float curvature){
    float k1=4.0+.34*j;
    float k2=2.0*k1;
    float a=k1*x+phase+j*2.0943951;
    float b=k2*x-phase*.5+j*1.04719755;
    float amp=.285+.045*coupling;
    float fine=.082+.012*cos(phase*.5+j*1.7);
    y=(j-1.)*.315*spread+amp*sin(a)+fine*sin(b);
    slope=amp*k1*cos(a)+fine*k2*cos(b);
    curvature=-amp*k1*k1*sin(a)-fine*k2*k2*sin(b);
}
vec3 loomInk(float i){return i<.5?vec3(1.0,.36,.20):(i<1.5?vec3(.10,.88,.78):vec3(.76,.61,1.0));}
// Resolve the three ribbon surfaces analytically, including crossing depth and shuttle geometry.
void mainImage(out vec4 color,in vec2 px){
    vec2 p=uvp(px);
    float aspect=uResolution.x/max(uResolution.y,1.);
    float portrait=1.-smoothstep(.58,1.18,aspect);
    float spread=1.+.06*portrait;
    float x=p.x;
    vec2 bgp=p*vec2(.48,1.02);
    float radius=dot(bgp,bgp);
    vec3 c=mix(vec3(.0025,.006,.015),vec3(.022,.040,.067),1.-smoothstep(.0,2.9,radius));
    float warpCell=abs(fract(x*5.5+.5)-.5);
    float warp=1.-smoothstep(.0,.009,warpCell);
    float warpAura=1.-smoothstep(.0,.060,warpCell);
    float weftCell=abs(fract(p.y*5.2+.5)-.5);
    float weft=1.-smoothstep(.0,.011,weftCell);
    float sideRail=1.-smoothstep(.0,.012,abs(abs(x)-max(.45,aspect-.07)));
    c+=vec3(.014,.025,.043)*warp+vec3(.0025,.005,.009)*warpAura+vec3(.0025,.004,.007)*weft;
    c+=vec3(.012,.022,.038)*sideRail;
    float upperRail=1.-smoothstep(.0,.016,abs(p.y-.86));
    float lowerRail=1.-smoothstep(.0,.016,abs(p.y+.86));
    c+=vec3(.019,.030,.048)*(upperRail+lowerRail);
    float railGlow=exp(-abs(p.y-.86)*26.)+exp(-abs(p.y+.86)*26.);
    c+=vec3(.014,.025,.041)*railGlow;
    float measure=fract((x+aspect)*2.0);
    float tick=1.-smoothstep(.0,.008,abs(measure-.5));
    float tickWindow=1.-smoothstep(.012,.035,abs(abs(p.y)-.82));
    c+=vec3(.075,.092,.12)*tick*tickWindow;
    vec3 phases=vec3(loomPhase(3.),loomPhase(4.),loomPhase(5.));
    vec3 coupling=vec3(
        .58*sin(phases.x-phases.y)+.42*cos(phases.x-phases.z),
        .58*sin(phases.y-phases.z)+.42*cos(phases.y-phases.x),
        .58*sin(phases.z-phases.x)+.42*cos(phases.z-phases.y));
    float y0,s0,k0,y1,s1,k1,y2,s2,k2;
    loomFrame(x,0.,phases.x,coupling.x,spread,y0,s0,k0);
    loomFrame(x,1.,phases.y,coupling.y,spread,y1,s1,k1);
    loomFrame(x,2.,phases.z,coupling.z,spread,y2,s2,k2);
    vec3 ys=vec3(y0,y1,y2),slopes=vec3(s0,s1,s2),curves=vec3(k0,k1,k2);
    vec3 depths=sin(phases+vec3(0.,2.0943951,4.1887902)+2.35*x);
    for(int i=0;i<3;i++){
        float j=float(i),phase=phases[i],y=ys[i],slope=slopes[i],curvature=curves[i];
        float norm=sqrt(1.+slope*slope);
        float d=(p.y-y)/norm;
        float ad=abs(d),width=.043;
        float aa=max(fwidth(d)*1.2,1.0/max(min(uResolution.x,uResolution.y),1.));
        float body=1.-smoothstep(width-aa,width+aa,ad);
        float v=d/width;
        vec3 ink=loomInk(j);
        float depth=depths[i];
        float occlusion=0.,overlap=0.;
        for(int q=0;q<3;q++){
            if(q!=i){
                float close=1.-smoothstep(.006,.095,abs(y-ys[q]));
                float over=step(0.,depth-depths[q]);
                float atRibbon=1.-smoothstep(.012,.095,abs(d));
                occlusion=max(occlusion,close*atRibbon*(1.-over));
                overlap=max(overlap,close*atRibbon*over);
            }
        }
        float underCut=smoothstep(.12,.82,occlusion);
        body*=1.-underCut*.998;
        float roundness=sqrt(max(0.,1.-v*v));
        float longitudinal=.5+.5*sin(17.*x+phase*.24+j*1.9);
        float thread=.5+.5*sin(82.*x+phase*.31+j*3.7);
        float satinRidge=.5+.5*cos(v*5.4+1.1*sin(4.2*x+phase));

        float spec=pow(max(0.,1.-abs(v-.14)),13.)*(.50+.50*longitudinal);
        float edge=1.-smoothstep(.79,.99,abs(v));
        float piping=1.-smoothstep(.0,.10,abs(abs(v)-.88));
        vec3 surface=ink*(.25+.43*roundness+.12*satinRidge+.070*(thread-.5));
        surface+=vec3(.48,.54,.64)*spec*.52;
        surface*= (.88+.12*longitudinal)*(1.-.22*smoothstep(.72,.98,abs(v)));
        if(uQuality>.5){
            float crossWeave=.5+.5*sin(v*25.+x*12.+phase*.42+j*1.4);
            float fineWarp=.5+.5*sin(118.*x+2.2*sin(8.*x+phase)+j*4.1);
            surface*=.94+.11*(crossWeave-.5)+.07*(fineWarp-.5);
            surface+=ink*.045*(crossWeave-.5);
        }
        float halo=(1.-smoothstep(.0,.105,ad))*(1.-underCut*.998);
        c+=ink*.042*halo;
        c=mix(c,surface,body*.99);
        c+=ink*.25*edge*body;
        c+=mix(ink,vec3(.96,.82,.62),.24)*piping*body*.13;
        c+=mix(ink,vec3(1.0,.76,.48),.28)*overlap*.12;
        c+=vec3(.92,.74,.50)*overlap*.025;
        c-=ink*occlusion*.045;
        for(int k=0;k<2;k++){
            float lane=(float(k)-.5)*.68;
            float filament=1.-smoothstep(.035,.085,abs(v-lane));
            c+=ink*filament*body*.075;
        }
        float sxDelta=mod(x-2.*(phase/LOOM_TAU)+1.,2.)-1.;
        float sy=y-slope*sxDelta+.5*curvature*sxDelta*sxDelta;
        float ss=slope-curvature*sxDelta;
        vec2 tangent=normalize(vec2(1.,ss)),normal=vec2(-tangent.y,tangent.x);
        vec2 local=vec2(dot(vec2(sxDelta,p.y-sy),tangent),dot(vec2(sxDelta,p.y-sy),normal));
        float ax=abs(local.x);
        float taper=mix(.022,.006,smoothstep(.040,.099,ax));
        float edgeD=max(abs(local.y)-taper,ax-.099);
        float hull=1.-smoothstep(-.0025,.0025,edgeD);
        float rim=1.-smoothstep(.001,.0045,abs(edgeD));
        float crown=(1.-smoothstep(.002,.014,abs(local.y-.007)))*hull;
        float slot=(1.-smoothstep(.0007,.0038,abs(local.y+.001)))*(1.-smoothstep(.045,.088,ax))*hull;
        float spoolL=(1.-smoothstep(.0005,.0028,abs(ax-.067)))*hull;
        float spoolR=(1.-smoothstep(.0005,.0028,abs(ax-.082)))*hull;
        float pinL=1.-smoothstep(.00004,.00020,dot(local-vec2(-.078,0.),local-vec2(-.078,0.)));
        float pinR=1.-smoothstep(.00004,.00020,dot(local-vec2(.078,0.),local-vec2(.078,0.)));
        float shuttleShine=pow(max(0.,1.-abs(local.y-.009)/.011),7.)*hull;
        vec3 metal=mix(ink*.40,vec3(.72,.80,.91),.66+.16*longitudinal);
        c=mix(c,metal,hull*.94);
        c+=vec3(.17,.23,.32)*rim*.42+vec3(.38,.43,.50)*crown*.32;
        c+=vec3(.88,.93,1.)*shuttleShine*.46;
        c-=ink*.30*slot;
        c+=vec3(.88,.70,.42)*(.50*(spoolL+spoolR)+.68*(pinL+pinR));
    }
    float centerGuide=1.-smoothstep(.0,.007,abs(p.y));
    c+=vec3(.006,.011,.020)*centerGuide;
    vec2 vignettePoint=p*vec2(.49,.88);
    c*=1.-.24*smoothstep(.10,3.0,dot(vignettePoint,vignettePoint));
    color=vec4(tone(c),1.);
}
