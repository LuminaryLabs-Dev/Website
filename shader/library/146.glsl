// P03 — Final Lyapunov Atlas: dual-sequence stability, finite-time variance, a magnified parameter inset and a slow diagnostic sweep.
float lyapunovField(vec2 ab,int variant,int total,int burn,out float variance){
    float x=0.5,sum=0.0,sum2=0.0;
    for(int i=0;i<144;i++){
        if(i>=total)break;
        int phase=i%8;
        bool chooseA=variant==0
            ? (phase==0||phase==1||phase==3||phase==6)
            : (phase==0||phase==3||phase==4||phase==6);
        float r=chooseA?ab.x:ab.y;
        float term=log(max(abs(r*(1.0-2.0*x)),1e-7));
        x=r*x*(1.0-x);
        if(i>=burn){sum+=term;sum2+=term*term;}
    }
    float samples=float(total-burn);
    float mean=sum/samples;
    variance=max(0.0,sum2/samples-mean*mean);
    return mean;
}
vec3 atlasColor(float lambda,float sensitivity,float variance){
    float chaos=smoothstep(-0.022,0.022,lambda);
    float stableDepth=smoothstep(0.0,0.68,-lambda);
    vec3 stable=mix(vec3(0.018,0.070,0.105),vec3(1.0,0.60,0.20),stableDepth);
    vec3 chaotic=mix(vec3(0.003,0.010,0.027),vec3(0.055,0.18,0.30),smoothstep(0.015,0.58,lambda));
    vec3 c=mix(stable,chaotic,chaos);
    vec3 sensitiveColor=mix(vec3(0.018,0.17,0.22),vec3(0.10,0.38,0.43),sensitivity);
    c=mix(c,sensitiveColor,smoothstep(0.09,0.42,sensitivity+0.08*sqrt(variance))*0.24);
    float pulse=0.88+0.12*sin(uTime*0.22+lambda*2.1);
    float ridge=exp(-abs(lambda)*48.0);
    c=mix(c,vec3(1.0,0.84,0.56),ridge*0.82*pulse);
    float contours=1.0-smoothstep(0.0,0.043,abs(fract((lambda+0.42)*8.0)-0.5));
    c+=vec3(0.030,0.078,0.092)*contours;
    return c;
}
void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=(2.0*pixel-uResolution)/max(1.0,min(uResolution.x,uResolution.y));
    float aspect=uResolution.x/uResolution.y;
    vec2 ab=vec2(clamp(3.48+0.34*p.x,2.5,3.999),clamp(3.46+0.34*p.y,2.5,3.999));
    int primaryTotal=uQuality<0.5?64:88;
    int primaryBurn=uQuality<0.5?12:16;
    int secondaryTotal=uQuality<0.5?40:48;
    int secondaryBurn=uQuality<0.5?8:12;
    float varA,varB;
    float la=lyapunovField(ab,0,primaryTotal,primaryBurn,varA);
    float lb=la;
    varB=varA;
    // Refine sequence sensitivity only near stability boundaries or intermittent orbits.
    if(abs(la)<0.34||varA>0.55)lb=lyapunovField(ab,1,secondaryTotal,secondaryBurn,varB);
    float lambda=0.68*la+0.32*lb;
    float variance=0.5*(varA+varB);
    float disagreement=abs(la-lb);
    float sensitivity=smoothstep(0.075,0.34,disagreement+0.12*sqrt(variance));
    vec3 c=atlasColor(lambda,sensitivity,variance);
    vec2 minor=abs(fract((ab-2.5)*8.0)-0.5);
    float minorGrid=1.0-smoothstep(0.482,0.5,min(minor.x,minor.y));
    vec2 major=abs(fract((ab-2.5)*2.0)-0.5);
    float majorGrid=1.0-smoothstep(0.488,0.5,min(major.x,major.y));
    c+=vec3(0.050,0.125,0.14)*(minorGrid*0.08+majorGrid*0.20);
    float scanX=0.86*sin(uTime*0.095);
    float scanDistance=abs(p.x-scanX);
    float scan=exp(-scanDistance*88.0);
    float scanHalo=exp(-scanDistance*10.0);
    float mainRidge=exp(-abs(lambda)*48.0);
    c+=vec3(0.62,0.83,0.76)*(scan*0.16+scanHalo*0.030);
    c+=vec3(1.0,0.73,0.43)*(scan*mainRidge*0.22);
    // Locator marks the exact parameter patch enlarged in the atlas inset.
    vec2 locator=vec2((3.54-3.48)/0.34,(3.42-3.46)/0.34);
    vec2 locDelta=abs(p-locator);
    float locH=(1.0-smoothstep(0.003,0.009,abs(locDelta.y-0.082)))*step(locDelta.x,0.108);
    float locV=(1.0-smoothstep(0.003,0.009,abs(locDelta.x-0.108)))*step(locDelta.y,0.088);
    float locatorLine=max(locH,locV);
    c=mix(c,vec3(0.78,0.91,0.82),locatorLine*0.88);
    // A physically consistent inset size is expressed in short-side-normalized coordinates.
    const float panelW=0.86,panelH=0.56,margin=0.08;
    vec2 panelCenter=vec2(aspect-panelW*0.5-margin,1.0-panelH*0.5-margin);
    vec2 panelLocal=(p-panelCenter)/vec2(panelW*0.5,panelH*0.5);
    float panelEdge=max(abs(panelLocal.x),abs(panelLocal.y));
    if(panelEdge<1.0){
        vec2 detailAb=vec2(3.54,3.42)+panelLocal*vec2(0.035,0.028);
        float detailVariance;
        float detailLambda=lyapunovField(detailAb,0,uQuality<0.5?40:48,uQuality<0.5?8:12,detailVariance);
        vec3 detail=atlasColor(detailLambda,0.0,detailVariance);
        float detailGrid=1.0-smoothstep(0.485,0.5,min(abs(fract((detailAb-2.5)*16.0)-0.5).x,abs(fract((detailAb-2.5)*16.0)-0.5).y));
        detail+=vec3(0.055,0.13,0.14)*detailGrid*0.12;
        float detailSweep=exp(-abs(panelLocal.y-0.72*sin(uTime*0.12))*42.0);
        detail+=vec3(0.64,0.83,0.77)*detailSweep*0.12;
        c=mix(c,detail,0.98);
    }
    float border=1.0-smoothstep(0.012,0.035,1.0-panelEdge);
    if(panelEdge<1.04)c=mix(c,vec3(1.0,0.78,0.45),border*0.92);
    vec2 screen=abs(2.0*pixel/uResolution-1.0);
    float edge=max(screen.x,screen.y);
    float frame=1.0-smoothstep(0.985,0.997,edge);
    c=mix(c,vec3(0.22,0.39,0.40),frame*0.16);
    float vignette=1.0-0.14*smoothstep(0.82,1.9,length(p));
    c*=vignette;
    color=vec4(clamp(c,0.0,1.0),1.0);
}
