// Chromatic Orchestra — Pass 3: three interlocking harmonic voices and a continuous score dial.
float coPulse(float x){float a=.5+.5*cos(2.*PI*x);return a*a*a*a;}
float coStroke(float d,float w){float aa=2./max(1.,min(uResolution.x,uResolution.y));float lo=max(0.,w-aa);return clamp((w+aa-abs(d))/(w+aa-lo),0.,1.);}
vec2 coMul(vec2 a,vec2 b){return vec2(a.x*b.x-a.y*b.y,a.x*b.y+a.y*b.x);}
float coGlow(float d,float k){float x=abs(d)*k;return 1./(1.+x*(1.+x*(.5+x*(.16666667+.041666667*x))));}
void mainImage(out vec4 color,in vec2 px){
    vec2 p=uvp(px);float r=length(p),t=uTime*uBpm/60.;
    vec2 radial=p/max(r,.0001),z2=coMul(radial,radial),z6=coMul(coMul(z2,z2),z2);
    vec2 z12=coMul(z6,z6),z24=coMul(z12,z12),harmonic=z6;
    vec3 c=vec3(.0012,.0025,.007)+vec3(.006,.014,.031)*exp(-r*r*2.65);
    float outer=coStroke(r-.86,.0015);
    float grid=coStroke(z24.y*r,.065)*smoothstep(.842,.850,r)*(1.-smoothstep(.880,.890,r));
    c+=vec3(.08,.14,.23)*(outer*.48+grid*.58);
    float angle=atan(p.y,p.x);
    float majorTicks=coStroke(sin(angle*24.),.035)*coStroke(r-.865,.006);
    c+=vec3(.20,.34,.48)*majorTicks*.16;
    for(int i=0;i<3;i++){
        float f=float(i)+1.;
        float phase=t*.5*f+.045*(f-1.);
        float pulse=coPulse(phase);
        float waveFreq=6.25+.40*f;
        vec2 q=rot(f*PI/3.+.04*uTime)*p;
        vec3 ink=pal(f*.26);ink=ink*ink;
        vec3 ringInk=pal(f*.26+.20);ringInk=ringInk*ringInk;
        float x=q.x,a=.17+.020*f+.034*pulse;
        float theta=waveFreq*x+f+2.*PI*phase;
        float h2=2.*theta+.46*f-2.*PI*phase*.125;
        float y=a*(.77*sin(theta)+.23*sin(h2));
        float slope=a*waveFreq*(.77*cos(theta)+.46*cos(h2));
        float d=(q.y-y)*inversesqrt(1.+slope*slope);
        float fade=(1.-smoothstep(.68,1.68,abs(x)))*(.66+.34*exp(-r*r*.85));
        float sep=.016+.012*pulse;
        float echoes=coStroke(d-sep,.0017)+coStroke(d+sep,.0017);
        c+=ink*echoes*fade*(.09+.09*pulse)*mix(.65,1.,uQuality);
        c+=ink*fade*(.09+.38*pulse)*coGlow(d,33.);
        c+=mix(ink,vec3(1.),.26)*coStroke(d,.0054+.0026*pulse)*fade*(.72+.42*pulse);
        float radius=.245+.15*f+.038*pulse,rd=r-radius;
        float wheel=2.*PI*phase*.25+f*1.04719755;
        vec2 hand=vec2(cos(wheel),sin(wheel));
        float measure=max(0.,dot(radial,hand));
        float arc=measure*measure;arc*=arc;arc*=arc;
        float tick=coStroke(harmonic.y*r,.055);
        c+=ringInk*coStroke(rd+.025,.0035)*tick*(.13+.18*pulse);
        c+=ringInk*(.105+.19*pulse)*coGlow(rd,38.);
        c+=ringInk*coStroke(rd-.015,.0028)*(.06+1.02*arc);
        c+=mix(ringInk,vec3(1.),.34)*coStroke(rd,.0054)*arc*.40;
        float progress=.48+.34*sin(2.*PI*phase*.25+f*.70);
        float arcAngle=wheel+progress*2.*PI;
        vec2 arcHead=radius*vec2(cos(arcAngle),sin(arcAngle));
        float localAngle=mod(angle-wheel+2.*PI,2.*PI);
        float sweep=1.-smoothstep(progress*2.*PI-.045,progress*2.*PI+.045,localAngle);
        c+=ringInk*coStroke(rd,.0019)*sweep*(.055+.055*pulse);
        c+=mix(ringInk,vec3(1.),.42)*coStroke(length(p-arcHead),.0035)*.24;
        vec2 marker=hand*radius;float md=length(p-marker);
        c+=ringInk*coGlow(md,78.)*(.14+.22*pulse);
        c+=mix(ringInk,vec3(1.),.58)*(1.-smoothstep(.006,.012,md))*(.36+.46*pulse);
        float noteX=.63*sin(PI*phase+f);
        float noteTheta=waveFreq*noteX+f+2.*PI*phase;
        vec2 note=vec2(noteX,a*(.77*sin(noteTheta)+.23*sin(2.*noteTheta+.46*f-2.*PI*phase*.125)));
        float nd=length(q-note);
        c+=ink*(.22+.36*pulse)*coGlow(nd,38.);
        c+=mix(ink,vec3(1.),.64)*(1.-smoothstep(.010,.018,nd))*(.76+.36*pulse);
        c+=mix(ringInk,vec3(1.),.30)*coStroke(rd,.004)*(.25+.38*pulse);
        harmonic=coMul(harmonic,z2);
    }
    float hubOuter=coStroke(r-.112,.0028),hubInner=coStroke(r-.062,.0022);
    c+=vec3(.12,.23,.36)*hubOuter*.28+vec3(.10,.18,.30)*hubInner*.24;
    c+=vec3(.10,.20,.34)*coGlow(r-.112,24.)*.12;
    float core=1.-smoothstep(.014,.036,r);
    c=mix(c,vec3(.62,.78,.91),core*.30);
    c*=1.-.30*smoothstep(.50,1.62,r);
    color=vec4(tone(c),1.);
}
