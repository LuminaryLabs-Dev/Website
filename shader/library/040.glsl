// Rhythm of Matter — crystalline / fluid / plasma, 48-beat study.
float rmLine(float d,float w){float aa=max(fwidth(d),.001);return 1.-smoothstep(w,w+aa,abs(d));}
float rmGlow(float d,float w){return exp(-abs(d)/w);}
vec3 rmCrystal(vec2 p,float theta,float kick){
    vec2 q=rot(.11*sin(theta))*p;
    float m=max(abs(q.x),abs(q.y));
    float a=length(q)>.0001?atan(q.y,q.x):0.;
    float glass=1.-smoothstep(.78,.84,m);
    float face=step(abs(q.y),abs(q.x));
    float faceLight=mix(.42+.35*sign(q.y),.45-.32*sign(q.x),face);
    float facet=.5+.5*cos(4.*a+.24*sin(theta));
    float spectral=.5+.5*cos(8.*a+4.*m-theta);
    vec3 mineral=mix(vec3(.014,.075,.15),vec3(.075,.29,.43),facet);
    vec3 c=glass*mineral*(.28+.46*faceLight+.16*spectral);
    float bevel=rmLine(m-.785,.012);
    c+=glass*vec3(.035,.13,.21)*(.18+.34*facet);
    c+=bevel*vec3(.12,.42,.62)*.24;
    for(int i=0;i<5;i++){
        float j=float(i),radius=.18+.13*j+.018*kick;
        float d=m-radius;
        float line=rmLine(d,.0038);
        float glint=pow(.5+.5*cos(12.*(q.x+q.y)-2.*theta-j*1.1),8.);
        vec3 hue=mix(vec3(.045,.29,.56),vec3(.42,.88,1.),.22+.12*j+.12*spectral);
        c+=(1.02*line+.64*line*glint)*hue;
    }
    vec2 grid=abs(fract(q*8.+.5)-.5);
    c+=glass*vec3(.035,.11,.18)*rmLine(min(grid.x,grid.y),.008)*.11;
    float diagonal=abs(abs(q.x)-abs(q.y));
    c+=glass*(.14*rmLine(diagonal,.003)+.06*rmGlow(diagonal,.035))*vec3(.28,.72,.92);
    float facetEdge=exp(-abs(m-.82)*56.);
    c+=facetEdge*vec3(.18,.62,.88)*(.12+.26*facet);
    float outer=max(abs(q.x),abs(q.y))-(.91+.022*kick);
    c+=vec3(.16,.55,.84)*rmLine(outer,.003)*.34;
    float cut=abs(q.x)+abs(q.y)-1.10;
    c+=vec3(.12,.38,.62)*rmLine(cut,.003)*.22;
    return c;
}
vec3 rmFluid(vec2 p,float theta,float kick){
    vec2 q=rot(.22*sin(theta))*p;
    q+=vec2(.19*sin(2.8*q.y+theta),.16*cos(2.9*q.x-theta));
    q+=mix(.024,.048,uQuality)*vec2(sin(8.5*q.y-2.*theta),cos(8.*q.x+theta));
    float f0=sin(6.7*q.x+sin(4.8*q.y+theta))+cos(6.4*q.y-theta);
    float f1=sin(3.3*q.x-4.1*q.y+theta)+.34*cos(9.*q.x+theta);
    float f=f0+.24*f1;
    float grad=length(vec2(dFdx(f),dFdy(f)))*min(uResolution.x,uResolution.y)*.5;
    float a=f/max(grad,1.);
    float rib=rmLine(a,.010),halo=rmGlow(a,.052);
    float gloss=.5+.5*sin(8.5*q.x-6.8*q.y+2.*theta);
    float caustic=pow(.5+.5*cos(5.4*f+2.*q.x-theta),9.);
    float valley=.5+.5*cos(2.5*f);
    float stream=sin(15.*q.x+10.*q.y-theta+1.1*sin(4.*q.y+theta));
    float filament=rmLine(stream,.026)*exp(-abs(a)*13.);
    vec3 c=vec3(.004,.018,.016)+vec3(.025,.22,.12)*valley*(.12+.28*gloss);
    c+=vec3(.065,.62,.31)*(rib*1.08+halo*.34)*(1.+.12*kick);
    c+=vec3(.26,.86,.55)*rmLine(a-.032,.0035)*(.20+.35*gloss);
    c+=vec3(.14,.68,.40)*rmGlow(a+.026,.013)*.22*gloss;
    c+=vec3(.11,.42,.30)*filament*.20*uQuality;
    c+=vec3(.42,1.05,.68)*rib*caustic*.58;

    c*=.74+.30*exp(-.34*dot(p,p));
    return c;
}
vec3 rmPlasma(vec2 p,float theta,float kick){
    float r=length(p),a=r>.0001?atan(p.y,p.x):0.;
    float arm=6.*a+15.4*r-3.*theta+.46*sin(7.5*r+theta);
    float f=sin(arm);
    float secondary=sin(1.72*arm+.42*cos(5.*r-2.*theta));
    float wave=.5+.5*cos(10.5*r-4.*theta+2.*a);
    float bead=pow(.5+.5*cos(23.*r-8.*theta+3.*a),9.);
    float rim=rmLine(f,.043),halo=rmGlow(f,.105);
    float thread=rmLine(secondary,.025);
    float ring=rmLine(sin(13.*r-2.*theta+.7*sin(3.*a)),.035);
    float fade=smoothstep(.018,.095,r)*exp(-.72*r);
    vec3 hue=mix(vec3(.55,.045,.34),vec3(1.0,.25,.48),wave);
    vec3 c=vec3(.018,.004,.024)*exp(-r);
    c+=fade*(hue*(1.05*rim+.50*halo)*(.52+.62*wave)+vec3(.25,.035,.34)*exp(-abs(f)*1.9));
    c+=fade*vec3(1.35,.42,.72)*rim*bead*1.22;
    c+=fade*vec3(.72,.18,.62)*thread*.22*uQuality;
    c+=fade*vec3(.32,.08,.38)*ring*.20;
    c+=vec3(1.1,.42,.66)*exp(-r*r*145.)*(.34+.30*kick);
    c+=vec3(.12,.025,.17)*exp(-r*r*1.6)*(.18+.24*wave);
    return c;
}
// A quiet common field keeps each material in one visual space.
vec3 rmBackdrop(vec2 p,float theta){
    float r=length(p),angle=r>.0001?atan(p.y,p.x):0.;
    float vign=exp(-.115*r*r);
    float orbit=rmGlow(r-(1.12+.035*sin(3.*angle-theta)),.018);
    float distant=rmGlow(r-1.72,.045);
    float harmonic=rmGlow(r-(.72+.025*cos(2.*angle+2.*theta)),.025);
    vec3 c=vec3(.0018,.0045,.011)+vec3(.008,.019,.034)*vign;
    c+=vec3(.012,.035,.055)*exp(-r*r*1.45);
    c+=vec3(.014,.045,.065)*orbit*.16+vec3(.008,.018,.035)*distant*.18;
    c+=vec3(.012,.025,.043)*harmonic*.11;
    c+=vec3(.012,.024,.04)*star(p*15.+vec2(.018*sin(theta),.018*cos(theta)));
    return c;
}
// A phase front carries the new material outward instead of ghosting both fields.
float rmTransition(vec2 p,float progress,float theta){
    float a=length(p)>.0001?atan(p.y,p.x):0.,r=length(p);
    float warp=.055*sin(6.*a+2.*theta)+.026*sin(11.*a-2.*theta);
    float front=mix(-.20,2.42,progress);
    return 1.-smoothstep(front-.065,front+.065,r+warp);
}
vec3 rmNucleus(vec2 p,float theta,float kick){
    float r=length(p);
    float orbit=.5+.5*cos(2.*theta);
    float ring=rmGlow(r-(.145+.012*orbit),.012);
    float etch=rmLine(r-(.235+.014*sin(3.*theta)),.0025);
    float core=exp(-r*r*115.);
    return vec3(.08,.34,.56)*ring*.20+vec3(.22,.68,.92)*etch*.18+vec3(.24,.72,1.)*core*(.10+.14*kick);
}
void mainImage(out vec4 color,in vec2 px){
    vec2 p=uvp(px);float b=mod(uTime*uBpm/60.,48.);float phase=b/16.;
    float theta=2.*PI*b/48.;float kick=pow(.5+.5*cos(2.*PI*b),6.);
    float progress=smoothstep(.65,1.,fract(phase));
    vec3 c=rmBackdrop(p,theta);
    if(phase<1.){
        vec3 a;
        if(phase>.65){
            float handoff=rmTransition(p,progress,theta);
            if(handoff<=.001)a=rmCrystal(p,theta,kick);
            else if(handoff>=.999)a=rmFluid(p,theta,kick);
            else a=mix(rmCrystal(p,theta,kick),rmFluid(p,theta,kick),handoff);
        }else a=rmCrystal(p,theta,kick);
        c+=a;
    }else if(phase<2.){
        vec3 a;
        if(phase>1.65){
            float handoff=rmTransition(p,progress,theta);
            if(handoff<=.001)a=rmFluid(p,theta,kick);
            else if(handoff>=.999)a=rmPlasma(p,theta,kick);
            else a=mix(rmFluid(p,theta,kick),rmPlasma(p,theta,kick),handoff);
        }else a=rmFluid(p,theta,kick);
        c+=a;
    }else{
        vec3 a;
        if(phase>2.65){
            float handoff=rmTransition(p,progress,theta);
            if(handoff<=.001)a=rmPlasma(p,theta,kick);
            else if(handoff>=.999)a=rmCrystal(p,theta,kick);
            else a=mix(rmPlasma(p,theta,kick),rmCrystal(p,theta,kick),handoff);
        }else a=rmPlasma(p,theta,kick);
        c+=a;
    }
    float r=length(p);float accent=pow(.5+.5*cos(2.*PI*b*.25),8.);
    c+=rmNucleus(p,theta,kick);
    c*=.89+.11*kick;
    c+=vec3(.024,.032,.05)*exp(-r*r*3.)*(.45+.55*accent);
    color=vec4(tone(c),1.);
}
