void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel),c=vec2(-.743643887,.131825904)+p*.16*exp(.7*sin(uTime*.22));
 vec2 z=vec2(0.);float n=0.,m=0.,trap=10.;int limit=uQuality<.5?80:128;
 for(int i=0;i<128;i++){if(i>=limit)break;z=vec2(z.x*z.x-z.y*z.y,2.*z.x*z.y)+c;m=dot(z,z);trap=min(trap,abs(length(z)-.65));n+=1.;if(m>256.)break;}
 float k=n+1.-log2(max(1.,log2(max(2.,sqrt(m)))));vec3 col=mix(vec3(.035,.14,.20),vec3(.98,.68,.29),.5+.5*cos(k*.31));
 col*=.82+.18*cos(k*.9);col+=vec3(.10,.30,.35)*exp(-trap*25.);if(m<=256.)col=vec3(.018,.033,.053)+vec3(.09,.15,.18)*exp(-trap*35.);color=vec4(clamp(col,0.,1.),1.);
}
