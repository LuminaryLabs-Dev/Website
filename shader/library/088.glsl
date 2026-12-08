float arcBase(float h,float t,float seed){
    return -.018+sin(h*5.2+t*.145+seed)*.125+sin(h*9.3-t*.12+seed*1.7)*.048
        +sin(h*29.0+t*1.62+seed)*.016+sin(h*73.0-t*1.17+seed*1.8)*.0045;
}
float arcPath(float y,float t,float seed){
    float h=clamp((y+.96)/1.92,0.,1.);
    return arcBase(h,t,seed)+(noise2(vec2(h*26.0,seed+2.4+t*.29))-.5)*.028;
}
float arcAnchor(float y,float t,float seed){
    return arcBase(clamp((y+.96)/1.92,0.,1.),t,seed);
}
vec3 arcFilament(vec2 p,vec2 a,vec2 b,float seed,float t,float rough,float width){
    vec2 v=b-a;
    float len=max(length(v),.0001);
    vec2 tangent=v/len;
    vec2 normal=vec2(-tangent.y,tangent.x);
    vec2 rel=p-a;
    float u=dot(rel,tangent)/len;
    if(u<-.075||u>1.035)return vec3(0.);
    float s=clamp(u,0.,1.);
    float jag=sin(s*31.0+seed+t*.62)*.68+sin(s*79.0-seed*1.45-t*.31)*.32;
    float center=jag*rough*(4.*s*(1.-s));
    float lateral=abs(dot(rel,normal)-center);
    float edge=smoothstep(-.075,.025,u)*(1.-smoothstep(.87,1.035,u));
    float taper=.14+.86*sqrt(1.-s);
    float halo=edge/(1.+lateral*42.+lateral*lateral*7600.);
    float core=exp(-lateral/(width*taper+.00025))*edge;
    float wave=max(0.,cos(t*2.35-u*8.2+seed));
    float pulse=.66+.48*wave*wave*wave*wave;
    return vec3(halo,core,pulse);
}
void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=uvp(pixel);
    float t=uTime*.7;
    float cloud=noise2(p*2.25+vec2(.11,t*.019));
    float haze=exp(-abs(p.x+.02)*4.8)*exp(-abs(p.y)*.78);
    float vertical=clamp(p.y*.5+.5,0.,1.);
    vec3 c=mix(vec3(.0012,.003,.011),vec3(.0035,.008,.024),vertical);
    c+=vec3(.004,.010,.030)*cloud;
    c+=vec3(.009,.023,.082)*haze*(.22+.78*cloud);

    float d=abs(p.x-arcPath(p.y,t,3.));
    float envelope=1.-smoothstep(.87,1.04,abs(p.y));
    float travelling=max(0.,cos(t*2.05-p.y*4.6));
    float surge=.70+.42*travelling*travelling*travelling*travelling;
    float corona=1./(1.+d*5.8+d*d*50.);
    float halo=1./(1.+d*22.+d*d*600.);
    float sheath=exp(-d*70.);
    float core=exp(-d*315.);
    c+=vec3(.018,.052,.29)*corona*envelope*surge;
    c+=vec3(.055,.20,.86)*halo*envelope*surge;
    c+=vec3(.34,.30,1.28)*sheath*envelope*surge;
    c+=vec3(1.72,1.82,2.08)*core*envelope*surge;

    for(int i=0;i<5;i++){
        float k=float(i);
        float side=(i%2==0)?1.:-1.;
        float y=-.70+k*.34+.045*sin(k*3.7+t*.26);
        vec2 a=vec2(arcAnchor(y,t,3.),y);
        float len=.23+.28*(.5+.5*sin(k*2.9+1.15));
        float rise=.18*sin(k*2.32+.4)+.065*cos(k*1.55+t*.48);
        vec2 b=a+vec2(side*len,rise);
        vec3 primary=arcFilament(p,a,b,k+4.7,t,.031,.0042);
        c+=vec3(.018,.09,.48)*primary.x*primary.z*1.65;
        c+=vec3(.075,.29,1.12)*primary.x*primary.z*.9;
        c+=vec3(.42,.72,1.62)*primary.y*primary.z*.88;
        c+=vec3(1.35,1.62,2.0)*primary.y*primary.z*.64;

        if(uQuality>.5||i==1||i==3){
            float forkAt=.40+.19*sin(k*2.63+1.05);
            vec2 fork=mix(a,b,forkAt);
            float forkSide=(sin(k*2.1+.8)>0.)?1.:-1.;
            vec2 forkEnd=fork+vec2(side*(.105+.04*cos(k*3.1)),forkSide*(.14+.04*sin(k*2.4)));
            vec3 secondary=arcFilament(p,fork,forkEnd,k+13.2,t,.019,.0029);
            c+=vec3(.018,.105,.54)*secondary.x*secondary.z*1.5;
            c+=vec3(.14,.42,1.32)*secondary.x*secondary.z*.8;
            c+=vec3(.67,.91,1.78)*secondary.y*secondary.z*.82;
        }
    }

    float vignette=1.-.31*smoothstep(.58,1.62,length(p*vec2(.84,.94)));
    c*=vignette;
    color=vec4(tone(c),1.);
}
