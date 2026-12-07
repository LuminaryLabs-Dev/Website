// Soap Film Drainage — Pass 3: coherent gravity flow, spectral film optics and studio-lit meniscus.
float filmRadius(vec2 p,float t){
    float r=length(p);
    float a=atan(p.y,p.x+0.0001);
    float angular=smoothstep(.045,.22,r);
    return .82+angular*(.0042*sin(5.*a+.065*t)+.0020*sin(11.*a-.047*t));
}
float filmThickness(vec2 p,float t,float radius){
    float r=length(p);
    float y=clamp(p.y/radius,-1.,1.);
    float drainage=1.-exp(-.062*t);
    float vertical=pow(sat(.5-.5*y),1.18);
    float h=.016+.94*vertical+.088*drainage*(-y);
    float edge=radius-r;
    float angular=smoothstep(.035,.20,r);
    float stream=.020*sin(8.4*p.x+2.8*sin(4.2*p.y-.34*t)+1.15*sin(3.*p.x+2.*p.y)*angular-1.02*t);
    float capillary=.012*sin(38.*edge+1.65*sin(4.*p.x+3.*p.y)*angular-1.52*t)*exp(-max(edge,0.)*6.2);
    float micro=.0045*sin(17.*p.x+13.*p.y+.35*t)*sin(21.*p.y-8.*p.x-.22*t);
    float meniscus=.132*exp(-pow(edge/.022,2.));
    return max(.010,h+stream+capillary+micro+meniscus);
}
void mainImage(out vec4 color,in vec2 px){
    vec2 p=uvp(px);
    float t=uTime;
    float r=length(p);
    float radius=filmRadius(p,t);
    float inside=radius-r;
    float aa=max(fwidth(r),.0009);
    float mask=smoothstep(-aa,aa,inside);
    float h=filmThickness(p,t,radius);
    float y=clamp(p.y/radius,-1.,1.);
    float y01=sat(.5-.5*y);
    float drainage=1.-exp(-.062*t);
    float streamPhase=8.4*p.x+2.8*sin(4.2*p.y-.34*t)+1.15*sin(3.*p.x+2.*p.y)*smoothstep(.035,.20,r)-1.02*t;
    float streamSlopeX=.020*8.4*cos(streamPhase);
    float streamSlopeY=.020*2.8*4.2*cos(4.2*p.y-.34*t)*cos(streamPhase);
    float baseSlopeY=-.5*.94*1.18*pow(max(y01,.001),.18)/radius-.088*drainage/radius;
    vec3 n=normalize(vec3(-.29*streamSlopeX-.17*p.x,-.29*(baseSlopeY+streamSlopeY)-.17*p.y,1.));
    vec3 v=vec3(0.,0.,1.);
    float viewCos=max(.36,sat(dot(n,v)));
    float radialCos=sqrt(sat(1.-pow(r/radius,2.)));
    float cosTheta=mix(.56,1.,radialCos)*viewCos;
    vec3 wavelengths=vec3(.650,.510,.462);
    vec3 phase=6.2831853*(2.*1.335*h*cosTheta)/wavelengths+vec3(3.14159265);
    vec3 spectral=.5+.5*cos(phase);
    float transmission=smoothstep(.014,.175,h);
    vec3 film=mix(vec3(.004,.008,.018),spectral,transmission*.96);
    vec3 key=normalize(vec3(-.52,.68,.82));
    vec3 fill=normalize(vec3(.76,-.18,.64));
    float diffuse=.66+.25*sat(dot(n,key))+.09*sat(dot(n,fill));
    float fresnel=.035+.965*pow(1.-viewCos,5.);
    vec3 halfKey=normalize(v+key);
    vec3 halfFill=normalize(v+fill);
    float specA=pow(sat(dot(n,halfKey)),78.);
    float specB=pow(sat(dot(n,halfFill)),34.);
    film*=diffuse;
    film+=vec3(.94,.97,1.)*(specA*.20+specB*.055);
    float softboxA=exp(-pow((p.x+.34+.25*p.y)/.19,2.)-pow((p.y-.27)/.026,2.));
    float softboxB=exp(-pow((p.x-.47+.14*p.y)/.105,2.)-pow((p.y+.38)/.032,2.));
    float softboxC=exp(-pow((p.x+.58-.18*p.y)/.12,2.)-pow((p.y+.02)/.020,2.));
    film+=vec3(.82,.93,1.)*(softboxA*.34+softboxB*.19+softboxC*.095)*(.38+1.45*fresnel);
    film=mix(film,vec3(.62,.75,.90),fresnel*.13);
    float edgeGlow=exp(-pow(inside/.0065,2.));
    float outerHalo=exp(-pow((r-radius-.018)/.028,2.));
    vec3 bg=vec3(.0045,.008,.016)+vec3(.014,.024,.043)*exp(-dot(p*vec2(.88,1.),p*vec2(.88,1.))*.62);
    bg+=vec3(.014,.026,.046)*outerHalo;
    bg+=vec3(.006,.012,.022)*exp(-pow((p.x+.36*p.y)*2.1,2.))*exp(-pow((p.y-.02)*1.2,2.));
    vec3 c=mix(bg,film,mask);
    c+=vec3(.43,.67,.92)*edgeGlow*.48;
    float rimSheen=exp(-pow(inside/.019,2.))*fresnel;
    c+=vec3(.34,.52,.72)*rimSheen*.28;
    c=max(c,0.);
    c=c/(1.+c*.22);
    color=vec4(clamp(c,0.,1.),1.);
}
