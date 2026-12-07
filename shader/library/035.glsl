// Beneath the Surface — refracted wave interference, bounded fold highlights.
vec2 bsSlope(vec2 p,float t){
    vec2 k1=vec2(3.6,1.7), k2=vec2(-1.8,4.1), k3=vec2(5.3,-3.2);
    return .073*k1*cos(dot(k1,p)+t*.72)+.056*k2*cos(dot(k2,p)-t*.59)+.022*k3*cos(dot(k3,p)+t*.38);
}
float bsCaustic(vec2 p,float t,float scale){
    vec2 q=p*scale; vec2 g=bsSlope(q*.65,t);
    vec3 n=normalize(vec3(-g,1.));
    vec3 ray=refract(normalize(vec3(.17,-.11,-1.)),n,.7502);
    q+=ray.xy*.85;
    float a=sin(8.9*q.x+1.35*sin(4.1*q.y+t*.36)+.14*sin(dot(q,vec2(13.,-9.))+t*.55));
    float b=cos(9.3*q.y+1.15*sin(4.7*q.x-t*.28)+.12*cos(dot(q,vec2(10.,14.))-t*.42));
    float f=a+b+.22*sin(dot(q,vec2(3.2,-4.9))+t*.21);
    float w=max(.018,.8*fwidth(f));
    float core=exp(-abs(f)/(w+.018));
    float halo=exp(-abs(f)/(.14+w));
    return .83*core+.17*halo;
}
// Projected light concentration, using a bounded shallow-water ray-map Jacobian.
float bsFocus(vec2 p,float t){
    vec2 a=vec2(3.6,1.7),b=vec2(-1.8,4.1),c=vec2(5.3,-3.2);
    mat2 H=-.073*sin(dot(a,p)+t*.72)*outerProduct(a,a)
           -.056*sin(dot(b,p)-t*.59)*outerProduct(b,b)
           -.022*sin(dot(c,p)+t*.38)*outerProduct(c,c);
    float d=determinant(mat2(1.)+.85*H);
    return .20/(.20+abs(d));
}
void mainImage(out vec4 color,in vec2 px){
    vec2 p=uvp(px); float t=uTime*.38; vec2 uv=px/uResolution;
    float depth=.35+2.6*pow(1.-uv.y,1.15);
    vec2 q=vec2(p.x*(.78+.22*uv.y),p.y*1.08)+vec2(.14,-.08);
    float c=bsCaustic(q,t,1.); float secondary=0.;
    if(uQuality>.25) secondary=bsCaustic(q+vec2(.41,-.28),t*.82,1.65);
    float focus=bsFocus(q*.65,t);
    float axis=p.x+.27-.52*(1.-uv.y);
    float shaft=exp(-2.6*axis*axis);
    float broad=.55+.45*shaft;
    float fan=pow(.5+.5*cos(6.8*(p.x+.18-.48*(1.-uv.y))+.42*sin(t*.32)),5.);
    float rays=shaft*(.70+.30*fan);
    vec3 trans=exp(-vec3(1.4,.48,.23)*depth);
    vec3 water=vec3(.006,.055,.105)*(1.-trans);
    vec3 light=vec3(.021,.115,.18)+vec3(.82,1.55,1.64)*(c*(.70+.64*focus)+.15*secondary);
    vec3 inscatter=vec3(.025,.20,.24)*rays*exp(-.63*depth);
    color=vec4(tone(light*trans*broad+water+inscatter),1.);
}
