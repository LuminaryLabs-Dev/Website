const float RB_TAU=6.28318530718;
const float RB_COUNT=10.0;
const float RB_PERIOD=RB_TAU/RB_COUNT;
const float RB_PITCH=0.61;
const float RB_BALL=0.135;
const float RB_CAGE_RATE=0.30;

float rbBand(float r,float lo,float hi,float aa){
    return smoothstep(lo-aa,lo+aa,r)*(1.0-smoothstep(hi-aa,hi+aa,r));
}

vec3 rbRace(float r,float a,float lo,float hi,vec3 base,float metal,float rough,float phase){
    float inner=r-lo,outer=hi-r;
    float edge=min(inner,outer);
    float tilt=0.62*(1.0-smoothstep(0.0,0.052,edge));
    float side=inner<outer?-1.0:1.0;
    vec3 n=normalize(vec3(cos(a)*side*tilt,sin(a)*side*tilt,1.0));
    vec3 c=studio(base,metal,rough,n,vec3(0.0,0.0,1.0));
    float lathe=0.955+0.045*cos((r-lo)*390.0+0.55*sin(a*4.0+phase));
    float polish=0.985+0.015*cos(a*18.0-phase*0.2);
    float lip=exp(-abs(edge-0.012)*150.0);
    return tone(c*lathe*polish*(0.88+0.18*lip));
}

vec3 rbRotate(vec3 v,vec3 axis,float angle){
    float s=sin(angle),c=cos(angle);
    return v*c+cross(axis,v)*s+axis*dot(axis,v)*(1.0-c);
}

