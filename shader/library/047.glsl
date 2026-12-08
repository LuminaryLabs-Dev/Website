vec4 fetchState(ivec2 p){
    ivec2 s=ivec2(uStateResolution);
    ivec2 q=ivec2((p.x%s.x+s.x)%s.x,(p.y%s.y+s.y)%s.y);
    return texelFetch(uState,q,0);
}
vec4 stateAt(vec2 uv){
    vec2 p=fract(uv)*uStateResolution-.5;
    ivec2 i=ivec2(floor(p));
    vec2 f=fract(p);
    vec4 a=fetchState(i),b=fetchState(i+ivec2(1,0));
    vec4 c=fetchState(i+ivec2(0,1)),d=fetchState(i+ivec2(1,1));
    return mix(mix(a,b,f.x),mix(c,d,f.x),f.y);
}
vec2 wrapDelta(vec2 p){return p-floor(p+.5);}

vec2 streamGradient(vec2 uv,float t){
    float x=6.2831853*uv.x,y=6.2831853*uv.y;
    float ax=x+.38*sin(2.*y+t*.17);
    float ay=2.*y-t*.18+.24*sin(2.*x-t*.13);
    float sx=sin(ax),cx=cos(ax),sy=sin(ay),cy=cos(ay);
    float dX=cx*sy+sx*cy*.48*cos(2.*x-t*.13);
    float dY=cx*.76*cos(2.*y+t*.17)*sy+sx*cy*2.;
    float bx=3.*x-2.*y+t*.11;
    float by=4.*y+.22*sin(x-t*.09);
    float sbx=sin(bx),cbx=cos(bx),sby=sin(by),cby=cos(by);
    dX+=.31*(3.*cbx*sby+sbx*cby*.22*cos(x-t*.09));
    dY+=.31*(-2.*cbx*sby+sbx*cby*4.);
    float cxp=5.*x+3.*y-t*.08;
    float cyp=6.*y-4.*x+t*.10;
    float scx=sin(cxp),ccx=cos(cxp),scy=sin(cyp),ccy=cos(cyp);
    dX+=.14*(-5.*scx*scy-4.*ccx*ccy);
    dY+=.14*(-3.*scx*scy+6.*ccx*ccy);
    return vec2(dX,dY)*6.2831853;
}
vec2 flowVelocity(vec2 uv,float t){
    vec2 g=streamGradient(uv,t);
    vec2 v=vec2(g.y,-g.x)*.028;
    vec2 c0=wrapDelta(uv-(vec2(.29,.48)+vec2(.035*sin(t*.11),.025*cos(t*.13))));
    vec2 c1=wrapDelta(uv-(vec2(.72,.56)+vec2(.04*cos(t*.09),.035*sin(t*.12))));
    v+=vec2(-c0.y,c0.x)*exp(-dot(c0,c0)*24.)*.235;
    v+=vec2(-c1.y,c1.x)*exp(-dot(c1,c1)*30.)*-.175;
    return v;
}
vec4 stepState(vec2 uv){
    const float dt=1./30.;
    vec2 v0=flowVelocity(uv,uTime);
    vec2 mid=uv-v0*(.5*dt);
    vec2 v1=flowVelocity(mid,uTime-.5*dt);
    vec4 q=stateAt(uv-v1*dt);
    ivec2 cell=ivec2(floor(uv*uStateResolution));
    vec3 n=fetchState(cell+ivec2(1,0)).rgb+fetchState(cell-ivec2(1,0)).rgb
          +fetchState(cell+ivec2(0,1)).rgb+fetchState(cell-ivec2(0,1)).rgb;
    vec3 lap=n-4.*q.rgb;
    vec3 dye=max(q.rgb+lap*vec3(.030,.026,.034),vec3(0.))*.9905;
    vec2 inj=vec2(.24,.5)+vec2(sin(uTime*.51),cos(uTime*.37))*.13;
    vec2 d=wrapDelta(uv-inj);
    float core=exp(-dot(d,d)*2050.);
    float wash=exp(-dot(d,d)*520.);
    vec3 pigment=vec3(.025,.72,1.0);
    dye+=core*pigment*.090;
    dye+=wash*vec3(.018,.055,.14)*.022;
    vec2 tangent=normalize(vec2(.51*cos(uTime*.51),-.37*sin(uTime*.37))+vec2(.0001,.0002));
    vec2 side=vec2(-tangent.y,tangent.x);
    vec2 veinDelta=wrapDelta(d-side*.017);
    float vein=exp(-dot(veinDelta,veinDelta)*5200.);
    dye+=vein*vec3(1.20,.20,.025)*.038;
    return vec4(clamp(dye,0.,2.5),1.);
}
void mainImage(out vec4 color,in vec2 px){
    vec2 p=(2.*px-uResolution)/max(1.,max(uResolution.x,uResolution.y));
    float aspect=uResolution.x/uResolution.y;
    vec2 uv=.5+.5*p;
    if(aspect<1.)uv.x=.32+.5*p.x;
    uv=clamp(uv,vec2(.001),vec2(.999));
    vec4 s=stateAt(uv);
    float density=max(dot(s.rgb,vec3(1.)),0.);
    float densityLeft=dot(stateAt(uv-vec2(1./uStateResolution.x,0.)).rgb,vec3(1.));
    float densityDown=dot(stateAt(uv-vec2(0.,1./uStateResolution.y)).rgb,vec3(1.));
    vec2 gradient=vec2(density-densityLeft,density-densityDown);
    float edge=pow(clamp(length(gradient)*18.0,0.,1.),.82);
    float body=smoothstep(.010,.092,density);
    float core=smoothstep(.12,.48,density);
    vec3 hue=s.rgb/max(density,.0001);
    float warm=clamp(hue.r*2.4,0.,1.);
    vec3 inkColor=mix(vec3(.018,.16,.58),vec3(.92,.24,.035),warm);
    float quality=mix(.72,1.,uQuality);
    float grain=noise2(uv*(265.*quality)+vec2(uTime*.018,-uTime*.013));
    float marbling=noise2(uv*vec2(29.,41.)*quality+vec2(uTime*.026,-uTime*.019));
    float striation=pow(max(0.,1.-abs(sin((uv.x*1.7+uv.y*.92+(marbling-.5)*.12)*mix(52.,68.,uQuality)))),10.);
    vec3 deep=mix(vec3(.012,.045,.13),vec3(.003,.010,.032),core*.58);
    vec3 rim=mix(vec3(.018,.72,1.28),vec3(1.35,.48,.10),warm);
    float vignette=1.-.075*min(dot(p,p),2.4);
    vec3 background=vec3(.0028,.0045,.014)*vignette;
    vec3 c=background+deep*body*(.92+.07*grain);
    c+=rim*edge*body*.44;
    float contour=exp(-abs(density-.072)*72.);
    c+=mix(vec3(.015,.42,.82),vec3(.92,.28,.035),warm)*contour*.075;
    c+=inkColor*striation*body*.10;
    c+=vec3(.003,.006,.013)*(grain-.5)*.20;
    c*=1.+.055*(marbling-.5)*body;
    color=vec4(tone(c),1.);
}
