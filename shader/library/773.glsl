// Rain Shadow Transect — stylized atmospheric landscape, not a weather solver.
float rsRidge(float x,float k){float g=(x+.08)*1.5;return .18+.43*exp(-g*g)+.15*noise2(vec2(x*3.+k,k))+.055*noise2(vec2(x*14.,k));}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float t=uTime*.08;float wet=1.-smoothstep(-.35,.6,p.x);
 vec3 c=mix(vec3(.95,.67,.37),vec3(.19,.38,.52),wet);c=mix(c,vec3(.74,.76,.71),.2*sat(p.y+.1));
 float cloud=fb(vec2(p.x*3.-t,p.y*6.));float cm=smoothstep(.43,.66,cloud)*smoothstep(.15,.65,p.y)*wet;
 c=mix(c,vec3(.73,.81,.85),cm*.85);float sun=length(p-vec2(.65,.72));c=mix(c,vec3(1.,.87,.62),.6*(1.-smoothstep(.085,.092,sun))*(1.-wet));c+=vec3(.11,.045,.005)*exp(-7.*sun);
 for(int i=0;i<5;i++){float k=float(i);float y=rsRidge(p.x+.13*k,k*11.)-.24*k;float m=1.-smoothstep(y-.006,y+.006,p.y);vec3 land=mix(vec3(.69,.34,.13),vec3(.065,.27,.22),wet);land=mix(land,vec3(.51,.58,.56),.66-k*.13);vec2 texUV=vec2(p.x*16.+k*7.,p.y*31.);float tex=.67*noise2(texUV)+.33*noise2(texUV*2.1);land*=.82+.28*tex;float crest=exp(-abs(p.y-y)*70.);land+=crest*vec3(.10,.12,.09);c=mix(c,land,m);}
 float rain=pow(.5+.5*sin(90.*(p.x+.17*p.y)+t*17.+3.*noise2(p*4.)),12.);c=mix(c,vec3(.72,.82,.86),rain*.10*wet*smoothstep(.02,.6,p.y));float mY=(p.y-.02)*8.;float mist=exp(-mY*mY)*wet*.12;c=mix(c,vec3(.5,.67,.67),mist);color=vec4(clamp(c,0.,1.),1.);
}
