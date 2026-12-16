// Luminary Labs | Tidal Iridescence. Linear color, object-space inputs.
// All positions are relative to the mesh pivot. No UV or framebuffer input.
struct TidalSurface {
    vec3 baseColor;
    vec3 normalOS;
    float roughness;
    float metallic;
    vec3 emission;
};
float tidalField(vec3 p, float t) {
    vec3 q=p+0.57*sin(p.yzx*1.67+vec3(t,-t,0.5*sin(t))+1.15*sin(1.24*p.zxy+t));
    return q.y*2.6+q.x*.51+sin(q.z*2.2-t)+.46*sin(3.6*q.x+q.z+sin(4.2*q.y+t))+.13*cos(7.1*q.z+q.y);
}
TidalSurface tidalSurface(vec3 positionOS,vec3 normalOS,vec3 viewOS,
 float phase,float scale,float relief,float roughness,float emission) {
    vec3 p=positionOS*scale;
    vec3 n=normalize(normalOS);
    vec3 v=normalize(viewOS);
    float f=tidalField(p,phase);
    // A continuous tangent gradient works across UV islands and unwrapped seams.
    vec2 e=vec2(.003,0.);
    vec3 grad=(vec3(tidalField(p+e.xyy,phase),tidalField(p+e.yxy,phase),
        tidalField(p+e.yyx,phase))-vec3(f))/.003;
    float line=abs(sin(f));
    float w=min(.17,.5*fwidth(f));
    float gold=1.-smoothstep(.133-w,.16+w,line);
    float trace=1.-smoothstep(.012,.036+w,abs(line-.25));
    gold=max(gold,trace*.8);
    float brush=sin(f*83.+4.*sin(36.*p.x+20.*p.y))*(1.-smoothstep(.004,.018,w));
    float slope=.014*cos(f*2.)+.007*sin(7.*f)+.001*brush;
    slope+=.085*sign(sin(f)*cos(f))*exp(-620.*(line-.14)*(line-.14));
    n=normalize(n-relief*slope*(grad-n*dot(n,grad)));
    float facing=clamp(dot(n,v),0.,1.);
    // Artistic three-wavelength thin-film approximation.
    float thickness=425.+95.*sin(.67*f+phase)+38.*cos(2.*f);
    float optical=thickness*sqrt(.60+.40*facing*facing);
    vec3 spectrum=.5+.5*cos(18.85*optical/vec3(650.,525.,460.)+vec3(.2,1.,2.));
    vec3 enamel=mix(vec3(.004,.014,.09),vec3(.009,.49,.46),.5+.5*sin(f*.83+.4*cos(f*4.)));
    enamel+=spectrum*spectrum*vec3(.16,.18,.33);
    enamel*=.65+.25*sin(2.*f)+.10*brush;
    TidalSurface s;
    s.normalOS=n;
    s.baseColor=mix(enamel,vec3(.99,.56,.16)*(.94+.06*brush),gold);
    s.metallic=mix(.70,.98,gold);
    s.roughness=clamp(roughness+.06*sin(f*2.)-.08*gold+.016*brush,.085,.88);
    s.emission=emission*(.17+.83*pow(.5+.5*sin(f+phase),4.))*mix(enamel,vec3(1.,.44,.06),gold);
    return s;
}

// Reference lighting, separate from the material. All vectors in world space.
vec3 tidalShade(TidalSurface s,vec3 n,vec3 v,float lamp){
    vec3 l=normalize(vec3(-1.4+1.6*sin(lamp),1.25,1.45+.35*cos(lamp)));
    vec3 h=normalize(l+v),r=reflect(-v,n);
    float nv=max(.001,dot(n,v)),nl=max(0.,dot(n,l)),nh=max(0.,dot(n,h));
    float a=s.roughness*s.roughness;
    float den=nh*nh*(a*a-1.)+1.;
    float D=a*a/(3.14159*den*den);
    float k=.5*a;
    float G=.25/((nv*(1.-k)+k)*(nl*(1.-k)+k));
    vec3 f0=mix(vec3(.04),s.baseColor,s.metallic);
    vec3 F=f0+(1.-f0)*pow(max(0.,1.-dot(v,h)),5.);
    vec3 c=(s.baseColor*(1.-s.metallic)*.318*(1.-F)+D*G*F)*nl*3.25;
    float ang=lamp*.46;
    vec3 t=vec3(cos(ang)*r.x+sin(ang)*r.z,r.y,-sin(ang)*r.x+cos(ang)*r.z);
    vec3 sky=vec3(.028,.042,.089)+vec3(.55,.74,1.)*smoothstep(-.38,.89,t.y);
    float z=.04+.65*a;
    float panel=dot(t,vec3(.51,.83,.22));
    sky+=vec3(3.5,3.65,4.)*(1.-smoothstep(.13,.13+z,abs(panel-.68)))*smoothstep(-.45,.35,-t.x);
    sky+=vec3(3.,2.6,2.1)*exp(-abs(panel+.63)/z);
    sky+=vec3(.45,1.35,1.7)*smoothstep(.58,.9,t.x);
    sky+=vec3(.94,.65,1.48)*smoothstep(.65,.97,-t.z);
    sky+=vec3(1.9,2.55,2.9)*exp(-abs(t.x-.82)/z);
    c+=sky*(f0+(1.-f0)*pow(1.-nv,4.))*(1.-.6*s.roughness)+s.emission;
    c=clamp((c*(2.51*c+.03))/(c*(2.43*c+.59)+.14),0.,1.);
    return pow(c,vec3(.454545));
}


// Adapter for the gallery mesh profile. The SDK supplies a rotating sphere.
void mainImage(out vec4 color,in vec2 unused){
 float a=.25*uTime,c=cos(a),s=sin(a);
 mat3 rot=mat3(c,0.,-s,0.,1.,0.,s,0.,c);
 vec3 v=normalize(vec3(0.,0.,3.5)-vPosition);
 float phase=6.28318530718*fract(uTime/15.000000);
 TidalSurface material=tidalSurface(vObject,transpose(rot)*normalize(vNormal),transpose(rot)*v,
   phase,1.720000,0.440000,0.258000,0.076000);
 color=vec4(tidalShade(material,normalize(rot*material.normalOS),v,phase*2.),1.);
}