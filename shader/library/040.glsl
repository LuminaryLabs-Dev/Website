// Rhythm of Matter — crystalline / fluid / plasma, 48-beat study.
float rmLine(float d,float w){float aa=max(fwidth(d),.001);return 1.-smoothstep(w,w+aa,abs(d));}
float rmGlow(float d,float w){return exp(-abs(d)/w);}
vec3 rmCrystal(vec2 p,float theta,float kick){
    vec2 q=rot(.13*sin(theta))*p;
    float m=max(abs(q.x),abs(q.y));
    vec3 c=vec3(.004,.012,.024)*exp(-.5*dot(q,q));
    float band=fract((m-.21-.022*kick)/.125);
    float face=step(abs(q.y),abs(q.x));
    float light=mix(.48+.35*sign(q.y),.48-.32*sign(q.x),face);
    float glass=1.-smoothstep(.72,.77,m);
    c+=glass*vec3(.035,.18,.29)*(light+.24*cos(2.*PI*band));
    vec2 grid=abs(fract(q*7.+.5)-.5);
    c+=vec3(.045,.12,.22)*rmLine(min(grid.x,grid.y),.009)*exp(-dot(q,q)*.8)*.14;
    float outer=max(abs(q.x),abs(q.y))-(.88+.025*kick);
    c+=vec3(.12,.38,.65)*rmLine(outer,.003)*.26;
    float cut=abs(q.x)+abs(q.y)-.90;
    c+=glass*vec3(.08,.3,.48)*rmLine(cut,.002)*.36;
    for(int i=0;i<5;i++){
        float j=float(i);float s=.21+.125*j+.022*kick;
        float d=m-s;float l=rmLine(d,.004);float g=rmGlow(d,.025);
        float glint=pow(.5+.5*cos(10.*(q.x+q.y)-2.*theta-j*.9),8.);
        c+=(1.1*l+.18*g+.65*l*glint)*mix(vec3(.08,.42,.82),vec3(.55,.94,1.0),j*.19);
    }
    float inside=1.-smoothstep(.73,.77,m);
    float facet=abs(abs(q.x)-abs(q.y));
    c+=inside*(.17*rmLine(facet,.003)+.07*rmGlow(facet,.04))*vec3(.3,.75,1.);
    c+=inside*.15*vec3(.18,.65,1.)*(.5+.5*cos(34.*m+6.*sin(theta)));
    return c;
}
vec3 rmFluid(vec2 p,float theta,float kick){
    vec2 q=rot(.25*sin(theta))*p;
    q+=vec2(.23*sin(3.*q.y+theta),.19*cos(3.*q.x-theta));
    q+=mix(.022,.045,uQuality)*vec2(sin(9.*q.y-2.*theta),cos(8.*q.x+theta));
    float f=sin(7.*q.x+sin(5.*q.y+theta))+cos(7.*q.y-theta);
    float a=f/max(length(vec2(dFdx(f),dFdy(f)))*min(uResolution.x,uResolution.y)*.5,1.);
    float rib=rmLine(a,.009), halo=rmGlow(a,.048);
    float valley=.5+.5*cos(2.7*f);
    float gloss=.5+.5*sin(9.*q.x-7.*q.y+2.*theta);
    vec3 c=vec3(.002,.012,.011)+vec3(.025,.24,.12)*valley*(.12+.30*gloss);
    c+=vec3(.08,.72,.34)*(rib*1.1+halo*.33)*(1.+.14*kick);
    c+=vec3(.34,.95,.65)*rmLine(a-.035,.003)*(.25+.28*gloss);
    c+=vec3(.16,.8,.48)*rmGlow(a+.025,.012)*.25*gloss;
    float thin=sin(18.*q.x+12.*q.y+theta);
    c+=vec3(.12,.48,.31)*rmLine(thin,.025)*exp(-abs(a)*17.)*.15*uQuality;
    c+=vec3(.35,1.1,.66)*rib*pow(gloss,10.)*.5;
    c*=.68+.45*exp(-.45*dot(p,p));
    return c;
}
vec3 rmPlasma(vec2 p,float theta,float kick){
    float r=length(p);float a=r>0.0001?atan(p.y,p.x):0.;
    float arm=6.*a+16.*r-3.*theta+.48*sin(8.*r+theta);
    float f=sin(arm);
    float wave=.5+.5*cos(11.*r-4.*theta+2.*a);
    float bead=pow(.5+.5*cos(23.*r-8.*theta+3.*a),10.);
    float secondary=sin(arm+(.24+.12*sin(6.*r+theta)));
    float g=rmGlow(f,.095);float rim=rmLine(f,.055);
    float fade=smoothstep(.025,.11,r)*exp(-.8*r);
    vec3 c=vec3(.025,.006,.022)*exp(-r);
    c+=fade*(vec3(.95,.09,.36)*(1.0*rim+.48*g)*(.52+.65*wave)+vec3(.26,.04,.32)*exp(-abs(f)*2.));
    c+=fade*vec3(1.4,.42,.68)*rim*bead*1.35;
    c+=fade*vec3(.64,.16,.52)*rmLine(secondary,.032)*.26*uQuality;
    c+=vec3(1.,.28,.5)*exp(-r*r*170.)*(.38+.28*kick);
    c+=vec3(.11,.028,.16)*exp(-r*r*1.5)*(.2+.2*wave);
    return c;
}
// A bounded radial phase front blends the incumbent material fields.
float rmTransition(float phrase,vec2 p){
    float f=smoothstep(.65,1.,fract(phrase));
    float radial=smoothstep(.08,1.35,length(p));
    return clamp(f+.65*f*(1.-f)*(1.-2.*radial),0.,1.);
}
void mainImage(out vec4 color,in vec2 px){
    vec2 p=uvp(px);float b=mod(uTime*uBpm/60.,48.);float phase=b/16.;
    float theta=2.*PI*b/48.;float kick=pow(.5+.5*cos(2.*PI*b),6.);
    float f=rmTransition(phase,p);
    // Uniform branches avoid evaluating the third, inactive field.
    // Always evaluate both fields within the actual transition window.
    vec3 c;
    if(phase<1.){
        c=rmCrystal(p,theta,kick);
        if(phase>.65)c=mix(c,rmFluid(p,theta,kick),f);
    }else if(phase<2.){
        c=rmFluid(p,theta,kick);
        if(phase>1.65)c=mix(c,rmPlasma(p,theta,kick),f);
    }else{
        c=rmPlasma(p,theta,kick);
        if(phase>2.65)c=mix(c,rmCrystal(p,theta,kick),f);
    }
    // Shared low-intensity beat accents; never claim microphone response.
    float r=length(p);float accent=pow(.5+.5*cos(2.*PI*b*.25),8.);
    c*=.89+.11*kick;
    c+=vec3(.024,.032,.05)*exp(-r*r*3.)*(.45+.55*accent);
    color=vec4(tone(c),1.);
}
