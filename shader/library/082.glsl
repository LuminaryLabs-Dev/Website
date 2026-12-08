// Mokume Gane — Super Shader final: layered forged-metal grain and moving studio reflections.
// Retains the original vortex-grain identity; only the 082 source is replaced.
vec2 mokumeVortex(vec2 p,vec2 center,float strength,float falloff){
    vec2 d=p-center;
    float influence=exp(-dot(d,d)*falloff);
    return center+rot(strength*influence)*d;
}
float mokumeEye(vec2 p,vec2 center,float scale,float phase){
    vec2 d=(p-center)*scale;
    float r=length(vec2(d.x*1.08,d.y*.92));
    float a=atan(d.y,d.x);
    float rings=sin(r*8.35-2.0*a+phase)+.19*sin(r*15.8-3.0*a+phase*1.37);
    return .57*exp(-r*1.08)*rings;
}
float mokumeField(vec2 p){
    vec2 q=rot(.16)*p;
    q=mokumeVortex(q,vec2(-.56,.15),.86,1.82);
    q=mokumeVortex(q,vec2(.56,-.24),-.73,2.12);
    q=mokumeVortex(q,vec2(.14,.68),.42,3.15);
    q=mokumeVortex(q,vec2(-.94,-.61),-.27,4.45);
    vec2 broadWarp=vec2(noise2(q*2.15+vec2(4.1,7.3)),noise2(q*2.15+vec2(9.2,2.6)))-.5;
    q+=broadWarp*.052;
    float flow=q.y*7.35
        +.94*sin(q.x*2.48+.62*sin(q.y*1.63+.12*sin(q.x*1.8)))
        +.34*sin(q.x*4.85-q.y*1.83+.22*sin(q.x*2.1))
        +.16*(fb(q*1.9+3.1)-.5)
        +.068*(noise2(q*3.9-6.7)-.5);
    float eyes=mokumeEye(q,vec2(-.57,.13),.95,.28)
        +.78*mokumeEye(q,vec2(.56,-.18),.84,1.93)
        +.52*mokumeEye(q,vec2(.15,.67),1.04,3.91);
    float forgedRipple=.045*sin(q.y*13.5+q.x*2.3)*sin(q.x*3.1-q.y*1.2);
    return flow+eyes+forgedRipple;
}
void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=uvp(pixel);
    float field=mokumeField(p);
    float aa=max(fwidth(field),.00115);
    float phase=fract(field);
    vec3 copper=vec3(.82,.235,.072);
    vec3 silver=vec3(.84,.895,.94);
    vec3 brass=vec3(.84,.515,.155);
    vec3 patina=vec3(.055,.135,.112);
    float silverBand=smoothstep(.075-aa,.075+aa,phase)*(1.-smoothstep(.265-aa,.265+aa,phase));
    float brassBand=smoothstep(.315-aa,.315+aa,phase)*(1.-smoothstep(.505-aa,.505+aa,phase));
    float patinaBand=smoothstep(.755-aa,.755+aa,phase)*(1.-smoothstep(.895-aa,.895+aa,phase));
    vec3 base=mix(copper,silver,silverBand);
    base=mix(base,brass,brassBand);
    base=mix(base,patina,patinaBand);
    float materialNoise=noise2(p*vec2(7.5,11.0)+vec2(2.4,5.7))-.5;
    base*=.94+.12*materialNoise;
    float boundary=min(min(min(abs(phase-.075),abs(phase-.265)),min(abs(phase-.315),abs(phase-.505))),min(abs(phase-.755),abs(phase-.895)));
    float seam=exp(-boundary*104.);
    float lip=exp(-boundary*38.);
    vec2 fieldGrad=vec2(dFdx(field),dFdy(field));
    vec2 tangent2=dot(fieldGrad,fieldGrad)>1.e-5?normalize(vec2(fieldGrad.y,-fieldGrad.x)):vec2(1.,0.);
    vec2 across2=dot(fieldGrad,fieldGrad)>1.e-5?normalize(fieldGrad):vec2(0.,1.);
    float scratchPhase=dot(p,across2)*450.+noise2(p*23.)*1.9;
    float scratchAA=fwidth(scratchPhase);
    float scratchFade=1.-smoothstep(.5,1.1,scratchAA);
    float scratchWave=sin(scratchPhase)*(.68+.32*abs(materialNoise))*scratchFade;
    float fine=noise2(p*mix(72.,126.,uQuality)+vec2(3.7,8.1))-.5;
    float height=.020*cos(phase*6.2831853)+.003*cos(phase*12.56637)-.007*seam+.00135*scratchWave+.00085*fine+.0014*lip;
    vec2 grad=vec2(dFdx(height),dFdy(height));
    vec3 n=normalize(vec3(-grad*12.0,1.));
    vec3 tangent=normalize(vec3(tangent2,0.));
    tangent=normalize(tangent-n*dot(tangent,n));
    vec3 v=vec3(0.,0.,1.);
    float rough=.245+.052*noise2(p*11.+vec2(2.3,7.1))+.012*(1.-abs(scratchWave));
    rough=mix(rough,.17,silverBand);
    rough=mix(rough,.225,brassBand);
    rough=mix(rough,.35,patinaBand);
    rough=clamp(rough,.15,.40);
    float metal=mix(.985,.72,patinaBand);
    float t=uTime;
    vec3 key=normalize(vec3(1.24*sin(t*.255),.52+.24*cos(t*.19),1.));
    vec3 fixedLight=normalize(vec3(-.72,.68,1.));
    vec3 c=brdf(base,metal,rough,n,v,key,vec3(7.2,6.0,4.85));
    c+=brdf(base,metal,rough,n,v,fixedLight,vec3(3.4,3.05,2.55))*.90;
    vec3 f0=mix(vec3(.04),base,metal);
    vec3 reflected=reflect(-v,n);
    float envWide=.13+.27*pow(sat(1.-abs(reflected.y-.32)),14.);
    float envStrip=.24*pow(sat(1.-abs(reflected.x+.24)),34.)+.14*pow(sat(1.-abs(reflected.y+.58)),42.);
    c+=fresnel(max(dot(n,v),0.),f0)*(envWide+envStrip);
    vec3 halfVector=normalize(v+key);
    float along=dot(halfVector,tangent);
    float brushedLobe=pow(max(dot(n,halfVector),0.),mix(24.,56.,.72))*exp(-along*along*4.2);
    c+=vec3(1.12,.88,.62)*brushedLobe*.46;
    float edgeLight=exp(-boundary*46.);
    c+=base*edgeLight*.065;
    c+=vec3(.055,.125,.105)*seam*.045;
    float patinaGrain=max(fine,0.)*patinaBand;
    c+=vec3(.075,.16,.13)*patinaGrain*.16;
    float vignette=1.-.105*smoothstep(.68,2.35,length(p*vec2(.82,1.)));
    c*=vignette;
    c=tone(c);
    color=vec4(clamp(c,0.,1.),1.);
}
