// A latitude-calibrated brass pendulum leaves a fading seven-hour record in dark stone.
float ffStroke(float d,float w,float aa){return 1.-smoothstep(w-aa,w+aa,d);}
float ffRing(float r,float target,float width,float aa){return ffStroke(abs(r-target),width,aa);}
void mainImage(out vec4 color,in vec2 px){
    vec2 p=uvp(px);
    float r=length(p),th=atan(p.y,p.x);
    float aa=1.15/max(1.,min(uResolution.x,uResolution.y));
    float t=uTime;
    float quality=mix(.62,1.,sat(uQuality));
    float precessionRate=-0.000072921159*sin(radians(48.86));
    float plane=precessionRate*t;
    float historyStep=1800.;
    float stepAngle=-precessionRate*historyStep;
    float historySpan=stepAngle*14.;

    // The surrounding floor falls away into a cool, restrained vignette.
    vec3 c=vec3(.005,.009,.015);
    c+=vec3(.020,.028,.037)*exp(-r*r*1.50);
    c*=1.-.31*smoothstep(.78,1.30,r);
    float dial=1.-smoothstep(.858,.883,r);
    float cloud=noise2(p*16.+vec2(3.2,7.1));
    float grain=noise2(p*(58.+30.*quality)+vec2(1.1,4.7));
    float brushed=.5+.5*sin(p.y*(520.+160.*quality)+sin(p.x*31.)*5.0);
    float keyLight=sat(.53-.30*p.x+.24*p.y);
    vec3 stone=mix(vec3(.205,.132,.073),vec3(.365,.245,.142),sat(.43+.22*p.y+.20*(cloud-.5)));
    stone*=.88+.20*keyLight;
    stone+=(grain-.5)*(.015*quality)+(brushed-.5)*.0045;
    stone+=(cloud-.5)*vec3(.035,.027,.018);
    c=mix(c,stone,dial);
    c+=vec3(.025,.018,.010)*exp(-abs(r-.887)*82.);

    // The rim is a layered brass casting with a narrow polished crown.
    float rimLight=pow(sat(.55-.42*p.x+.35*p.y),7.);
    c+=vec3(.16,.095,.038)*ffRing(r,.881,.014,aa);
    c+=vec3(.58,.38,.16)*ffRing(r,.872,.0045,aa);
    c+=vec3(.95,.67,.30)*ffRing(r,.869,.00145,aa)*(0.62+.38*rimLight);
    c+=vec3(.28,.18,.078)*ffRing(r,.858,.0026,aa);
    c+=vec3(.29,.205,.108)*ffRing(r,.842,.00125,aa);
    c+=vec3(.18,.135,.079)*ffRing(r,.748,.0015,aa);
    c+=vec3(.16,.118,.068)*ffRing(r,.716,.00105,aa);
    c+=vec3(.14,.105,.063)*ffRing(r,.675,.00105,aa);
    c+=vec3(.035,.028,.020)*ffRing(r,.650,.0010,aa);

    // The graduated scale stays crisp without a per-tick loop.
    float minorDistance=abs(sin(th*36.))*r/36.;
    float majorDistance=abs(sin(th*6.))*r/6.;
    float minorTicks=ffStroke(minorDistance,.0015,aa)*smoothstep(.778,.786,r)*(1.-smoothstep(.812,.821,r));
    float majorTicks=ffStroke(majorDistance,.00235,aa)*smoothstep(.754,.763,r)*(1.-smoothstep(.835,.844,r));
    c+=vec3(.34,.255,.153)*minorTicks;
    c+=vec3(.94,.66,.30)*majorTicks;
    float rivet=ffStroke(majorDistance,.0062,aa)*ffStroke(abs(r-.846),.0062,aa);
    c=mix(c,vec3(.24,.15,.070),rivet*.9);
    c+=vec3(.56,.38,.17)*rivet*.30;
    float compassDistance=abs(sin(th*2.))*r/2.;
    float compass=ffStroke(compassDistance,.0045,aa)*ffStroke(abs(r-.824),.010,aa);
    c+=vec3(.90,.62,.27)*compass;

    // A seven-hour history fan: every trace is thirty simulated minutes old.
    float delta=atan(sin(th-plane),cos(th-plane));
    if(delta<0.)delta+=PI;
    float age=clamp(floor(delta/stepAngle+.5),0.,14.);
    float angularError=abs(delta-age*stepAngle);
    float historyEnd=historySpan+stepAngle*.45;
    float inHistory=1.-smoothstep(historyEnd-.014,historyEnd+.014,delta);
    float trackRadius=smoothstep(.015,.048,r)*(1.-smoothstep(.681,.705,r));
    float trackDistance=r*angularError;
    float trackWidth=mix(.0031,.00165,age/14.);
    float fade=exp(-age*.092);
    float oldTrack=ffStroke(trackDistance,trackWidth,aa)*trackRadius*inHistory*fade;
    c=mix(c,vec3(.062,.040,.022),oldTrack*.98);
    c+=vec3(.19,.122,.058)*ffStroke(trackDistance+trackWidth*.72,trackWidth*.19,aa)*trackRadius*inHistory*fade*.20;
    float livePlane=ffStroke(r*abs(delta),.0015,aa)*trackRadius;
    c=mix(c,vec3(.245,.158,.070),livePlane*.96);

    // Twin engraved arcs and index jewels make the direction of precession legible.
    float arcA=mod(th-plane+6.28318530718,6.28318530718);
    float arcB=mod(th-plane-PI+6.28318530718,6.28318530718);
    float arcOne=smoothstep(.012,.030,arcA)*(1.-smoothstep(historySpan-.025,historySpan+.012,arcA));
    float arcTwo=smoothstep(.012,.030,arcB)*(1.-smoothstep(historySpan-.025,historySpan+.012,arcB));
    float sweepArc=ffRing(r,.704,.0015,aa)*max(arcOne,arcTwo);
    c+=vec3(.52,.34,.15)*sweepArc;
    vec2 currentMarker=vec2(cos(plane),sin(plane))*.818;
    vec2 currentOpposite=-currentMarker;
    float marker=max(1.-smoothstep(.004,.010,length(p-currentMarker)),1.-smoothstep(.004,.010,length(p-currentOpposite)));
    c+=vec3(1.0,.72,.34)*marker;
    c+=vec3(.28,.16,.055)*exp(-dot(p-currentMarker,p-currentMarker)*650.)*.65;
    float endAngle=plane+historySpan;
    vec2 endMarker=vec2(cos(endAngle),sin(endAngle))*.704;
    float endJewel=max(1.-smoothstep(.0035,.009,length(p-endMarker)),1.-smoothstep(.0035,.009,length(p+endMarker)));
    c+=vec3(.86,.54,.20)*endJewel;

    // The central bearing is recessed into the stone and held by fine radial bolts.
    float hub=1.-smoothstep(.088,.094,r);
    c=mix(c,vec3(.098,.071,.046),hub);
    c+=vec3(.62,.41,.17)*ffRing(r,.090,.0023,aa);
    c+=vec3(.23,.15,.075)*ffRing(r,.071,.0018,aa);
    float hubBolt=ffStroke(abs(sin(th*4.))*r/4.,.0029,aa)*ffStroke(abs(r-.079),.0038,aa);
    c+=vec3(.78,.53,.22)*hubBolt;
    float pin=1.-smoothstep(.014,.018,r);
    c=mix(c,vec3(.58,.39,.16),pin);
    c+=vec3(.24,.16,.07)*ffRing(r,.024,.0015,aa);

    // The wire, cast shadow and polished bob share one oscillation plane.
    float swing=sin(t*1.98+.8);
    vec2 direction=vec2(cos(plane),sin(plane));
    vec2 bob=direction*(.655*swing);
    float cord=ffStroke(seg(p,vec2(0),bob),.00185,aa);
    c=mix(c,vec3(.28,.185,.092),cord*.98);
    c+=vec3(.37,.24,.11)*ffStroke(seg(p+vec2(.0010,.0014),vec2(0),bob),.00055,aa)*.48;
    vec2 shadowOffset=vec2(.043,-.052);
    float shadow=exp(-dot(p-bob-shadowOffset,p-bob-shadowOffset)*205.);
    c*=1.-.38*shadow;
    vec2 q=(p-bob)/.077;
    float b=dot(q,q);
    if(b<1.){
        vec3 n=vec3(q,sqrt(max(0.,1.-b)));
        vec3 brass=studio(vec3(.79,.44,.15),.93,.16,n,vec3(0,0,1));
        c=mix(c,tone(brass),1.-smoothstep(.945,1.,b));
        c+=vec3(.28,.18,.072)*ffStroke(abs(b-.91),.020,.013);
    }
    color=vec4(clamp(c,0.,1.),1.);
}
