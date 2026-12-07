// Large liquid folds carry smaller ripples along their crests.
vec2 chromeSlope(vec2 p,float t){
    float a=3.2*p.x+1.15*sin(2.2*p.y+t);
    float b=4.1*p.y+1.65*p.x-t;
    float r=sqrt(dot(p,p)+.018);
    float c=7.1*r-1.6*t;
    vec2 da=vec2(3.2,2.53*cos(2.2*p.y+t));
    vec2 db=vec2(1.65,4.1);
    vec2 dc=7.1*p/r;
    float f=2.*a-.65*b+.25*sin(c);
    return .23*cos(a)*da-.15*sin(b)*db+.095*cos(c)*dc
         +.022*cos(f)*(2.*da-.65*db+.25*cos(c)*dc);
}
float chromeStrip(vec3 r,vec3 axis,float center,float width){
    float x=dot(r,axis)-center;
    float w=width+fwidth(x)*.65;
    return exp(-x*x/(w*w));
}
void mainImage(out vec4 color,in vec2 px){
    vec2 p=uvp(px);float t=uTime*.35;
    vec2 g=chromeSlope(p,t);
    vec3 n=normalize(vec3(-g,1.));
    vec3 v=normalize(vec3(-p*.075,1.));
    vec3 r=reflect(-v,n);
    float rough=.095+.045*(.5+.5*sin(p.x*3.+p.y*2.+t));
    vec3 key=normalize(vec3(-.55,.55,1.));
    float horizon=dot(r,normalize(vec3(.23,.94,.19)));
    float soft=smoothstep(-.13,.32,horizon);
    vec3 env=mix(vec3(.009,.013,.021),vec3(.57,.64,.72),soft);
    vec3 axis=normalize(vec3(.8,.18,-.35));
    float keyBand=chromeStrip(r,axis,.14,.105+rough*.25);
    float rim=chromeStrip(r,axis,.23,.027+rough*.12);
    env+=vec3(2.6,2.5,2.35)*(keyBand+.29*rim)*smoothstep(-.35,.7,r.y);
    vec3 fill=normalize(vec3(-.25,.7,.6));
    env+=vec3(.58,1.12,1.95)*chromeStrip(r,fill,-.1,.12+rough*.32);
    env+=vec3(.72,.58,.43)*chromeStrip(r,normalize(vec3(.08,1.,.12)),-.7,.14);
    env*=.79+.21*smoothstep(-.6,.75,r.z);
    vec3 base=vec3(.83,.87,.94);
    vec3 c=env*fresnel(sat(dot(n,v)),base)+brdf(base,.98,rough,n,v,key,vec3(1.1,1.,.9));
    color=vec4(tone(c),1.);
}
