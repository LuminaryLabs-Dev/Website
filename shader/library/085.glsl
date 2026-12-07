// Pollen Drift: golden grains follow layered wind and gentle canopy eddies.
vec2 pollenWind(vec2 p,float t){
    return vec2(.28+.11*sin(p.y*1.25+t*.15),
                .12+.09*cos(p.x*1.02-t*.12));
}
vec2 pollenCurl(vec2 p,float t){
    return .075*vec2(sin(p.y*1.7+t*.055),-cos(p.x*1.35-t*.045));
}
void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=uvp(pixel);
    float t=uTime;
    float aspect=uResolution.x/max(1.,uResolution.y);
    vec2 sunPos=vec2(-.61*aspect,.69);
    vec2 sunDelta=(p-sunPos)*vec2(.94,1.22);
    float sun=exp(-dot(sunDelta,sunDelta)*3.15);
    float axisA=p.x-(sunPos.x+(sunPos.y-p.y)*.31);
    float cloud=noise2(p*vec2(1.5,2.0)+vec2(0.,t*.014));
    float shaft=exp(-axisA*axisA*8.0)*smoothstep(-.48,.88,p.y)*(.62+.38*cloud);
    vec3 deep=vec3(.0035,.014,.021);
    vec3 forest=vec3(.010,.047,.040);
    vec3 c=mix(deep,forest,sat(.30+.30*(p.y+1.)+.08*(cloud-.5)));
    c+=sun*vec3(.17,.108,.041);
    c+=shaft*.115*vec3(.92,.68,.31);
    c+=.009*(cloud-.5);
    c*=1.-.20*smoothstep(.62,2.05,length(p*vec2(.78,1.0)));

    vec2 flow=pollenWind(p,t);
    vec2 curl=pollenCurl(p,t);
    float stream=.5+.5*sin(p.y*2.25+p.x*.48+sin(p.x*1.1+t*.04)-t*.12);
    float density=.80+.20*stream;
    for(int layer=0;layer<4;layer++){
        float z=float(layer);
        float scale=3.25+z*2.38;
        vec2 q=(p+curl*(.55+.08*z))*scale+vec2(t*(.49+z*.14),-t*(.20+z*.05));
        q+=flow*(.13+.02*z);
        q.x+=.13*sin(q.y*.70+t*.14+z*.8);
        q.y+=.075*sin(q.x*.54-t*.10+z*1.3);
        vec2 cell=floor(q),f=fract(q);
        if(layer==3&&uQuality<.5)continue;
        mat2 layerRotation=rot(-.22+.07*z);
        for(int j=-1;j<=1;j++){
            for(int i=-1;i<=1;i++){
                if(layer>=2&&i!=0&&j!=0)continue;
                vec2 d=vec2(float(i),float(j));
                vec2 id=cell+d;
                vec2 jitter=vec2(h2(id+vec2(z*29.7,2.3)),h2(id+vec2(17.9,z*19.1)));
                float seed=h2(id+vec2(8.7,z*11.3));
                if(seed<.45)continue;
                float life=smoothstep(.45,.84,seed)*density;
                float hero=step(.93,seed);
                vec2 local=layerRotation*(f-(d+jitter));
                float size=mix(.19,.050,z/3.)*mix(.82,1.18,jitter.x)*mix(1.,1.45,hero);
                float elong=1.05+.55*jitter.y;
                vec2 shaped=local/vec2(size*elong,size*.82);
                float r2=dot(shaped,shaped);
                float body=exp(-r2*1.15);
                float core=exp(-r2*6.2);
                float glint=(1.-smoothstep(0.,.10,r2))*hero;
                float depth=mix(.72,.46,z/3.);
                float bodyWeight=mix(.12,.035,z/3.);
                float coreWeight=mix(.36,.58,z/3.);
                vec3 pollen=mix(vec3(1.08,.40,.075),vec3(1.18,.93,.58),sat(.22+.86*seed));
                c+=pollen*life*depth*(body*bodyWeight+core*coreWeight+glint*.18);
            }
        }
    }
    color=vec4(tone(c),1.);
}
