float hash21(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=(2.0*pixel-uResolution)/uResolution.y;
    vec2 q=p*9.0+vec2(uTime*0.23,0.0), cell=floor(q), f=fract(q)-0.5;
    float h=hash21(cell), edge=min(abs(f.x),abs(f.y));
    float trace=exp(-edge*65.0)*0.45;
    float via=exp(-abs(length(f)-0.10)*90.0);
    float pulse=pow(0.5+0.5*sin(cell.x*0.8+cell.y*1.3-uTime*1.8),9.0);
    float bevel=smoothstep(0.01,0.045,0.5-max(abs(f.x),abs(f.y)));
    vec3 c=vec3(0.012,0.019,0.027)+bevel*(0.015+0.045*h);
    c+=trace*vec3(0.03,0.25,0.31)+pulse*(trace+via)*vec3(0.06,0.85,1.0);
    c+=via*vec3(0.35,0.13,0.03)*h;
    color=vec4(1.0-exp(-c*2.0),1.0);
}
