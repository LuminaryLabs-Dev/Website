// Chromatic Orchestra — three independent metric voices, single-pass.
float coPulse(float x){float a=.5+.5*cos(2.*PI*x);return a*a*a*a;}
float coStroke(float d,float w){float a=2./max(1.,min(uResolution.x,uResolution.y));return 1.-smoothstep(max(0.,w-a),w+a,abs(d));}
void mainImage(out vec4 color,in vec2 px){
    vec2 p=uvp(px); float r=length(p),t=uTime*uBpm/60.;
    float angle=atan(p.y,abs(p.x)<1e-6?1e-6:p.x);
    vec2 radial=p/max(r,.0001);
    vec3 c=vec3(.0015,.003,.008)+vec3(.006,.013,.028)*exp(-r*r*2.8);
    float outer=coStroke(r-.86,.0015);
    float grid=coStroke(sin(angle*24.)*r,.065)*smoothstep(.842,.850,r)*(1.-smoothstep(.880,.890,r));
    c+=vec3(.08,.14,.23)*(outer*.5+grid*.6);
    for(int i=0;i<3;i++){
        float f=float(i)+1.,phase=t*.5*f, b=coPulse(phase);
        vec2 q=rot(f*PI/3.+.06*uTime)*p;
        vec3 ink=pal(f*.26); ink=ink*ink; vec3 ringInk=pal(f*.26+.20); ringInk=ringInk*ringInk;
        float x=q.x, a=.20+.035*b, theta=7.*x+f+2.*PI*phase;
        float y=a*sin(theta)+.045*sin(2.*theta+f);
        float slope=7.*a*cos(theta)+.63*cos(2.*theta+f);
        float d=(q.y-y)*inversesqrt(1.+slope*slope);
        float fade=(1.-smoothstep(.66,1.65,abs(x)))*(.60+.40*exp(-r*r));
        float shimmer=.5+.5*cos(theta*.5-2.*PI*phase);
        float sep=.019+.014*b;
        float echoes=coStroke(d-sep,.002)+coStroke(d+sep,.002);
        c+=ink*echoes*fade*(.12+.12*shimmer)*mix(.65,1.,uQuality);
        c+=ink*fade*(.10+.42*b)*exp(-abs(d)*31.);
        c+=mix(ink,vec3(1.),.23)*coStroke(d,.006+.003*b)*fade*(.7+.5*b);
        float radius=.25+.15*f+.045*b;
        float rd=r-radius;
        float wheel=2.*PI*phase*.25+f;
        vec2 hand=vec2(cos(wheel),sin(wheel));
        float measure=max(0.,dot(radial,hand));
        float arc=measure*measure; arc*=arc; arc*=arc;
        float tick=coStroke(sin((4.+2.*f)*angle)*r,.055);
        c+=ringInk*coStroke(rd+.025,.004)*tick*(.16+.2*b);
        c+=ringInk*(.12+.20*b)*exp(-abs(rd)*40.);
        c+=ringInk*coStroke(rd-.016,.003)*(.07+1.2*arc);
        c+=mix(ringInk,vec3(1.),.35)*coStroke(rd,.006)*arc*.48;
        float noteX=.66*sin(2.*PI*phase*.5+f);
        float noteTheta=7.*noteX+f+2.*PI*phase;
        vec2 note=vec2(noteX,a*sin(noteTheta)+.045*sin(2.*noteTheta+f));
        float nd=length(q-note);
        c+=ink*(.24+.4*b)*exp(-nd*38.);
        c+=mix(ink,vec3(1.),.65)*(1.-smoothstep(.011,.019,nd))*(.8+.4*b);
        c+=mix(ringInk,vec3(1.),.28)*coStroke(rd,.004)*(.35+.35*b);
    }
    color=vec4(tone(c),1.);
}
