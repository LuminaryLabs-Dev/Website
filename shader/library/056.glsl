// Cyanotype Herbarium — pressed botanical forms in Prussian-blue light.
float strokeD(vec2 p,vec2 a,vec2 b,float r){return seg(p,a,b)-r;}
float leafD(vec2 p,vec2 a,vec2 b,float width,float bend){
    vec2 axis=b-a;float L=max(length(axis),.0001);vec2 dir=axis/L,n=vec2(-dir.y,dir.x),q=p-a;
    float u=dot(q,dir)/L,uc=clamp(u,0.,1.);float center=bend*width*sin(PI*uc);
    float serr=abs(sin(PI*uc*9.));float serration=1.-.025*serr*serr*serr*serr;
    float wave=max(0.,sin(PI*uc));float halfW=width*wave*(1.+.18*(1.-wave))*(1.-.08*uc)*serration;
    return max(abs(dot(q,n)-center)-halfW,max(-u,u-1.)*L);
}
float leafVeins(vec2 p,vec2 a,vec2 b,float width,float bend,float fine){
    vec2 axis=b-a;float L=max(length(axis),.0001);vec2 dir=axis/L,n=vec2(-dir.y,dir.x);
    float d=strokeD(p,a,b,.00145*fine);
    for(int i=0;i<4;i++){
        float side=(i%2==0)?-1.:1.;
        float u=.22+.18*float(i),v=min(.94,u+.13);
        float wave=max(0.,sin(PI*v));float wv=width*wave*(1.+.18*(1.-wave));
        vec2 c=mix(a,b,u)+n*bend*width*sin(PI*u);
        vec2 e=mix(a,b,v)+n*(bend*width*sin(PI*v)+side*wv*.82);
        vec2 m=mix(c,e,.52)+n*(side*wv*.055);
        d=min(d,strokeD(p,c,m,.00086*fine));
        d=min(d,strokeD(p,m,e,.00086*fine));
    }
    if(uQuality>.5){
        for(int i=0;i<1;i++){
            float u=.39,v=min(.94,u+.075),side=1.;
            float wave=max(0.,sin(PI*v));float wv=width*wave*(1.+.18*(1.-wave));
            vec2 c=mix(a,b,u)+n*bend*width*sin(PI*u);
            vec2 e=mix(a,b,v)+n*(bend*width*sin(PI*v)+side*wv*.44);
            d=min(d,strokeD(p,c,e,.00048*fine));
        }
    }
    return d;
}
float fernD(vec2 q,float t){
    q.x-=.078*sin(q.y*2.15+t*.15);
    float d=strokeD(q,vec2(-.014,-.91),vec2(.024,.88),.0062);
    for(int i=0;i<13;i++){
        float k=float(i)/12.,y=-.72+1.40*k;
        float taper=pow(max(0.,sin(PI*(.08+.84*k))),.72);
        float len=.39*taper*(.92+.08*sin(float(i)*2.1));
        float w=.048*(.84+.16*sin(PI*k))*(.96+.04*sin(float(i)*2.3));
        for(int j=0;j<2;j++){
            float side=float(j)*2.-1.;
            vec2 a=vec2(.012*side,y);
            vec2 b=vec2(side*len,y+.108*(1.-.18*k)+.008*sin(float(i)*1.9)+side*.008*sin(t*.19+float(i)*.7));
            d=min(d,leafD(q,a,b,w,.145*side));
        }
    }
    return d;
}
float fernVeins(vec2 q,float t){
    q.x-=.078*sin(q.y*2.15+t*.15);
    float d=strokeD(q,vec2(-.014,-.91),vec2(.024,.88),.00175);
    for(int i=0;i<13;i++){
        float k=float(i)/12.,y=-.72+1.40*k;
        float taper=pow(max(0.,sin(PI*(.08+.84*k))),.72);
        float len=.39*taper*(.92+.08*sin(float(i)*2.1));
        float w=.048*(.84+.16*sin(PI*k))*(.96+.04*sin(float(i)*2.3));
        for(int j=0;j<2;j++){
            float side=float(j)*2.-1.;
            vec2 a=vec2(.012*side,y);
            vec2 b=vec2(side*len,y+.108*(1.-.18*k)+.008*sin(float(i)*1.9)+side*.008*sin(t*.19+float(i)*.7));
            d=min(d,leafVeins(q,a,b,w,.145*side,1.));
        }
    }
    return d;
}
float sprigD(vec2 q,float t){
    q.x-=.024*sin(q.y*2.65+t*.2);float d=strokeD(q,vec2(-.012,-.70),vec2(.018,.70),.0058);
    for(int i=0;i<6;i++){
        float k=float(i)/5.,y=-.52+1.04*k;
        float len=.325*(.86+.14*sin(PI*k))*(.95+.05*sin(float(i)*1.8));
        for(int j=0;j<2;j++){
            float side=float(j)*2.-1.;vec2 a=vec2(0.,y);
            vec2 b=vec2(side*len,y+.125+.008*sin(float(i)*2.1));
            d=min(d,leafD(q,a,b,.068,.12*side));
        }
    }
    d=min(d,length(q-vec2(0.,.70))-.024);
    return d;
}
float sprigVeins(vec2 q,float t){
    q.x-=.024*sin(q.y*2.65+t*.2);float d=strokeD(q,vec2(-.012,-.70),vec2(.018,.70),.00165);
    for(int i=0;i<6;i++){
        float k=float(i)/5.,y=-.52+1.04*k;
        float len=.325*(.86+.14*sin(PI*k))*(.95+.05*sin(float(i)*1.8));
        for(int j=0;j<2;j++){
            float side=float(j)*2.-1.;vec2 a=vec2(0.,y);
            vec2 b=vec2(side*len,y+.125+.008*sin(float(i)*2.1));
            d=min(d,leafVeins(q,a,b,.068,.12*side,.86));
        }
    }
    return d;
}
float flowerD(vec2 q,float t){
    float d=strokeD(q,vec2(0.,-.82),vec2(0.,-.12),.0058);
    for(int i=0;i<12;i++){
        float a=6.2831853*(float(i)+.5)/12.+.014*sin(t*.16+float(i)*1.7);
        vec2 dir=vec2(cos(a),sin(a));
        float len=.322+.012*sin(t*.19+float(i)*1.3);
        d=min(d,leafD(q,dir*.052,dir*len,.041,.045*sin(float(i)*2.1)));
    }
    for(int i=0;i<8;i++){
        float a=6.2831853*(float(i)+.25)/8.-.11;vec2 dir=vec2(cos(a),sin(a));
        d=min(d,leafD(q,dir*.050,dir*.252,.026,.03));
    }
    d=min(d,leafD(q,vec2(-.015,-.48),vec2(-.19,-.36),.036,-.08));
    d=min(d,leafD(q,vec2(.015,-.48),vec2(.18,-.34),.034,.08));
    d=min(d,length(q)-.074);
    return d;
}
float flowerVeins(vec2 q,float t){
    float d=abs(length(q)-.079)-.0016;
    for(int i=0;i<12;i++){
        float a=6.2831853*(float(i)+.5)/12.+.014*sin(t*.16+float(i)*1.7);
        vec2 dir=vec2(cos(a),sin(a));float len=.322+.012*sin(t*.19+float(i)*1.3);
        d=min(d,strokeD(q,dir*.052,dir*len,.0010));
    }
    d=min(d,leafVeins(q,vec2(-.015,-.48),vec2(-.19,-.36),.036,-.08,.72));
    d=min(d,leafVeins(q,vec2(.015,-.48),vec2(.18,-.34),.034,.08,.72));
    for(int i=0;i<15;i++){
        float a=6.2831853*float(i)/15.;float r=.018+.043*h2(vec2(float(i),3.7));
        vec2 c=vec2(cos(a),sin(a))*r;d=min(d,length(q-c)-.0028);
    }
    return d;
}
void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=uvp(pixel);float t=uTime,aspect=uResolution.x/uResolution.y,aa=2./min(uResolution.x,uResolution.y);
    float wide=smoothstep(1.05,1.6,aspect),portrait=1.-smoothstep(.62,.88,aspect);
    float sideX=mix(.68,1.08,wide)*(1.-portrait),sideY=mix(.56,.16,wide)+portrait*.72;
    float sideScale=mix(.46,.42,portrait);
    vec2 fernQ=vec2(0.),sprigQ=vec2(0.),flowerQ=vec2(0.);
    float fern=1e3,fernV=1e3,sprig=1e3,sprigV=1e3,flower=1e3,flowerV=1e3;
    vec2 sprigCenter=vec2(-sideX,sideY),flowerCenter=vec2(sideX,-sideY);
    if(abs(p.x)<.43&&abs(p.y+.025)<.94){
        fernQ=rot(.016*sin(t*.15))*(p-vec2(0.,-.025))/.91;
        fern=fernD(fernQ,t);if(fern<.001)fernV=fernVeins(fernQ,t);
    }
    if(abs(p.x-sprigCenter.x)<sideScale*.80&&abs(p.y-sprigCenter.y)<sideScale*.80){
        sprigQ=rot(.48+.016*sin(t*.14))*(p-sprigCenter)/sideScale;
        sprig=sprigD(sprigQ,t+1.1);if(sprig<.001)sprigV=sprigVeins(sprigQ,t+1.1);
    }
    if(abs(p.x-flowerCenter.x)<sideScale*.96&&abs(p.y-flowerCenter.y)<sideScale*.96){
        flowerQ=rot(-.24+.012*cos(t*.17))*(p-flowerCenter)/(sideScale*1.06);
        flower=flowerD(flowerQ,t+2.2);if(flower<.001)flowerV=flowerVeins(flowerQ,t+2.2);
    }
    float fm=1.-smoothstep(-aa/.91,aa/.91,fern),sm=1.-smoothstep(-aa/sideScale,aa/sideScale,sprig),fl=1.-smoothstep(-aa/(sideScale*1.06),aa/(sideScale*1.06),flower);
    float fv=1.-smoothstep(.00075,.0030,fernV),sv=1.-smoothstep(.00075,.0029,sprigV),flv=1.-smoothstep(.00075,.0028,flowerV);
    float cloud=noise2(p*2.15+vec2(.7,2.1));
    float grain=noise2(pixel*.52);
    float fiberH=noise2(vec2(pixel.x*.026,pixel.y*1.22)),fiberV=noise2(vec2(pixel.x*1.08,pixel.y*.024));
    float fiber=.62*fiberH+.38*fiberV;
    float wash=noise2(p*vec2(2.15,4.25)+vec2(t*.0028,0.));
    float stain=noise2(p*vec2(4.5,2.8)+vec2(1.7+t*.001,-2.1));
    float pores=smoothstep(.94,.999,noise2(pixel*.26+vec2(11.7,3.1)));
    float paper=.36*(cloud-.5)+.18*(fiber-.5)+.16*(grain-.5)+.20*(wash-.5)+.10*(stain-.5);
    float vignette=1.-smoothstep(.66,1.95,length(p*vec2(.82,1.)));
    vec3 deep=vec3(.003,.018,.061),mid=vec3(.012,.075,.158),blue=vec3(.031,.171,.278);
    vec3 bg=mix(deep,mid,sat(.30+.31*(p.y+1.)+.14*(cloud-.5)+.08*(stain-.5)+.032*sin(t*.11+p.x*.6)));
    bg=mix(bg,blue,.13*(1.-vignette));bg*=.90+.10*vignette;bg+=paper*.058;
    bg+=vec3(.006,.013,.020)*(fiber-.5)+vec3(.008,.017,.026)*(stain-.5);
    bg-=vec3(.006,.014,.020)*pores;
    bg+=vec3(.001,.004,.008)*sin(p.y*2.3+t*.035);
    float fernTexture=.5,sprigTexture=.5,flowerTexture=.5;
    if(fm>.001)fernTexture=noise2(fernQ*vec2(5.5,15.)+vec2(1.7,4.1));
    if(sm>.001)sprigTexture=noise2(sprigQ*vec2(7.,13.)+vec2(4.2,8.));
    if(fl>.001)flowerTexture=noise2(flowerQ*vec2(11.,11.)+vec2(9.1,3.4));
    vec3 fernInk=mix(vec3(.69,.83,.82),vec3(.91,.96,.90),sat(.38+.50*fernTexture+.12*grain));
    vec3 sprigInk=mix(vec3(.42,.66,.74),vec3(.75,.88,.88),sat(.38+.50*sprigTexture+.12*grain));
    vec3 flowerInk=mix(vec3(.72,.84,.79),vec3(.97,.97,.90),sat(.35+.52*flowerTexture+.13*grain));
    vec3 c=bg;
    c=mix(c,sprigInk,sm*.93);c=mix(c,flowerInk,fl*.95);c=mix(c,fernInk,fm*.98);
    c=mix(c,vec3(.045,.19,.30),fv*fm*.67);c=mix(c,vec3(.055,.23,.34),sv*sm*.68);c=mix(c,vec3(.075,.25,.34),flv*fl*.65);
    float bleed=exp(-abs(fern)*27.)+exp(-abs(sprig)*30.)+exp(-abs(flower)*30.);
    c+=bleed*vec3(.006,.018,.028);
    float exposure=.5+.5*sin(t*.11+p.x*.55+wash*1.9);c*=.988+.012*exposure;
    c+=vec3(.002,.006,.010)*pow(max(grain-.78,0.),5.);
    if(uQuality>.5)c+=vec3(.0015,.004,.007)*pow(max(noise2(pixel*1.1+vec2(3.1,8.7))-.76,0.),4.);
    float frameX=aspect>1.?aspect-.075:.925,frameY=aspect>1.?.925:1./aspect-.075;
    float edge=min(abs(abs(p.x)-frameX),abs(abs(p.y)-frameY));
    float inner=min(abs(abs(p.x)-(frameX-.025)),abs(abs(p.y)-(frameY-.025)));
    float frameInk=1.-smoothstep(.0018,.005,edge),innerInk=1.-smoothstep(.0015,.004,inner);
    c=mix(c,vec3(.12,.34,.46),frameInk*.34+innerInk*.15);
    float ticks=0.;
    for(int i=0;i<4;i++){
        float sx=(i<2)?-1.:1.,sy=(i==0||i==2)?-1.:1.;vec2 a=vec2(sx*(frameX-.055),sy*(frameY-.055));
        ticks=max(ticks,1.-smoothstep(.001,.0035,seg(p,a,a+vec2(-sx*.045,0.))));
        ticks=max(ticks,1.-smoothstep(.001,.0035,seg(p,a,a+vec2(0.,-sy*.045))));
    }
    c=mix(c,vec3(.26,.50,.61),ticks*.30);
    color=vec4(clamp(c,0.,1.),1.);
}
