void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=(2.0*pixel-uResolution)/uResolution.y;
    float r=length(p), a=atan(p.y,p.x), t=uTime*0.24;
    float spiral=a*5.0+8.0*log(r+0.12)-t*2.0;
    float ribbons=pow(0.5+0.5*sin(spiral+0.8*sin(r*9.0-t)),7.0);
    float rings=pow(0.5+0.5*cos(21.0*r+t*2.0),12.0);
    vec3 c=vec3(0.015,0.009,0.042)+ribbons*vec3(0.26,0.09,0.75)/(0.35+r);
    c+=rings*ribbons*vec3(0.15,0.65,0.95)*0.7;
    c+=exp(-r*13.0)*vec3(1.0,0.7,0.95);
    color=vec4(1.0-exp(-c),1.0);
}
