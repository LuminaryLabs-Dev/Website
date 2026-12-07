// Cyanotype Herbarium — layered botanical cyanotype plate.
float strokeD(vec2 p,vec2 a,vec2 b,float r){return seg(p,a,b)-r;}
float leafD(vec2 p,vec2 a,vec2 b,float width,float bend){
    vec2 axis=b-a; float L=max(length(axis),.0001); vec2 dir=axis/L,n=vec2(-dir.y,dir.x); vec2 q=p-a;
    float u=dot(q,dir)/L,uc=clamp(u,0.,1.),hw=width*pow(max(0.,sin(PI*uc)),.82);
    return max(abs(dot(q,n)-bend*width*sin(PI*uc))-hw,max(-u,u-1.)*L);
}
float fernSdf(vec2 q,float t){
    q.x-=.12*sin(q.y*2.8+t*.3);
    float d=max(abs(q.x)-.009,max(-.87-q.y,q.y-.82));
    for(int i=0;i<15;i++){
        float k=float(i)/14.,y=-.72+1.48*k;
        float w=.40*(1.-.72*k)*sin(PI*(.12+.8*k))*(.90+.10*sin(float(i)*2.4));
        for(int j=0;j<2;j++){
            float s=float(j)*2.-1.; vec2 v=rot(-s*(1.02+.25*k))*vec2(q.x-s*.018,q.y-y);
            v.y-=w*.82; float f=length(v/vec2(w*.14,w*.82))-1.; d=min(d,f*w*.14);
        }
    }
    return d;
}
float fernVeins(vec2 q,float t){
    q.x-=.12*sin(q.y*2.8+t*.3); float d=strokeD(q,vec2(0.,-.85),vec2(0.,.82),.0022);
    for(int i=0;i<15;i++){
        float k=float(i)/14.,y=-.72+1.48*k;
        float w=.40*(1.-.72*k)*sin(PI*(.12+.8*k))*(.90+.10*sin(float(i)*2.4)); float theta=1.02+.25*k;
        for(int j=0;j<2;j++){
            float s=float(j)*2.-1.; vec2 base=vec2(s*.018,y),dir=vec2(-s*sin(theta),cos(theta));
            vec2 tip=base+dir*(1.64*w); d=min(d,strokeD(q,base,tip,.0018));
            for(int v=0;v<2;v++){
                float u=.36+.28*float(v); vec2 c=mix(base,tip,u),n=vec2(-dir.y,dir.x);
                float hw=w*.14*sqrt(max(0.,1.-pow(2.*u-1.,2.)));
                d=min(d,strokeD(q,c,c+n*hw*(-s)*.86,.00115));
            }
        }
    }
    return d;
}
float sprigSdf(vec2 q,float t){
    q.x-=.035*sin(q.y*3.+t*.5); float d=strokeD(q,vec2(0.,-.64),vec2(0.,.64),.0055);
    for(int i=0;i<7;i++){
        float k=float(i)/6.,y=-.52+.99*k,len=.33*(1.-.2*k);
        for(int j=0;j<2;j++){
            float s=float(j)*2.-1.; vec2 a=vec2(0.,y),b=vec2(s*len,y+.15),axis=b-a;
            float L=max(length(axis),.001); vec2 dir=axis/L,n=vec2(-dir.y,dir.x),z=q-a;
            float u=dot(z,dir)/L,uc=clamp(u,0.,1.),hw=.056*pow(max(0.,sin(PI*uc)),.84);
            d=min(d,max(abs(dot(z,n)-.025*s*sin(PI*uc))-hw,max(-u,u-1.)*L));
        }
    }
    return d;
}
float sprigVeins(vec2 q,float t){
    q.x-=.035*sin(q.y*3.+t*.5); float d=strokeD(q,vec2(0.,-.64),vec2(0.,.64),.0018);
    for(int i=0;i<7;i++){
        float k=float(i)/6.,y=-.52+.99*k,len=.33*(1.-.2*k);
        for(int j=0;j<2;j++){
            float s=float(j)*2.-1.; vec2 a=vec2(0.,y),b=vec2(s*len,y+.15),axis=b-a;
            float L=max(length(axis),.001); vec2 dir=axis/L,n=vec2(-dir.y,dir.x); vec2 c=mix(a,b,.43);
            d=min(d,strokeD(q,a,b,.0016)); d=min(d,strokeD(q,c,c+n*.034*(-s),.0011));
        }
    }
    return d;
}
float flowerSdf(vec2 q,float t){
    float d=strokeD(q,vec2(0.,-.78),vec2(0.,-.10),.0055);
    for(int i=0;i<12;i++){
        float a=6.2831853*float(i)/12.+.035*sin(t*.3+float(i)*1.7); vec2 dir=vec2(cos(a),sin(a));
        d=min(d,leafD(q,dir*.045,dir*(.34+.018*sin(t*.24+float(i))),.043,0.));
    }
    return min(d,length(q)-.066);
}
float flowerVeins(vec2 q,float t){
    float d=abs(length(q)-.082)-.0017;
    for(int i=0;i<12;i++){
        float a=6.2831853*float(i)/12.+.035*sin(t*.3+float(i)*1.7); vec2 dir=vec2(cos(a),sin(a));
        d=min(d,strokeD(q,dir*.052,dir*.35,.00125));
    }
    for(int i=0;i<7;i++){
        float a=6.2831853*float(i)/7.; vec2 c=vec2(cos(a),sin(a))*.038;
        d=min(d,length(q-c)-.0032);
    }
    return d;
}
void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=uvp(pixel); float t=uTime,aa=2./min(uResolution.x,uResolution.y),aspect=uResolution.x/uResolution.y;
    float square=smoothstep(.72,.95,aspect)*(1.-smoothstep(1.08,1.35,aspect));
    float wide=smoothstep(1.12,1.55,aspect),portrait=1.-smoothstep(.68,.90,aspect);
    float extraWide=smoothstep(1.8,2.3,aspect);
    float sideX=.68*square+1.08*wide+.34*extraWide,sideY=.95*portrait+.52*square;
    vec2 mainQ=vec2(0.); float mainD=1e3,mainV=1e3;
    if(abs(p.x)<.55 && abs(p.y+.035)<.80){
        mainQ=rot(.025*sin(t*.29))*(p-vec2(0.,-.035))/.79;
        mainD=fernSdf(mainQ,t); if(mainD<.018) mainV=fernVeins(mainQ,t);
    }
    vec2 sprigQ=vec2(0.); float sprigD=1e3,sprigV=1e3;
    if(abs(p.x+sideX)<.34 && abs(p.y-sideY)<.37){
        sprigQ=rot(.48+.025*sin(t*.25))*(p-vec2(-sideX,sideY))/.43;
        sprigD=sprigSdf(sprigQ,t+1.2); if(sprigD<.018) sprigV=sprigVeins(sprigQ,t+1.2);
    }
    vec2 flowerQ=vec2(0.); float flowerD=1e3,flowerV=1e3;
    if(abs(p.x-sideX)<.24 && abs(p.y+sideY)<.36){
        flowerQ=rot(-.27+.018*cos(t*.31))*(p-vec2(sideX,-sideY))/.41;
        flowerD=flowerSdf(flowerQ,t+2.); if(flowerD<.018) flowerV=flowerVeins(flowerQ,t+2.);
    }
    float m=1.-smoothstep(-aa/.79,aa/.79,mainD),s=1.-smoothstep(-aa/.43,aa/.43,sprigD),f=1.-smoothstep(-aa/.41,aa/.41,flowerD);
    float mv=1.-smoothstep(.001,.0035,mainV),sv=1.-smoothstep(.0009,.003,sprigV),fv=1.-smoothstep(.0009,.003,flowerV);
    float cloud=noise2(p*2.8+vec2(.6,2.7));
    float fiber=noise2(vec2(pixel.x*.095,pixel.y*1.1));
    float grain=noise2(pixel*.28);
    float wash=noise2(p*vec2(2.1,4.4)+vec2(t*.006,0.));
    float paper=.42*(cloud-.5)+.28*(fiber-.5)+.18*(grain-.5)+.12*(wash-.5);
    float vignette=1.-smoothstep(.72,1.9,length(p*vec2(.84,1.0)));
    vec3 dark=vec3(.006,.027,.084),mid=vec3(.019,.112,.218),blue=vec3(.052,.235,.35);
    vec3 bg=mix(dark,mid,sat(.30+.32*(p.y+1.)+.16*(cloud-.5)+.045*sin(t*.18+p.x*.8)));
    bg=mix(bg,blue,.105*(1.-vignette)); bg*=.88+.12*vignette; bg+=paper*.034;
    bg+=vec3(.0015,.006,.011)*sin(p.y*2.1+t*.08);
    float pigment=grain;
    vec3 fernInk=vec3(.84,.92,.86)*(.965+.045*(pigment-.5));
    vec3 sprigInk=vec3(.48,.73,.78)*(.97+.05*(pigment-.5));
    vec3 flowerInk=vec3(.86,.92,.84)*(.97+.04*(pigment-.5));
    vec3 c=bg;
    c=mix(c,sprigInk,s*.82); c=mix(c,flowerInk,f*.91); c=mix(c,fernInk,m*.98);
    c=mix(c,vec3(.075,.265,.37),mv*m*.69);
    c=mix(c,vec3(.10,.335,.43),sv*s*.70);
    c=mix(c,vec3(.12,.345,.43),fv*f*.62);
    float bleed=exp(-abs(mainD)*42.)*m+exp(-abs(sprigD)*36.)*s+exp(-abs(flowerD)*36.)*f;
    c+=bleed*vec3(.009,.021,.029);
    float exposure=.5+.5*sin(t*.21+p.x*1.15); c*=.99+.01*exposure;
    float frameX=aspect>1.?aspect-.075:.925,frameY=aspect>1.?.925:1./aspect-.075;
    float frame=min(abs(abs(p.x)-frameX),abs(abs(p.y)-frameY));
    float inner=min(abs(abs(p.x)-(frameX-.026)),abs(abs(p.y)-(frameY-.026)));
    float frameInk=1.-smoothstep(.0018,.005,frame),innerInk=1.-smoothstep(.0015,.004,inner);
    c=mix(c,vec3(.16,.39,.50),frameInk*.34+innerInk*.13);
    float ticks=0.;
    for(int i=0;i<4;i++){
        float sx=(i<2)?-1.:1.,sy=(i==0||i==2)?-1.:1.; vec2 a=vec2(sx*(frameX-.055),sy*(frameY-.055));
        ticks=max(ticks,1.-smoothstep(.001,.0035,seg(p,a,a+vec2(-sx*.045,0.))));
        ticks=max(ticks,1.-smoothstep(.001,.0035,seg(p,a,a+vec2(0.,-sy*.045))));
    }
    c=mix(c,vec3(.28,.52,.60),ticks*.32);
    color=vec4(clamp(c,0.,1.),1.);
}