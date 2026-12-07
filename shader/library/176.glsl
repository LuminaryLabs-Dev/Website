// Karman vortex street: analytic alternating vortex wake, not a fluid simulation.
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float t=uTime*.42;vec2 q=p;float obstacle=length(p-vec2(-.73,0.));
 for(int i=0;i<10;i++){float n=float(i),x=mod(n*.34+t,3.4)-.58;float side=mod(n,2.)*2.-1.;vec2 d=p-vec2(x,side*.22);float k=side*.095*exp(-dot(d,d)*4.0)/(dot(d,d)+.028)*smoothstep(-.58,-.24,x)*(1.-smoothstep(2.3,2.82,x));q+=k*vec2(-d.y,d.x)*smoothstep(-.65,-.30,p.x);}
 float dye=.5+.5*cos(q.y*48.+2.8*sin(q.x*1.3));float line=pow(dye,5.);float wake=exp(-p.y*p.y*2.5);float grid=(1.-smoothstep(.018,.05,abs(fract(p.x*3.)-.5)))*.009;vec3 c=mix(vec3(.025,.07,.10),vec3(.13,.52,.68),line*.65*wake);c+=vec3(.83,.30,.08)*pow(.5+.5*cos(q.y*23.+q.x*1.8),12.)*.30*wake;float aa=2./min(uResolution.x,uResolution.y);c+=vec3(grid);c+=vec3(.12,.30,.32)*exp(-abs(obstacle-.19)*40.);c=mix(c,vec3(.78,.83,.76)*(.45+.55*sat((p.y+.18)/.36)),1.-smoothstep(.18-aa,.18+aa,obstacle));color=vec4(c,1.);
}