void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=uvp(pixel);
    float r=length(p);
    float a=atan(p.y,p.x+1e-7);
    float aa=max(2.0/min(uResolution.x,uResolution.y),fwidth(r));
    float phase=mod(uTime*RB_CAGE_RATE,RB_TAU);

    float vignette=1.0-smoothstep(0.22,1.42,r);
    vec3 c=mix(vec3(0.008,0.012,0.019),vec3(0.024,0.033,0.045),0.34+0.66*vignette);
    c+=vec3(0.004,0.008,0.013)*exp(-r*r*2.8);

    float outerMask=rbBand(r,0.745,0.945,aa);
    if(outerMask>0.001){
        vec3 outer=rbRace(r,a,0.745,0.945,vec3(0.34,0.43,0.52),0.94,0.22,phase);
        c=mix(c,outer,outerMask);
        float groove=exp(-abs(r-0.758)*190.0);
        c=mix(c,c*0.72,groove*0.38);
    }

    // Inner race mirrors the outer contact geometry without changing the silhouette.
    float innerMask=rbBand(r,0.275,0.475,aa);
    if(innerMask>0.001){
        vec3 inner=rbRace(r,a,0.275,0.475,vec3(0.31,0.40,0.49),0.94,0.21,phase+1.7);
        c=mix(c,inner,innerMask);
        float groove=exp(-abs(r-0.462)*190.0);
        c=mix(c,c*0.72,groove*0.34);
    }

    // The retainer has two rails and ten open pockets separated by structural bridges.
    float da=mod(a-phase+0.5*RB_PERIOD,RB_PERIOD)-0.5*RB_PERIOD;
    float bridgeDistance=0.5*RB_PERIOD-abs(da);
    float innerRail=rbBand(r,0.492,0.522,aa);
    float outerRail=rbBand(r,0.698,0.728,aa);
    float webBand=rbBand(r,0.522,0.698,aa);
    float bridgeMask=1.0-smoothstep(0.024,0.040,bridgeDistance);
    float cageMask=max(max(innerRail,outerRail),webBand*bridgeMask);
    if(cageMask>0.001){
        float cageEdge=min(min(abs(r-0.492),abs(r-0.522)),min(abs(r-0.698),abs(r-0.728)));
        float cageTilt=0.42*(1.0-smoothstep(0.0,0.026,cageEdge));
        float cageSide=(abs(r-0.492)<abs(r-0.728))?-1.0:1.0;
        vec3 cageN=normalize(vec3(cos(a)*cageSide*cageTilt,sin(a)*cageSide*cageTilt,1.0));
        vec3 cageMetal=studio(vec3(0.34,0.205,0.095),0.82,0.27,cageN,vec3(0.0,0.0,1.0));
        float brushed=0.94+0.06*cos(a*46.0+r*36.0);
        c=mix(c,tone(cageMetal*brushed),cageMask);
    }

    float pocketEdge=exp(-abs(abs(da)-0.218)*185.0)*webBand;
    if(pocketEdge>0.001){
        vec3 lip=studio(vec3(0.48,0.30,0.14),0.76,0.23,vec3(0.0,0.0,1.0),vec3(0.0,0.0,1.0));
        c=mix(c,tone(lip),pocketEdge*0.82);
    }

    float bridgeIndex=floor((a-phase)/RB_PERIOD);
    float bridgeAngle=phase+(bridgeIndex+0.5)*RB_PERIOD;
    vec2 bridgeDir=vec2(cos(bridgeAngle),sin(bridgeAngle));
    vec2 pinA=0.535*bridgeDir;
    vec2 pinB=0.685*bridgeDir;
    vec2 deltaA=p-pinA,deltaB=p-pinB;
    float distA=length(deltaA),distB=length(deltaB);
    float pinMask=1.0-smoothstep(0.006,0.010,min(distA,distB));
    if(pinMask>0.001){
        vec2 pinQ=(distA<distB?deltaA:deltaB)/0.010;
        float pinZ=sqrt(max(0.0,1.0-dot(pinQ,pinQ)));
        vec3 pinN=normalize(vec3(pinQ,pinZ+0.001));
        vec3 pin=studio(vec3(0.54,0.34,0.16),0.84,0.20,pinN,vec3(0.0,0.0,1.0));
        c=mix(c,tone(pin),pinMask);
    }

    // A narrow, ball-following lubricant glint makes both contact lines move coherently.
    float ballFootprint=exp(-pow(da/0.17,2.0));
    float contactOuter=exp(-abs(r-0.745)*210.0);
    float contactInner=exp(-abs(r-0.475)*210.0);
    c+=vec3(0.045,0.070,0.092)*(contactOuter+contactInner)*ballFootprint;

    float centerIndex=floor((a-phase)/RB_PERIOD+0.5);
    float centerAngle=centerIndex*RB_PERIOD+phase;
    vec2 center=RB_PITCH*vec2(cos(centerAngle),sin(centerAngle));
    vec2 q=(p-center)/RB_BALL;
    float q2=dot(q,q);
    float d=sqrt(max(q2,0.0));
    float ballMask=1.0-smoothstep(1.0-aa/RB_BALL,1.0,d);
    if(ballMask>0.001){
        float z=sqrt(max(0.0,1.0-q2));
        vec3 n=normalize(vec3(q,z+0.0001));
        vec3 ball=studio(vec3(0.61,0.68,0.75),0.94,0.185,n,vec3(0.0,0.0,1.0));

        // A fine etched band turns across each rolling element.
        vec3 spinAxis=normalize(vec3(-sin(centerAngle),cos(centerAngle),0.08));
        float spinRate=RB_CAGE_RATE*RB_PITCH/RB_BALL;
        float spinPhase=mod(uTime*spinRate,RB_TAU);
        vec3 localN=rbRotate(n,spinAxis,-spinPhase);
        float seam=exp(-abs(localN.y)*72.0);
        float seamRim=exp(-abs(abs(localN.y)-0.055)*130.0);
        float brushing=0.988+0.012*cos(atan(localN.y,localN.x)*18.0+centerIndex*0.13);
        ball*=brushing*(1.0-0.085*seam);
        ball+=vec3(0.035,0.045,0.055)*seamRim;
        float shoulder=exp(-pow((d-0.91)*24.0,2.0));
        ball*=1.0-0.045*shoulder;
        c=mix(c,tone(ball),ballMask);
    }

    // Calibrated index divisions remain subtle against the steel outer shoulder.
    float tickPeriod=RB_TAU/48.0;
    float tickAngle=abs(mod(a+0.5*tickPeriod,tickPeriod)-0.5*tickPeriod);
    float ticks=(1.0-smoothstep(0.0028,0.0065,tickAngle))*rbBand(r,0.885,0.916,aa);
    c=mix(c,c*0.70+vec3(0.18,0.22,0.25),ticks*0.42);
    color=vec4(clamp(c,0.0,1.0),1.0);
}
