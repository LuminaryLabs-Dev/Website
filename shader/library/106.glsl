// Harmonograph Etude — Pass 3: phase-coupled oscillators, continuous-curve refinement and final instrument finish.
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

void hgCurve(float a,vec4 phases,vec2 extra,float damping,out vec2 position,out vec2 first,out vec2 second){
    float s3=sin(3.*a+phases.x),c3=cos(3.*a+phases.x);
    float s4=sin(4.*a+phases.y),c4=cos(4.*a+phases.y);
    float s6=sin(6.*a+extra.x),c6=cos(6.*a+extra.x);
    float s2=sin(2.*a+phases.z),c2=cos(2.*a+phases.z);
    float s5=sin(5.*a+phases.w),c5=cos(5.*a+phases.w);
    float s7=sin(7.*a+extra.y),c7=cos(7.*a+extra.y);
    float x=s3+.67*s4+.15*s6;
    float y=s2+.74*s5+.12*s7;
    float dx=3.*c3+2.68*c4+.90*c6;
    float dy=2.*c2+3.70*c5+.84*c7;
    float ddx=-9.*s3-10.72*s4-5.40*s6;
    float ddy=-4.*s2-18.50*s5-5.88*s7;
    float envelope=.44*exp(-damping*a);
    position=envelope*vec2(x,y);
    first=envelope*vec2(dx-damping*x,dy-damping*y);
    second=envelope*vec2(ddx-2.*damping*dx+damping*damping*x,
                          ddy-2.*damping*dy+damping*damping*y);
}

vec2 hgTrace(vec2 p,vec4 phases,vec2 extra,float damping,int count){
    float nearest=10.;
    float bestU=0.;
    float bestLo=0.;
    float bestHi=0.;
    vec2 previous=hgPoint(0.,phases,extra,damping);
    for(int i=1;i<=128;i++){
        if(i>count)break;
        float u=float(i)/float(count);
        vec2 current=hgPoint(10.9*u,phases,extra,damping);
        vec2 segment=current-previous;
        vec2 midpoint=.5*(previous+current);
        if(all(lessThan(abs(p-midpoint),abs(segment)*.5+vec2(.028)))){
            float projection=clamp(dot(p-previous,segment)/max(dot(segment,segment),.00001),0.,1.);
            float distanceToStroke=length(p-previous-segment*projection);
            if(distanceToStroke<nearest){
                nearest=distanceToStroke;
                bestU=(float(i-1)+projection)/float(count);
                bestLo=float(i-1)/float(count);
                bestHi=u;
            }
        }
        previous=current;
    }
    // Refine the closest point on the continuous curve inside its winning segment.
    if(nearest<9.){
        for(int k=0;k<2;k++){
            vec2 q,d1,d2;
            hgCurve(10.9*bestU,phases,extra,damping,q,d1,d2);
            d1*=10.9;
            d2*=10.9*10.9;
            vec2 residual=q-p;
            float slope=dot(d1,d1)+dot(residual,d2);
            if(abs(slope)>.00001)bestU=clamp(bestU-dot(residual,d1)/slope,bestLo,bestHi);
        }
        vec2 closest=hgPoint(10.9*bestU,phases,extra,damping);
        nearest=length(p-closest);
    }
    return vec2(nearest,bestU);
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
    int samples=uQuality<.5?80:128;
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