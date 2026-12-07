float roundBox2(vec2 p,vec2 b,float r){vec2 q=abs(p)-b;return length(max(q,0.))+min(max(q.x,q.y),0.)-r;}
float ballisticY(float s,float y0,float y1,float h){return mix(y0,y1,s)+4.*h*s*(1.-s);}
float ballisticDistance(vec2 p,float endX,float y0,float y1,float h){
    if(abs(endX)<.035){
        float dy=y1-y0;
        float yMax=y0+(dy+4.*h)*(dy+4.*h)/(16.*h);
        float outside=max(max(min(y0,y1)-p.y,p.y-max(yMax,max(y0,y1))),0.);
        return length(vec2(p.x,outside));
    }
    float s=clamp(p.x/endX,0.,1.);
    float y=ballisticY(s,y0,y1,h);
    float dy=p.y-y;
    float slope=((y1-y0)+4.*h*(1.-2.*s))/endX;
    bool outside=endX>0.?(p.x<0.||p.x>endX):(p.x>0.||p.x<endX);
    if(outside)return length(vec2(p.x-endX*s,dy));
    return abs(dy)/sqrt(1.+slope*slope);
}
void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=uvp(pixel);
    float aspect=uResolution.x/max(1.,uResolution.y);
    p.x*=max(1.,.78/max(aspect,.1));
    float portrait=1.-smoothstep(.72,1.,aspect);
    p.y*=mix(1.,.74,portrait);
    float t=uTime;
    float vignette=1.-smoothstep(.8,1.95,length(p*vec2(.72,.84)));
    float sky=sat(p.y*.43+.52);
    vec3 c=mix(vec3(.0025,.006,.016),vec3(.012,.03,.052),sky);
    c+=vec3(.012,.035,.054)*exp(-3.2*p.x*p.x-2.2*(p.y-.08)*(p.y-.08));
    c+=vec3(.016,.045,.06)*exp(-19.*(p.y+.29)*(p.y+.29))*exp(-2.8*p.x*p.x);
    float moon=length((p-vec2(-1.12,.68))*vec2(1.,1.1));
    c+=vec3(.009,.021,.033)*exp(-moon*moon*3.5);
    c+=vec3(.003,.009,.016)*star(p*vec2(76.,46.));

    // Dark water, moving caustic bands and a beveled elliptical basin preserve the original setting.
    vec2 poolP=vec2(p.x/.94,(p.y+.62)/.265);
    float poolR=length(poolP);
    float waterMask=1.-smoothstep(.91,.958,poolR);
    float waveA=sin(30.*poolR-2.35*t+1.1*sin(5.5*poolR-1.3*t));
    float waveB=sin(52.*poolR-3.05*t+.6*cos(8.*poolR+1.1*t));
    float caustic=sin(18.*p.x+5.5*sin(11.*p.y+.22*t))*sin(24.*p.y-.31*t);
    vec3 water=vec3(.005,.028,.045);
    water+=vec3(.012,.045,.061)*(.5+.5*waveA);
    water+=vec3(.012,.05,.066)*pow(max(0.,waveB),9.);
    water+=vec3(.013,.048,.063)*pow(max(0.,caustic),5.);
    water+=vec3(.018,.058,.078)*exp(-16.*abs(p.y+.55))*exp(-2.4*p.x*p.x);
    c=mix(c,water,waterMask);

    // Individual impact rings expand and fade at the ballistic landing points.
    float impactRings=0.,impactGlow=0.;
    for(int j=0;j<5;j++){
        float f=float(j)-2.;
        float ix=f*.36;
        float phase=fract(t*.24+float(j)*.173);
        float radius=.018+.19*phase;
        float d=length(vec2((p.x-ix)*.88,(p.y+.55)*3.05));
        impactRings+=exp(-abs(d-radius)*82.)*(1.-phase)*.58;
        impactGlow+=exp(-d*7.)*.012;
    }
    c+=vec3(.026,.11,.14)*impactRings;
    c+=vec3(.008,.03,.041)*impactGlow;

    // The stone rim has a cool outer bevel and a restrained warm inner inlay.
    float outerRim=abs(poolR-1.);
    float innerRim=abs(poolR-.925);
    float rimMask=1.-smoothstep(.012,.03,outerRim);
    float innerMask=1.-smoothstep(.006,.019,innerRim);
    vec3 stone=mix(vec3(.018,.043,.057),vec3(.115,.205,.22),sat(.48+.52*poolP.y));
    stone*=.9+.1*cos(atan(poolP.y,poolP.x)*2.);
    c=mix(c,stone,rimMask);
    c=mix(c,vec3(.009,.032,.043),innerMask);
    float lipLight=exp(-pow((poolR-.986)*95.,2.));
    c+=vec3(.055,.13,.15)*lipLight*(.42+.58*sat(poolP.y+.2));
    float brassLine=exp(-pow((poolR-.944)*180.,2.));
    c+=vec3(.045,.034,.016)*brassLine;

    // Five smooth parabolic streams keep the ballistic silhouette legible without wire-like overdraw.
    float streamBody=0.,streamCore=0.,streamHalo=0.;
    for(int i=0;i<5;i++){
        float fi=float(i);
        float theta=(fi-2.)/2.*1.02;
        float endX=.84*sin(theta)*(1.+.012*sin(t*.65+fi*1.2));
        float height=.91+.22*cos(theta)+.018*sin(t*.8+fi*1.4);
        float d=ballisticDistance(p,endX,-.355,-.545,height);
        d=abs(d+.0015*sin(p.y*9.-1.8*t+fi*1.37));
        float width=.0072+.0012*(1.-abs(theta));
        float body=1.-smoothstep(width,width+.008,d);
        float core=1.-smoothstep(.0017,.0045,d);
        float halo=exp(-d*48.);
        float tint=.82+.18*cos(theta*1.4);
        streamBody+=body*tint;
        streamCore+=core*tint;
        streamHalo+=halo*(.10+.025*tint);
    }
    c+=vec3(.025,.12,.16)*streamHalo;
    c+=vec3(.048,.20,.26)*streamBody;
    c+=vec3(.40,.72,.78)*streamCore*.68;

    // Droplets share launch angle, gravity and landing height with the streams.
    float droplets=0.,dropletHalo=0.,tails=0.;
    int count=uQuality<.7?16:24;
    for(int i=0;i<24;i++){
        if(i>=count)break;
        float k=float(i);
        float seed=h2(vec2(k,19.7));
        float theta=(fract(k*.6180339)-.5)*2.02;
        float s=fract(t*.47+seed*.93+k*.071);
        float endX=.84*sin(theta)*(1.+.012*sin(t*.65+k*.12));
        float height=.88+.26*cos(theta)+.10*(seed-.5)+.018*sin(t*.8+k*.17);
        float y0=-.355,y1=-.545;
        vec2 q=vec2(endX*s+.012*sin(k*4.7+t*1.3)*sin(PI*s),ballisticY(s,y0,y1,height));
        vec2 v=vec2(endX,(y1-y0)+4.*height*(1.-2.*s));
        float radius=mix(.0027,.006,seed);
        float d=length(p-q);
        droplets+=1.-smoothstep(radius,radius+.003,d);
        dropletHalo+=exp(-d*145.)*.10;
        if(i%4==0){
            float trailD=seg(p,q,q-normalize(v+vec2(.0001))*.02);
            tails+=(1.-smoothstep(radius*.85,radius*2.3,trailD))*.075;
        }
    }
    c+=vec3(.018,.078,.11)*dropletHalo;
    c+=vec3(.065,.23,.29)*tails;
    c+=vec3(.53,.84,.88)*droplets;

    // A fluted dark-stone pedestal and a small bronze nozzle anchor the fountain.
    float foot=roundBox2(p-vec2(0.,-.675),vec2(.16,.075),.018);
    float column=roundBox2(p-vec2(0.,-.535),vec2(.065,.105),.018);
    float collar=roundBox2(p-vec2(0.,-.414),vec2(.105,.025),.012);
    float crown=roundBox2(p-vec2(0.,-.378),vec2(.072,.018),.009);
    vec3 stoneMat=mix(vec3(.019,.044,.054),vec3(.12,.22,.23),sat(.5+p.x*2.));
    float footMask=1.-smoothstep(0.,.008,foot);
    float colMask=1.-smoothstep(0.,.007,column);
    float collarMask=1.-smoothstep(0.,.006,collar);
    float crownMask=1.-smoothstep(0.,.005,crown);
    c=mix(c,stoneMat*.86,footMask);
    c=mix(c,stoneMat,colMask);
    c=mix(c,vec3(.095,.19,.20),collarMask);
    c=mix(c,vec3(.17,.22,.19),crownMask);
    float flute=1.-smoothstep(.002,.009,abs(fract((p.x+.06)*85.)-.5)*.012);
    c+=vec3(.009,.03,.034)*flute*colMask;
    c+=vec3(.09,.21,.22)*(1.-smoothstep(.002,.012,abs(p.x-.055)))*step(-.62,p.y)*step(p.y,-.44);
    c+=vec3(.18,.43,.48)*exp(-length((p-vec2(0.,-.374))*vec2(1.5,2.8))*5.);
    c+=vec3(.055,.043,.024)*exp(-pow((p.y+.414)*180.,2.))*step(abs(p.x),.11);

    // Thin, low-contrast vapor gives the water a little depth without obscuring the arcs.
    float vaporWave=.5+.5*sin(8.*p.x+3.*sin(6.*p.y-.4*t)+.6*t);
    float mist=exp(-19.*abs(p.y+.30))*exp(-4.2*p.x*p.x)*pow(vaporWave,5.);
    c+=vec3(.006,.026,.037)*mist;
    c*=.78+.22*vignette;
    color=vec4(clamp(c,0.,1.),1.);
}
