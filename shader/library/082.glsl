// Mokume Gane: layered metal grain with moving reflected studio light.
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel),q=rot(.32)*p;float t=uTime*.24;
 float grain=q.y*7.+3.5*fb(q*1.7)+1.9*sin(q.x*2.4+sin(q.y*3.));float layer=.5+.5*sin(grain*6.28318);float aa=max(.025,fwidth(grain));
 vec3 copper=vec3(.78,.29,.105),silver=vec3(.72,.76,.79),dark=vec3(.12,.07,.055);
 vec3 base=mix(copper,silver,smoothstep(.42-aa,.42+aa,layer));base=mix(base,dark,smoothstep(.88-aa,.88+aa,layer));
 vec3 n=normalize(vec3(.11*sin(grain*6.28),.14*cos(grain*6.28),1.));vec3 l=normalize(vec3(sin(t),.5,1.));
 vec3 c=studio(base,.85,.33,n,vec3(0,0,1));c+=.18*pow(max(dot(n,normalize(l+vec3(0,0,1))),0.),18.);c=tone(c);float micro=sin(230.*q.x+2.*sin(q.y*9.));c+=.024*micro*(1.-smoothstep(.1,1.5,fwidth(230.*q.x)));
 c+=.045*(noise2(pixel*.5)-.5);color=vec4(clamp(c,0.,1.),1.);
}
