// Harmonograph Etude — Pass 3: phase-coupled oscillators, adaptive coverage and final instrument finish.
// The dominant 3:4 / 2:5 pendulum ratios and damped gold trace preserve the original identity.
vec2 hgPoint(float a,vec4 phases,vec2 extra,float damping){
    float x=sin(3.*a+phases.x)
           +.67*sin(4.*a+phases.y)
           +.15*sin(6.*a+extra.x);
    float y=sin(2.*a+phases.z)
           +.74*sin(5.*a+phases.w)
           +.12*sin(7.*a+extra.y);
    return .44*vec2(x,y)*exp(-damping*a);
}

vec2 hgTrace(vec2 p,vec4 phases,vec2 extra,float damping,int count){
    float nearest=10.;
    float age=0.;
    vec2 previous=hgPoint(0.,phases,extra,damping);
    for(int i=1;i<=160;i++){
        if(i>count)break;
        float u=float(i)/float(count);
        vec2 current=hgPoint(10.9*u,phases,extra,damping);
        vec2 delta=current-previous;
        vec2 midpoint=.5*(previous+current);
        if(all(lessThan(abs(p-midpoint),abs(delta)*.5+vec2(.028)))){
            vec2 segment=current-previous;
            float projection=clamp(dot(p-previous,segment)/max(dot(segment,segment),.00001),0.,1.);
            float distanceToStroke=length(p-previous-segment*projection);
            if(distanceToStroke<nearest){nearest=distanceToStroke;age=u;}
        }
        previous=current;
    }
    return vec2(nearest,age);
}

float hgRing(float radius,float target,float width){
    float aa=max(fwidth(radius),.0008);
    return 1.-smoothstep(width-aa,width+aa,abs(radius-target));
}

void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=uvp(pixel);
    float radius=length(p);
    float angle=atan(p.y,p.x);
    float t=uTime*.18;
    float detail=clamp(uQuality,0.,1.);

    // Time-only phase terms are evaluated once per fragment, not once per segment.
    vec4 phases=vec4(
        .22*t+.035*sin(.071*t),
        -.17*t+.035*sin(.083*t+.7),
        -.15*t+.032*sin(.059*t+1.4),
        .12*t+.030*sin(.067*t+2.2)
    );
    vec2 extra=vec2(.11*t+1.1,-.09*t+2.5);
    float damping=.016+.0012*sin(.041*t+.5);

    vec3 c=vec3(.006,.012,.022)
        +vec3(.022,.035,.050)*exp(-radius*2.10);
    float grain=fract(sin(dot(floor(pixel),vec2(127.1,311.7)))*43758.5453);
    c+=(grain-.5)*.00125;

    // Analytic oscillator bounds: |x| <= .8008 and |y| <= .8184.
    // The wider rectangle includes stroke, glow and antialiasing margins.
    vec2 trace=vec2(10.,0.);
    int samples=uQuality<.5?96:160;
    if(abs(p.x)<.84 && abs(p.y)<.86)trace=hgTrace(p,phases,extra,damping,samples);

    float aa=1.35/max(1.,min(uResolution.x,uResolution.y));
    float width=mix(.0021,.00265,detail);
    float ink=1.-smoothstep(width-aa,width+aa,trace.x);
    float glow=exp(-trace.x*40.)*(1.-smoothstep(.014,.027,trace.x))*.082;
    vec3 gold=mix(vec3(.88,.46,.18),vec3(1.0,.86,.61),smoothstep(.10,.90,trace.y));
    c+=gold*(ink*.98+glow);
    c+=vec3(.17,.078,.027)*exp(-trace.x*9.)*.055;

    // A traveling stylus highlight glides along the curve with no wrap discontinuity.
    float penU=.5+.5*sin(t*.10);
    float penBand=exp(-abs(trace.y-penU)*25.);
    c+=gold*ink*penBand*.48;
    vec2 penPoint=hgPoint(10.9*penU,phases,extra,damping);
    float penDistance=length(p-penPoint);
    float penHalo=exp(-penDistance*48.)*.18;
    float penRing=1.-smoothstep(.0015,.0032,abs(penDistance-.013));
    float penCore=1.-smoothstep(.0035,.010,penDistance);
    c+=vec3(.35,.63,.70)*penRing*.28;
    c+=vec3(1.0,.97,.84)*(penHalo+penCore*.52);

    // Calibrated face: fine graduations, cardinal marks and nested reference rings.
    float minorAngular=radius*abs(sin(angle*24.));
    float majorAngular=radius*abs(sin(angle*6.));
    float minorTick=(1.-smoothstep(.0010,.0026,minorAngular))*smoothstep(.835,.846,radius)*(1.-smoothstep(.869,.878,radius));
    float majorTick=(1.-smoothstep(.0016,.0032,majorAngular))*smoothstep(.808,.830,radius)*(1.-smoothstep(.872,.884,radius));
    c+=vec3(.18,.27,.33)*minorTick*.34;
    c+=vec3(.40,.50,.56)*majorTick*.62;
    c+=vec3(.23,.33,.39)*hgRing(radius,.889,.0024)*.46;
    c+=vec3(.15,.23,.29)*hgRing(radius,.816,.0018)*.30;
    c+=vec3(.10,.16,.20)*hgRing(radius,.674,.0015)*.17;
    c+=vec3(.08,.13,.17)*hgRing(radius,.612,.0010)*.09;

    // A low-contrast sweep and index jewel give the instrument its own motion scale.
    float sweepAngle=t*.035+.35;
    float sweepDistance=radius*abs(sin(angle-sweepAngle));
    float sweepLine=(1.-smoothstep(.0014,.0032,sweepDistance))*smoothstep(.765,.778,radius)*(1.-smoothstep(.803,.816,radius));
    c+=vec3(.18,.43,.53)*sweepLine*.19;
    vec2 marker=.879*vec2(cos(sweepAngle),sin(sweepAngle));
    float markerDot=exp(-dot(p-marker,p-marker)*18000.);
    c+=vec3(.42,.75,.82)*markerDot*.28;

    float crossX=exp(-abs(p.x)*210.)*exp(-abs(p.y)*2.1);
    float crossY=exp(-abs(p.y)*210.)*exp(-abs(p.x)*2.1);
    c+=vec3(.065,.105,.125)*(crossX+crossY)*.30;
    float pivot=exp(-abs(radius-.020)*260.);
    float pivotCore=exp(-radius*95.);
    c+=vec3(.29,.40,.46)*pivot*.25+vec3(.16,.23,.28)*pivotCore*.12;

    float vignette=1.-.25*smoothstep(.72,1.48,radius);
    float breathing=.992+.008*sin(t*.72);
    c*=vignette*breathing;
    color=vec4(clamp(c,0.,1.),1.);
}