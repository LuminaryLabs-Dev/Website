// Loxodrome Instrument — pass 3: animated rhumb-line navigation instrument.
// Both principal track families are constant-bearing curves in Mercator space.
float loxoLine(float phase,float width){
    float d=abs(sin(phase));
    float aa=max(fwidth(phase)*.82,.0014);
    return 1.0-smoothstep(width,width+aa,d);
}
float ringLine(float r,float radius,float width){
    return exp(-abs(r-radius)/max(width,.0001));
}
float wrapAngle(float a){return atan(sin(a),cos(a));}
vec3 orient(vec3 v,float spin,float tilt,float roll){
    v.xz=rot(spin)*v.xz;
    v.yz=rot(tilt)*v.yz;
    v.xy=rot(roll)*v.xy;
    return v;
}
vec3 rhumbPoint(float psi,float intercept){
    float lat=2.0*atan(exp(psi))-.5*PI;
    float lon=.8*psi+intercept;
    return vec3(cos(lat)*cos(lon),sin(lat),cos(lat)*sin(lon));
}

void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=uvp(pixel);
    float r=length(p);
    float angle=length(p)<1e-5?0.0:atan(p.y,p.x);
    float spin=uTime*.165;
    float tilt=.33+.012*sin(uTime*.11);
    float roll=.025*sin(uTime*.075);
    vec3 bg=vec3(.0025,.006,.012);
    bg+=vec3(.012,.024,.034)*exp(-dot(p,p)*.72);
    bg+=vec3(.018,.040,.048)*exp(-abs(r-.99)*10.0);
    if(r>.94) bg+=vec3(.035,.065,.075)*star(p*42.0);
    vec3 c=bg;

    // Machined brass bezel, radial graduations and a moving azimuth glint.
    float housing=smoothstep(.785,.795,r)*(1.0-smoothstep(.925,.937,r));
    float radialGrain=noise2(vec2(angle*72.0,r*420.0))-.5;
    float brushed=.5+.5*cos(angle*2.0-.55);
    vec3 metal=mix(vec3(.028,.043,.052),vec3(.19,.112,.050),.40+.30*brushed+radialGrain*.08);
    metal+=vec3(.075,.050,.025)*pow(max(cos(angle-.65),0.0),18.0);
    c=mix(c,metal,housing);

    float outerRim=ringLine(r,.928,.0020);
    float outerInner=ringLine(r,.918,.0010);
    float innerRim=ringLine(r,.785,.0018);
    float innerDark=ringLine(r,.798,.0010);
    c+=vec3(.58,.36,.14)*outerRim*.56;
    c+=vec3(.045,.075,.082)*outerInner*.85;
    c+=vec3(.78,.54,.25)*innerRim*.60;
    c+=vec3(.008,.020,.027)*innerDark;

    float tickPattern=1.0-smoothstep(.025,.12,abs(sin(angle*36.0)));
    float majorPattern=1.0-smoothstep(.035,.16,abs(sin(angle*6.0)));
    float minorTicks=tickPattern*smoothstep(.842,.847,r)*(1.0-smoothstep(.874,.879,r));
    float majorTicks=majorPattern*smoothstep(.832,.838,r)*(1.0-smoothstep(.887,.893,r));
    float cardinal=1.0-smoothstep(.025,.12,abs(sin(angle*2.0)));
    c+=vec3(.43,.27,.12)*minorTicks*.70;
    c+=vec3(.91,.68,.34)*majorTicks*.88;
    c+=vec3(.98,.82,.55)*cardinal*smoothstep(.90,.905,r)*(1.0-smoothstep(.919,.925,r));
    float azimuth=exp(-pow(wrapAngle(angle-uTime*.12),2.0)*420.0);
    c+=vec3(.10,.28,.32)*azimuth*ringLine(r,.914,.006);

    const float radius=.758;
    float sphereR=r/radius;
    if(sphereR<1.0){
        float z=sqrt(max(0.0,1.0-sphereR*sphereR));
        vec3 n=vec3(p/radius,z);
        vec3 q=orient(n,spin,tilt,roll);
        float lon=length(q.xz)<1e-5?0.0:atan(q.z,q.x);
        float lat=asin(clamp(q.y,-.996,.996));
        float merc=log(tan(.25*PI+.5*lat));
        float polar=smoothstep(.055,.23,length(q.xz));

        // Complementary loxodromes: d(lambda)/d(psi) = +/- tan(38.66 deg).
        float phaseA=5.0*lon-4.0*merc;
        float phaseB=5.0*lon+4.0*merc;
        float trackA=loxoLine(phaseA,.023)*polar;
        float trackB=loxoLine(phaseB,.020)*polar;
        float latitude=loxoLine(lat*12.0,.014)*smoothstep(.012,.045,abs(lat));
        float meridian=loxoLine(lon*6.0,.024)*polar;
        float majorLatitude=loxoLine(lat*6.0,.010)*smoothstep(.020,.060,abs(lat));
        float equator=exp(-abs(lat)*24.0);

        // One selected course is a single rhumb line, not a great-circle arc.
        const float courseIntercept=.2*PI;
        float coursePhase=wrapAngle(lon-.8*merc-courseIntercept);
        float courseAA=max(fwidth(coursePhase),.0012);
        float course=1.0-smoothstep(.012,.042+courseAA,abs(coursePhase));
        course*=polar;
        float progress=clamp((merc+1.18)/2.36,0.0,1.0);
        float cyclePhase=uTime*.035*2.0*PI;
        float beaconT=.5-.5*cos(cyclePhase);
        float routeDirection=sin(cyclePhase);
        float reverse=step(routeDirection,0.0);
        float behindForward=1.0-step(beaconT,progress);
        float behindReverse=step(beaconT,progress);
        float trailDistance=mix(max(beaconT-progress,0.0),max(progress-beaconT,0.0),reverse);
        float trailSide=mix(behindForward,behindReverse,reverse);
        float routeSegment=smoothstep(-1.25,-1.18,merc)*(1.0-smoothstep(1.18,1.25,merc));
        float trail=exp(-trailDistance*18.0)*trailSide*course*routeSegment*smoothstep(0.0,.25,abs(routeDirection));

        float grain=noise3(q*19.0)-.5;
        vec3 base=vec3(.006,.027,.042)+vec3(.015,.028,.034)*grain;
        vec3 L=normalize(vec3(-.48,.62,.92));
        vec3 V=vec3(0.0,0.0,1.0);
        float ndl=max(dot(n,L),0.0);
        float nv=max(dot(n,V),0.0);
        vec3 H=normalize(L+V);
        float spec=pow(max(dot(n,H),0.0),58.0);
        float fres=pow(1.0-nv,4.0);
        vec3 surface=base*(.18+.82*ndl)+vec3(.010,.030,.040)*fres;
        surface+=vec3(.13,.20,.21)*spec;
        surface+=vec3(.004,.014,.021)*pow(1.0-z,2.0);

        // Restrained latitude/longitude references sit beneath the rhumb lines.
        surface=mix(surface,vec3(.028,.082,.098),latitude*.36);
        surface=mix(surface,vec3(.040,.115,.13),meridian*.22);
        surface=mix(surface,vec3(.085,.19,.19),majorLatitude*.34);
        surface=mix(surface,vec3(.075,.14,.12),equator*.10);
        surface=mix(surface,vec3(.76,.46,.18),trackA*.95);
        surface=mix(surface,vec3(.055,.42,.51),trackB*.88);

        // Animated course tracer and two fixed route terminals.
        vec3 beacon=orient(rhumbPoint(mix(-1.18,1.18,beaconT),courseIntercept),spin,tilt,roll);
        vec3 departure=orient(rhumbPoint(-1.18,courseIntercept),spin,tilt,roll);
        vec3 arrival=orient(rhumbPoint(1.18,courseIntercept),spin,tilt,roll);
        float beaconD=max(0.0,1.0-dot(q,beacon));
        float departureD=max(0.0,1.0-dot(q,departure));
        float arrivalD=max(0.0,1.0-dot(q,arrival));
        float beaconHalo=exp(-beaconD*460.0);
        float beaconCore=exp(-beaconD*4200.0);
        float departurePin=exp(-departureD*1900.0);
        float arrivalPin=exp(-arrivalD*1900.0);
        float pulse=.78+.22*sin(uTime*5.1);
        surface=mix(surface,vec3(1.0,.76,.38),course*.94);
        surface+=vec3(.18,.28,.15)*exp(-abs(coursePhase)*26.0)*polar*.22;
        surface+=vec3(.62,.39,.13)*trail*.92;
        surface+=vec3(.10,.68,.72)*beaconHalo*.68*pulse;
        surface+=vec3(1.0,.80,.43)*beaconCore*1.35*pulse;
        surface+=vec3(.94,.60,.26)*departurePin*.95;
        surface+=vec3(.18,.78,.82)*arrivalPin*.95;

        float polarCap=smoothstep(.983,.998,abs(q.y));
        surface=mix(surface,vec3(.10,.18,.19),polarCap*.30);
        float glass=pow(max(dot(reflect(-L,n),V),0.0),52.0);
        surface+=vec3(.075,.13,.15)*glass;
        c=mix(c,surface,1.0);
        c+=vec3(.075,.22,.26)*exp(-abs(sphereR-.997)*90.0);
    }

    // A thin gasket separates the enamel globe from the metal housing.
    c+=vec3(.010,.030,.040)*ringLine(r,.766,.0028);
    c+=vec3(.085,.22,.25)*ringLine(r,.758,.0013)*.38;
    c=tone(c);
    color=vec4(clamp(c,0.0,1.0),1.0);
}
