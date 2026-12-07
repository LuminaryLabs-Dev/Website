// Mokume Gane: polished copper, silver and brass layers with forged spiral grain.
vec2 mokumeVortex(vec2 p,vec2 center,float strength,float falloff){
    vec2 d=p-center;
    return center+rot(strength*exp(-dot(d,d)*falloff))*d;
}
float mokumeEye(vec2 p,vec2 center,float scale,float phase){
    vec2 d=(p-center)*scale;
    float r=length(d);
    float a=atan(d.y,d.x);
    return .62*exp(-r*1.12)*sin(r*8.1-2.0*a+phase);
}
float mokumeField(vec2 p){
    vec2 q=rot(.18)*p;
    q=mokumeVortex(q,vec2(-.55,.16),.82,1.95);
    q=mokumeVortex(q,vec2(.57,-.23),-.69,2.25);
    q=mokumeVortex(q,vec2(.16,.67),.39,3.35);
    q=mokumeVortex(q,vec2(-.92,-.60),-.24,4.70);
    float flow=q.y*7.45
        +.96*sin(q.x*2.58+.68*sin(q.y*1.72))
        +.36*sin(q.x*5.0-q.y*1.72+.24*sin(q.x*2.05))
        +.18*(fb(q*2.0+3.1)-.5)
        +.075*(fb(q*4.0-6.7)-.5);
    float eyes=mokumeEye(q,vec2(-.57,.13),.92,.35)
        +.76*mokumeEye(q,vec2(.56,-.18),.82,2.0)
        +.48*mokumeEye(q,vec2(.15,.67),1.02,4.0);
    return flow+eyes;
}
void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=uvp(pixel);
    float field=mokumeField(p);
    float aa=max(fwidth(field),.0013);
    float phase=fract(field);
    vec3 copper=vec3(.82,.255,.075);
    vec3 silver=vec3(.78,.835,.88);
    vec3 brass=vec3(.78,.465,.135);
    vec3 patina=vec3(.105,.060,.038);
    float silverBand=smoothstep(.075-aa,.075+aa,phase)*(1.-smoothstep(.265-aa,.265+aa,phase));
    float brassBand=smoothstep(.315-aa,.315+aa,phase)*(1.-smoothstep(.505-aa,.505+aa,phase));
    float patinaBand=smoothstep(.755-aa,.755+aa,phase)*(1.-smoothstep(.895-aa,.895+aa,phase));
    vec3 base=mix(copper,silver,silverBand);
    base=mix(base,brass,brassBand);
    base=mix(base,patina,patinaBand);
    float boundary=min(min(min(abs(phase-.075),abs(phase-.265)),min(abs(phase-.315),abs(phase-.505))),min(abs(phase-.755),abs(phase-.895)));
    float seam=exp(-boundary*92.);
    vec2 fieldGrad=vec2(dFdx(field),dFdy(field));
    vec2 tangent2=dot(fieldGrad,fieldGrad)>1.e-5?normalize(vec2(fieldGrad.y,-fieldGrad.x)):vec2(1.,0.);
    vec3 tangent=vec3(tangent2,0.);
    float scratchPhase=dot(p,tangent2)*220.+noise2(p*22.)*1.6;
    float scratchAA=fwidth(scratchPhase);
    float scratchFade=1.-smoothstep(.42,.95,scratchAA);
    float brushed=sin(scratchPhase)*scratchFade;
    float fine=noise2(p*mix(42.,82.,uQuality)+vec2(3.7,8.1))-.5;
    float height=.013*cos(phase*6.2831853)-.005*seam+.0009*brushed+.0011*fine;
    vec2 grad=vec2(dFdx(height),dFdy(height));
    vec3 n=normalize(vec3(-grad*8.5,1.));
    vec3 v=vec3(0.,0.,1.);
    float rough=.285+.105*noise2(p*10.+vec2(2.3,7.1))+.018*(1.-abs(brushed));
    rough=clamp(rough,.26,.46);
    float t=uTime;
    vec3 l1=normalize(vec3(1.18*sin(t*.24),.36+.16*cos(t*.17),1.));
    vec3 fixedLight=normalize(vec3(-.62,.72,1.));
    vec3 c=brdf(base,.97,rough,n,v,fixedLight,vec3(4.0,3.45,2.85));
    c+=brdf(base,.97,rough,n,v,l1,vec3(2.15,1.75,1.28))*.92;
    vec3 f0=mix(vec3(.04),base,.97);
    vec3 reflected=reflect(-v,n);
    float environment=.10+.25*pow(sat(1.-abs(reflected.y-.42)),11.)+.08*pow(sat(dot(reflected,normalize(vec3(-.4,.65,.7)))),30.);
    c+=fresnel(max(dot(n,v),0.),f0)*environment;
    vec3 halfVector=normalize(v+l1);
    float brushedLobe=pow(max(dot(n,halfVector),0.),20.)*exp(-dot(halfVector,tangent)*dot(halfVector,tangent)*8.);
    c+=vec3(.78,.62,.42)*brushedLobe*.24;
    float edgeLight=exp(-boundary*42.);
    c+=base*edgeLight*.035;
    c*=1.-.085*seam;
    float vignette=1.-.085*smoothstep(.68,2.3,length(p*vec2(.82,1.)));
    c*=vignette;
    c=tone(c);
    color=vec4(clamp(c,0.,1.),1.);
}
