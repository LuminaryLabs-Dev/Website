vec2 complexMul(vec2 a,vec2 b){return vec2(a.x*b.x-a.y*b.y,a.x*b.y+a.y*b.x);}

void mainImage(out vec4 color,in vec2 pixel){
    float t=uTime;
    float aspect=uResolution.x/max(1.,uResolution.y);
    float portrait=1.-smoothstep(.78,1.28,aspect);
    vec2 focus=vec2(mix(.10,-.01,portrait),mix(.07,.33,portrait));
    vec2 p=uvp(pixel)-focus;
    float zoom=.0024*exp(.11*sin(t*.22));
    p=rot(.025*sin(t*.11))*p;
    vec2 center=vec2(-.743643887,.131825904)+vec2(.000012*sin(t*.13),.000010*cos(t*.17));
    vec2 c=center+p*zoom;
    vec2 z=vec2(0.),dz=vec2(0.);
    float m=0.,iterations=0.;
    float trapRing=10.,trapCross=10.,trapPetal=10.,trapKnot=10.;
    float ringRadius=.66+.008*sin(t*.22);
    float ringRadius2=ringRadius*ringRadius;
    int limit=uQuality<.5?64:112;
    for(int i=0;i<112;i++){
        if(i>=limit)break;
        dz=2.*complexMul(z,dz)+vec2(1.,0.);
        z=complexMul(z,z)+c;
        m=dot(z,z);
        trapRing=min(trapRing,abs(m-ringRadius2));
        trapCross=min(trapCross,abs(z.x*z.y));
        trapPetal=min(trapPetal,abs(z.x*z.x-z.y*z.y));
        trapKnot=min(trapKnot,abs(z.x*z.y*(z.x-z.y)*(z.x+z.y)));
        iterations=float(i)+1.;
        if(m>64.)break;
    }
    float radius=sqrt(max(m,1.0001));
    float smoothIter=iterations;
    if(m>64.)smoothIter=iterations+1.-log2(max(1.,log2(max(2.,radius))));
    float distanceEstimate=0.;
    if(m>64.)distanceEstimate=.5*log(radius)*radius/max(length(dz),1e-7);
    float pixelWorld=2.*zoom/max(1.,min(uResolution.x,uResolution.y));
    float distancePixels=distanceEstimate/max(pixelWorld,1e-9);
    float edgeCore=m>64.?exp(-distancePixels*9.):0.;
    float edgeHalo=m>64.?exp(-distancePixels*2.):0.;
    float ringLine=1.-smoothstep(.00025,.003,trapRing);
    float crossLine=1.-smoothstep(.00004,.0006,trapCross);
    float petalLine=1.-smoothstep(.00012,.0016,trapPetal);
    float knotLine=1.-smoothstep(.0000005,.00003,trapKnot);
    float filigree=clamp(.38*ringLine+.25*crossLine+.22*petalLine+.15*knotLine,0.,1.);
    float band=.5+.5*cos(smoothIter*.38+filigree*1.1);
    vec3 abyss=vec3(.005,.013,.026);
    vec3 ocean=vec3(.014,.065,.085);
    vec3 deepTeal=vec3(.020,.13,.17);
    vec3 exterior=mix(abyss,ocean,.28+.38*band)+deepTeal*pow(band,5.)*.20;
    vec3 interior=abyss+vec3(.004,.020,.030)*filigree;
    vec3 col=m>64.?exterior:interior;
    float shimmer=.5+.5*sin(smoothIter*.17+filigree*2.6+t*.25);
    vec3 edgeColor=mix(vec3(.025,.43,.52),vec3(1.,.61,.25),shimmer);
    col+=edgeColor*(edgeCore*1.25+edgeHalo*.065);
    col+=vec3(.92,.48,.20)*ringLine*.23;
    col+=vec3(.025,.43,.50)*crossLine*.14;
    col+=vec3(.28,.66,.62)*petalLine*.11;
    col+=vec3(1.,.82,.55)*knotLine*.17;
    float engraving=pow(max(0.,.5+.5*cos(smoothIter*.58+filigree)),14.);
    col+=vec3(.02,.18,.21)*engraving*.035;
    float haze=exp(-dot(p*.55,p*.55)*1.2);
    col+=vec3(.004,.018,.030)*haze;
    float vignette=1.-smoothstep(1.7,3.1,length(p));
    col*=.88+.12*vignette;
    col=col/(1.+col);
    col=pow(max(col,0.),vec3(.68));
    color=vec4(clamp(col,0.,1.),1.);
}
