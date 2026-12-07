// Original procedural Mandelbrot distance-field study.
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel),c=vec2(-.65,.02)+p*mix(1.32,1.16,smoothstep(1.,1.4,uResolution.x/uResolution.y))*(.92+.08*cos(uTime*.24));
 vec2 z=vec2(0),d=vec2(0);float n=0.;bool escaped=false;
 for(int i=0;i<100;i++){if(i>=72&&uQuality<.5)break;d=clamp(2.*vec2(z.x*d.x-z.y*d.y,z.x*d.y+z.y*d.x)+vec2(1,0),vec2(-1e16),vec2(1e16));z=vec2(z.x*z.x-z.y*z.y,2.*z.x*z.y)+c;n+=1.;if(dot(z,z)>64.){escaped=true;break;}}
 vec3 col=vec3(.014,.020,.033)+.025*exp(-dot(p,p)*.45);
 if(escaped){float r=length(z),k=n+1.-log2(log2(r));float dist=.5*r*log(r)/max(length(d),.00001);float a=exp(-dist*145.);col=mix(vec3(.035,.18,.22),vec3(.88,.58,.23),a);col*=.72+.28*cos(k*.47);col+=.075*exp(-abs(fract(k*.22)-.5)*14.);col+=vec3(.10,.22,.26)*exp(-dist*14.)*(1.-a);}
 col*=1.-.16*sat(dot(p,p)*.27);color=vec4(clamp(col,0.,1.),1.);
}
