// Sunlit sand ribbons spiral through a desert dust devil.
void mainImage(out vec4 color,in vec2 px){
    vec2 p=uvp(px);
    vec3 ro=vec3(0.,.76,3.55);
    vec3 rd=normalize(vec3(p.x*.96,p.y-.095,-2.72));
    float farLine=-.30+.052*sin(p.x*1.9+.55)+.022*sin(p.x*4.7-1.25);
    float midLine=-.425+.042*sin(p.x*2.65+.8)+.018*sin(p.x*8.-1.);
    float dune=-.535+.062*sin(p.x*2.2+.15)+.026*sin(p.x*6.5+1.05)+.009*sin(p.x*16.8);
    float skyT=smoothstep(-.57,.98,p.y);
    vec3 bg=mix(vec3(.60,.265,.115),vec3(.038,.092,.17),skyT);
    bg+=vec3(.22,.085,.03)*exp(-((p.y+.17)*3.2)*((p.y+.17)*3.2));
    vec2 sunP=p-vec2(-.70,.48);float sunD=dot(sunP,sunP);
    bg+=vec3(.28,.095,.025)*exp(-sunD*11.)+vec3(1.95,1.32,.70)*exp(-sunD*1050.);
    if(p.y<farLine)bg=mix(vec3(.16,.067,.037),vec3(.29,.115,.052),sat((p.y+1.05)*.67));
    if(p.y<midLine)bg=mix(vec3(.18,.064,.025),vec3(.35,.135,.048),sat((p.y+1.)*.72));
    float strata=.5+.5*sin(p.x*18.5+p.y*41.+sin(p.x*5.1)*.45);
    if(p.y<dune){float slope=sat((p.y+1.2)*.61);vec3 sand=mix(vec3(.055,.018,.007),vec3(.37,.145,.047),slope);bg=sand*(.78+.22*strata);}
    float crest=exp(-abs(p.y-dune)*110.);bg+=vec3(.32,.14,.047)*crest;
    float shadow=exp(-((p.x-.25)*3.4)*((p.x-.25)*3.4)-((p.y-dune+.016)*27.)*((p.y-dune+.016)*27.));bg*=1.-.34*shadow;

    vec3 sum=vec3(0.);float trans=1.;
    int steps=uQuality>.5?20:14;
    float t0=1.30,t1=5.50,ds=(t1-t0)/float(steps);
    vec3 sunDir=normalize(vec3(-.60,.53,.60));
    for(int i=0;i<20;i++){
        if(i>=steps||abs(p.x)>1.08||p.y<-.93)break;
        vec3 q=ro+rd*(t0+(float(i)+.5)*ds);
        float h=q.y;float hn=clamp(h/1.96,0.,1.);
        vec2 center=vec2(.105*sin(h*1.72+uTime*.34),.078*cos(h*2.05-uTime*.26));
        vec2 local=q.xz-center;float r=length(local);float a=atan(local.y,local.x);
        float radius=.068+.225*max(0.,sin(PI*.84*hn))+.025*hn;
        float width=.125+.018*hn;
        float radial=(r-radius)/width;
        float shell=exp(-radial*radial);
        float core=exp(-((r/(radius*.72))*(r/(radius*.72)))*1.4);
        float outerD=(r-radius*1.45)/(width*2.0);float outer=exp(-outerD*outerD);
        float envelope=smoothstep(.018,.14,h)*(1.-smoothstep(1.62,1.97,h));
        float phase=a-h*4.65+uTime*1.38+.38*sin(h*2.6-uTime*.18);
        float c=max(0.,cos(phase*1.5));float ribbon=c*c;c=ribbon*ribbon;ribbon=c*c;
        float broad=.30+.70*(.5+.5*sin(phase*2.15));
        float skirtD=((h-.105)/.13)*((h-.105)/.13)+((r-.31)/.25)*((r-.31)/.25);
        float skirt=exp(-skirtD);
        float density=envelope*(.32*shell*broad+.98*shell*ribbon+.16*outer+.12*core)+.42*skirt;
        float op=1.-exp(-density*5.6*ds);
        vec3 radialN=normalize(vec3(local.x,.15,local.y)+vec3(.0001));
        float facing=sat(.5+.5*dot(radialN,sunDir));
        float forward=.55+.45*pow(sat(dot(-rd,sunDir)),2.);
        float lit=sat(.16+.44*facing+.62*ribbon+.08*outer);
        vec3 dust=mix(vec3(.14,.032,.008),vec3(2.15,1.03,.30),lit);
        sum+=trans*op*dust*forward;
        trans*=1.-op;
    }
    color=vec4(tone(sum+trans*bg),1.);
}
