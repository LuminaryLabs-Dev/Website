// Lacquer Inlay — sculpted maki-e fan medallion over a restrained repeating lacquer field.
vec4 fanField(vec2 f,float lineWidth){
    float r=length(f);
    float a=atan(f.y,f.x+0.00001);
    float outer=0.462+0.009*cos(a*14.0);
    float spoke=r*abs(sin(a*7.0));
    float ringA=abs(r-0.155);
    float ringB=abs(r-0.300);
    float ringC=abs(r-0.405);
    float rim=abs(r-outer);
    float innerRim=abs(r-(outer-0.020));
    float hub=abs(r-(0.052+0.007*cos(a*7.0)));
    float d=min(min(spoke,min(ringA,ringB)),min(min(ringC,rim),min(innerRim,hub)));
    float aa=fwidth(d)+0.00055;
    float mask=step(0.0,f.y)*(1.0-smoothstep(outer,outer+0.024,r));
    float foil=(1.0-smoothstep(lineWidth,lineWidth+aa*1.7,d))*mask;
    float channel=(1.0-smoothstep(lineWidth*2.7,lineWidth*2.7+aa*2.0,d))*mask;
    return vec4(foil,max(channel-foil,0.0),mask,d);
}

float fanHeight(vec2 f,float lineWidth){
    float r=length(f),a=atan(f.y,f.x+0.00001);
    float outer=0.462+0.009*cos(a*14.0);
    float d=min(min(r*abs(sin(a*7.0)),min(abs(r-0.155),abs(r-0.300))),min(min(abs(r-0.405),abs(r-outer)),min(abs(r-(outer-0.020)),abs(r-(0.052+0.007*cos(a*7.0))))));
    float mask=step(0.0,f.y)*(1.0-smoothstep(outer,outer+0.024,r));
    float raised=(1.0-smoothstep(lineWidth*0.7,lineWidth*3.0,d))*mask;
    float recessed=(1.0-smoothstep(lineWidth*2.2,lineWidth*6.0,d))*mask-raised*0.70;
    return 0.018*raised-0.006*max(recessed,0.0);
}

void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=(2.0*pixel-uResolution)/uResolution.y;
    float t=uTime;
    float aspect=uResolution.x/uResolution.y;

    vec2 q=p*vec2(1.72,1.98);
    float row=floor(q.y); q.x+=0.5*mod(row,2.0);
    vec2 bgF=fract(q)-vec2(0.5,0.0);
    vec4 bg=fanField(bgF,0.0055);

    float heroScale=max(0.60,0.462/(aspect*0.72));
    float heroRadius=0.462/heroScale;
    vec2 heroCenter=vec2(0.0,-0.48*heroRadius);
    vec2 heroF=(p-heroCenter)*heroScale;
    vec4 hero=fanField(heroF,0.0065);
    float panelRadius=1.12*heroRadius;
    float panelDist=length(p-heroCenter);
    float upperPanel=step(0.0,p.y-heroCenter.y);
    float panelMask=upperPanel*(1.0-smoothstep(panelRadius-0.018,panelRadius+0.018,panelDist));
    float panelRing=upperPanel*(1.0-smoothstep(0.003,0.009,abs(panelDist-panelRadius)));
    float panelInner=upperPanel*(1.0-smoothstep(0.003,0.008,abs(panelDist-(panelRadius-0.020))));

    float bgHeight=fanHeight(bgF,0.0055);
    float heroHeight=fanHeight(heroF,0.0065);
    float h=bgHeight*0.25+heroHeight*panelMask;
    vec3 n=normalize(vec3(-dFdx(h)*20.0,-dFdy(h)*20.0,1.0));
    vec3 v=normalize(vec3(0.0,0.0,1.3));

    float marbling=fb(p*2.1+vec2(0.02*sin(p.y*3.0+t*0.02),0.0));
    vec3 base=mix(vec3(0.005,0.00025,0.0011),vec3(0.044,0.0014,0.0052),smoothstep(0.30,0.82,marbling));
    vec3 panelBase=mix(vec3(0.004,0.00018,0.0008),vec3(0.025,0.0007,0.0028),smoothstep(0.22,0.8,marbling));
    vec3 lacquer=studio(mix(base,panelBase,panelMask),0.025,0.155,n,v)*0.50;

    float sweepCenter=1.08*sin(t*0.17);
    float sweepCoord=p.x+0.25*p.y-sweepCenter;
    float sweep=exp(-sweepCoord*sweepCoord*2.5);
    float glint=exp(-sweepCoord*sweepCoord*9.0);
    float lacquerSweep=exp(-sweepCoord*sweepCoord*1.0);
    vec3 gold=vec3(0.88,0.46,0.105)*(0.82+0.18*max(dot(n,normalize(vec3(-0.25,0.5,1.0))),0.0));
    gold+=vec3(0.70,0.38,0.12)*sweep+vec3(0.95,0.62,0.24)*glint;

    float bgFoil=bg.x*(1.0-0.82*panelMask);
    float heroFoil=hero.x*panelMask;
    vec3 c=lacquer;
    c=mix(c,gold*0.42,bgFoil*0.52);
    c=mix(c,gold,heroFoil);
    c=mix(c,c*0.48,clamp(bg.y*0.22+hero.y*panelMask*0.48,0.0,0.55));
    c=mix(c,gold*0.78,max(panelRing,panelInner*0.56));
    float baseLine=upperPanel*(1.0-smoothstep(0.003,0.010,abs(p.y-heroCenter.y)))*(1.0-smoothstep(panelRadius-0.01,panelRadius+0.01,abs(p.x)));
    c=mix(c,gold*0.62,baseLine*0.42);
    c+=vec3(0.13,0.022,0.014)*lacquerSweep*(0.35+0.65*panelMask);

    float frameX=abs(abs(p.x)-(aspect-0.068));
    float frameY=abs(abs(p.y)-0.925);
    float frameD=min(frameX,frameY);
    float frame=1.0-smoothstep(0.003,0.010,frameD);
    float frame2=1.0-smoothstep(0.003,0.008,abs(frameD-0.014));
    c=mix(c,gold*0.72,max(frame,frame2*0.45));

    float vignette=1.0-0.14*smoothstep(0.55,1.9,length(p*vec2(0.72,1.0)));
    c=tone(c*vignette);
    color=vec4(clamp(c,0.0,1.0),1.0);
}
