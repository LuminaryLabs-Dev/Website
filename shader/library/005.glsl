float lightweb(vec2 p,float t){
    vec2 q=p+0.24*vec2(sin(p.y*2.3+t),cos(p.x*2.1-t));
    float v=sin(q.x*5.4+sin(q.y*3.1+t))+cos(q.y*5.2+sin(q.x*2.9-t));
    return exp(-abs(v)*10.0);
}
void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=(2.0*pixel-uResolution)/uResolution.y;float t=uTime*0.28;
    vec3 c=vec3(0.015,0.05,0.075);
    c+=vec3(lightweb(p+vec2(0.016,0),t),lightweb(p,t),lightweb(p-vec2(0.016,0),t))*vec3(0.28,0.85,1.0);
    c+=0.35*lightweb(p*1.6+vec2(2.3,0.7),-t)*vec3(0.15,0.55,0.85);
    c*=0.7+0.3*exp(-dot(p,p)*0.5);
    color=vec4(1.0-exp(-c*1.8),1.0);
}
