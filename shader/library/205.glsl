// Pearlescent Bead Abacus: thin-film spectral phase, GGX microfacets and a walnut/brass kinetic instrument.
vec3 pearlescentGGX(vec3 base,vec3 n,float seed,float micro){
    float nv=max(.025,n.z);
    float eta=1.36;
    float cosFilm=sqrt(max(.08,1.-(1.-nv*nv)/(eta*eta)));
    float optical=(286.+112.*micro)*2.*eta*cosFilm;
    float phase=fract(optical*.00158+seed*.031);
    vec3 film=vec3(1.-abs(phase*2.-1.),1.-abs(fract(phase+.333)*2.-1.),1.-abs(fract(phase+.666)*2.-1.));
    vec3 tint=vec3(.76,.87,1.04)+.48*(film-.5);
    vec3 pearl=base*tint+film*.035;

    // Shared GGX studio lighting from the gallery's common shader library.
    float rough=.19+.035*micro;
    vec3 lit=studio(pearl,.045,rough,n,vec3(0.,0.,1.));
    float edge=1.-nv;
    float edge2=edge*edge;
    float edge5=edge2*edge2*edge;
    vec3 fres=vec3(.04)+vec3(.96)*edge5;
    lit+=fres*(vec3(.22,.34,.53)*(.16+.22*edge)+vec3(.18,.105,.065)*.12);
    lit+=film*edge2*.11;
    return lit;
}
void mainImage(out vec4 color,in vec2 px){
    vec2 p=uvp(px);
    float t=uTime*.44;
    float r2=dot(p,p);
    vec3 c=mix(vec3(.0025,.0045,.009),vec3(.018,.028,.045),exp(-r2*.40));

    // Pixels outside the instrument never enter the bead loops.
    if(abs(p.x)>.946 || abs(p.y)>.946){color=vec4(clamp(tone(c),0.,1.),1.);return;}

    float outer=max(abs(p.x)-.94,abs(p.y)-.94);
    float inner=max(abs(p.x)-.795,abs(p.y)-.795);
    float frameMask=(1.-smoothstep(0.,.006,outer))*smoothstep(0.,.006,inner);
    vec2 wp=abs(p.x)>abs(p.y)?vec2(p.x,p.y):vec2(p.y,p.x);
    float grain=.5+.5*sin(wp.x*66.+sin(wp.x*8.+wp.y*3.)*.72);
    float pores=.5+.5*sin(wp.x*182.+wp.y*11.);
    vec3 walnut=mix(vec3(.026,.010,.006),vec3(.16,.060,.024),.42*grain+.10*pores+.20);
    c=mix(c,walnut,frameMask);
    c+=vec3(.24,.125,.048)*(1.-smoothstep(.0,.012,abs(outer)))*.46;
    c+=vec3(.48,.29,.12)*(1.-smoothstep(.0,.010,abs(inner)))*.40;
    c-=vec3(.010,.005,.002)*(1.-smoothstep(.0,.014,abs(inner-.014)))*.28;

    // Fasteners belong to the surround; draw them before returning from its region.
    if(abs(p.x)>.795 || abs(p.y)>.795){
        float s0=dot(p-vec2(-.855,-.855),p-vec2(-.855,-.855));
        float s1=dot(p-vec2(.855,-.855),p-vec2(.855,-.855));
        float s2=dot(p-vec2(-.855,.855),p-vec2(-.855,.855));
        float s3=dot(p-vec2(.855,.855),p-vec2(.855,.855));
        float screw2=min(min(s0,s1),min(s2,s3));
        float screwMask=1.-smoothstep(.00022,.00052,screw2);
        c=mix(c,vec3(.055,.026,.010),screwMask);
        float screwRing=smoothstep(.00027,.00036,screw2)*(1.-smoothstep(.00042,.00058,screw2));
        c+=vec3(.42,.24,.09)*screwRing*.50;
        color=vec4(clamp(tone(c),0.,1.),1.);return;
    }

    for(int i=0;i<5;i++){
        float row=float(i)-2.;
        float y=row*.30;
        float railMask=1.-smoothstep(.735,.765,abs(p.x));
        float rail=abs(p.y-y);
        float railBody=1.-smoothstep(.002,.010,rail);
        float railGlint=1.-smoothstep(.0008,.0035,abs(p.y-(y+.002)));
        c+=vec3(.085,.044,.018)*railBody*railMask;
        c+=vec3(.34,.19,.072)*railGlint*railMask*.62;
        float tickPhase=abs(fract((p.x+.72)*17.)-.5);
        float tickMask=1.-smoothstep(.025,.075,tickPhase);
        float tickLine=1.-smoothstep(.002,.008,abs(p.y-(y+.043)));
        c+=vec3(.22,.125,.045)*tickLine*tickMask*railMask*.42;

        for(int j=0;j<5;j++){
            float k=float(j);
            float seed=row*5.+k;
            float split=2.+1.72*sin(t+row*.66);
            float group=smoothstep(-.34,.34,k-split);
            float x=(k-2.)*.235-.12+.24*group;
            x+=.010*sin(uTime*.68+row*.57+k*.29);
            vec2 sh=vec2((p.x-(x+.034))/.15,(p.y-(y-.052))/.071);
            float shadow2=dot(sh,sh);
            c*=1.-.16*(1.-smoothstep(.10,1.9,shadow2));
            vec2 q=(p-vec2(x,y))/.112;
            float d=dot(q,q);
            if(d<1.004){
                float mask=1.-smoothstep(.989,1.004,d);
                float z=sqrt(max(.0001,1.-d));
                float micro=.5+.5*sin(d*3.2+seed*1.37);
                vec3 n=vec3(q,z);
                float variation=fract(seed*.618034);
                vec3 base=mix(vec3(.31,.55,.72),vec3(.78,.54,.72),variation);
                base=mix(base,vec3(.87,.75,.58),.16+.10*fract(seed*.381966));
                vec3 bead=pearlescentGGX(base,n,seed,micro);
                c=mix(c,bead,mask);
            }
        }
        float end0=dot(p-vec2(-.735,y),p-vec2(-.735,y));
        float end1=dot(p-vec2(.735,y),p-vec2(.735,y));
        float ends2=min(end0,end1);
        float ferrule=1.-smoothstep(.00030,.00052,ends2);
        c=mix(c,vec3(.19,.095,.030),ferrule);
        float ferruleRing=smoothstep(.00032,.00042,ends2)*(1.-smoothstep(.00048,.00068,ends2));
        c+=vec3(.48,.29,.11)*ferruleRing*.55;
    }
    color=vec4(clamp(tone(c),0.,1.),1.);
}