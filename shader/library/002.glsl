void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=(2.0*pixel-uResolution)/uResolution.y;
    float t=uTime*0.19;
    vec3 c=vec3(0.008,0.018,0.045);
    for(int i=0;i<6;i++){
        float f=float(i);
        float y=0.25*sin(p.x*1.7+f*0.7+t)+0.1*sin(p.x*4.2-f+t*1.3)-0.34+f*0.12;
        float d=p.y-y;
        float ribbon=exp(-abs(d)*22.0)*0.6+exp(-d*d*14.0)*0.12;
        float fold=0.35+0.65*pow(0.5+0.5*sin(p.x*11.0+f*1.3+t+3.0*sin(p.x*2.0)),2.0);
        vec3 hue=mix(vec3(0.03,0.85,0.48),vec3(0.34,0.13,0.9),f/5.0);
        c+=ribbon*fold*hue;
    }
    color=vec4(1.0-exp(-c*1.6),1.0);
}
