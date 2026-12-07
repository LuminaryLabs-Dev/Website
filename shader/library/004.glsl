float surface(vec2 p,float t){return sin(p.x*4.0+sin(p.y*3.0+t))*0.18+cos(p.y*5.0+p.x*2.0-t)*0.12+sin(length(p)*9.0-t*1.6)*0.07;}
void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=(2.0*pixel-uResolution)/uResolution.y;float t=uTime*0.35,e=0.004;
    float h=surface(p,t);
    vec3 n=normalize(vec3(h-surface(p+vec2(e,0),t),h-surface(p+vec2(0,e),t),e));
    vec3 r=reflect(vec3(0,0,-1),n);
    float band=0.5+0.5*sin(15.0*r.x+5.0*r.y);
    vec3 c=mix(vec3(0.025,0.045,0.08),vec3(0.66,0.79,0.93),smoothstep(0.12,0.85,band));
    c+=pow(max(0.0,dot(r,normalize(vec3(-0.4,0.7,0.8)))),20.0)*vec3(0.9,0.65,0.28);
    c*=0.85+0.15*cos(p.y*1.8);
    color=vec4(1.0-exp(-c*1.7),1.0);
}
