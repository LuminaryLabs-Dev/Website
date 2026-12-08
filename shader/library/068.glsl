// P03 — Polished ferrofluid rosette: tapered twelve-pole peaks, a coherent liquid basin and restrained magnetic fringe.
float ferroHeight(vec2 p,float t,out float spikeMask,out float flow,out float grain){
    float r=length(p),a=atan(p.y,p.x+1e-6);
    float broad=noise2(p*2.45+vec2(t*.019,-t*.015));
    float fine=noise2(p*8.2+vec2(-t*.034,t*.028));

    // Continuous periodic field preserves twelve poles without sector-boundary seams.
    float phase=12.*a-.158*t+.125*sin(3.*a-.082*t)+.034*sin(7.*a+.074*t);
    float local=atan(sin(phase),cos(phase))/12.;
    float centerRadius=.488+.012*sin(6.*a-.15*t)+.0055*sin(24.*a+.13*t)+.006*(broad-.5);
    float radial=(r-centerRadius)/(.039+.0022*sin(6.*a));
    float tangential=(r*local)/(.0215+.0012*cos(6.*a));
    float d=sqrt(radial*radial+tangential*tangential+.00022);
    float amplitude=1.43+.115*sin(3.*a-.15*t)+.05*cos(5.*a+.105*t);
    float needle=exp(-2.45*d)+.17*exp(-8.2*d);
    float spike=amplitude*needle;

    // A low magnetic shoulder joins the peaks to the shared liquid annulus.
    float foot=.026*exp(-pow((d-1.02)/.27,2.));
    float ringDelta=(r-.432)/.165;
    float ringBase=.112*exp(-ringDelta*ringDelta);
    float core=.315*exp(-r*r*17.5);
    float basinDelta=(r-.292)/.069;
    float basin=-.102*exp(-basinDelta*basinDelta)*(.91+.09*cos(6.*a-.12*t));
    float collarDelta=(r-.653-.008*sin(4.*a+.12*t))/.046;
    float collar=.052*exp(-collarDelta*collarDelta);

    // Traveling ripples are coupled to the six-fold basin and the twelve-pole phase.
    float ripplePhase=35.5*r-1.72*t+1.75*(broad-.5)+.48*sin(6.*a-.17*t)*smoothstep(.05,.23,r);
    flow=.5+.5*sin(ripplePhase);
    float ripples=.018*sin(ripplePhase)*exp(-r*1.76)*smoothstep(.08,.26,r);
    float basinWhorl=.008*sin(6.*a-.19*t+19.*r)*exp(-pow((r-.29)/.105,2.));
    float spikeRings=.0055*sin(17.*d-1.05*t+1.8*(fine-.5))*exp(-d*3.4);
    float brushDelta=(r-.49)/.24;
    float brush=.0022*sin(72.*r+2.3*sin(12.*a-.16*t)+1.8*(fine-.5))*exp(-brushDelta*brushDelta);

    spikeMask=spike;
    grain=fine;
    return core+basin+ringBase+spike*.91+foot+collar+ripples+basinWhorl+spikeRings+brush;
}

void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=uvp(pixel);
    float r=length(p),t=uTime;
    float spike,flow,grain;
    float h=ferroHeight(p,t,spike,flow,grain);
    float pixelStep=2./max(1.,min(uResolution.x,uResolution.y));
    vec2 slope=vec2(dFdx(h),dFdy(h))/pixelStep;
    slope*=smoothstep(.022,.135,r);
    vec3 n=normalize(vec3(-.245*slope,1.));
    vec3 view=vec3(0.,0.,1.);
    float peak=sat(spike);
    float peak2=peak*peak,peak4=peak2*peak2,peak5=peak4*peak,peak8=peak4*peak4,peak9=peak8*peak;
    float pool=sat(.31+.35*flow+.20*grain);

    // Dark iron, cool nickel and a narrow bronze response at the pole tips.
    vec3 graphite=vec3(.013,.021,.031);
    vec3 nickel=vec3(.105,.151,.174);
    vec3 bronze=vec3(.265,.112,.047);
    vec3 base=mix(graphite,nickel,smoothstep(.10,.86,pool));
    base=mix(base,bronze,smoothstep(.24,.94,peak)*.55);
    float rough=mix(.19,.061,smoothstep(.07,.93,peak));
    vec3 c=studio(base,.975,rough,n,view);
    vec3 reflected=reflect(-view,n);
    float warmStrip=pow(max(dot(reflected,normalize(vec3(-.72,.46,.52))),0.),17.);
    float coolStrip=pow(max(dot(reflected,normalize(vec3(.64,.16,.75))),0.),24.);
    c+=vec3(.82,.43,.21)*warmStrip+vec3(.13,.37,.54)*coolStrip;
    c+=base*(.08+.085*max(n.z,0.));
    c+=vec3(1.18,.76,.46)*peak9*.29;
    c+=vec3(.13,.21,.26)*pow(1.-max(0.,n.z),2.6);
    c+=vec3(.43,.24,.13)*peak5*.12;
    c+=vec3(.018,.027,.035)*(grain-.5);

    // Anti-aliased bronze lip and a softer inner steel meniscus.
    float rimDelta=(r-.754)/.008,innerDelta=(r-.724)/.014;
    float rim=exp(-rimDelta*rimDelta);
    float innerRim=exp(-innerDelta*innerDelta);
    float edgeAA=max(fwidth(r),.001);
    float mask=1.-smoothstep(.764,.764+edgeAA*1.65,r);
    c+=vec3(1.35,.73,.37)*rim+vec3(.17,.29,.36)*innerRim;

    // Fine curved field lines stay subordinate to the rosette silhouette.
    float a=atan(p.y,p.x+1e-6);
    float polePhase=12.*a-.158*t+.125*sin(3.*a-.082*t);
    float fringePhase=20.*r-.54*cos(polePhase)+.12*sin(6.*a-.08*t)-.24*t;
    float fringe=exp(-abs(sin(fringePhase))*22.)*smoothstep(.79,.85,r)*(1.-smoothstep(1.10,1.34,r));
    float filamentBase=max(cos(polePhase),0.);
    float filament2=filamentBase*filamentBase,filament4=filament2*filament2,filament8=filament4*filament4;
    float radialFilament=filament8*filament8*smoothstep(.8,.9,r)*(1.-smoothstep(1.06,1.3,r));
    float haloDelta=(r-.79)/.038;
    float halo=exp(-haloDelta*haloDelta);
    vec3 bg=vec3(.0055,.011,.02)+.024*exp(-r*r*1.12);
    bg+=vec3(.019,.052,.072)*fringe+vec3(.075,.043,.022)*halo+vec3(.014,.028,.036)*radialFilament;
    color=vec4(mix(bg,tone(c),mask),1.);
}