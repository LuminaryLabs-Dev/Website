// Spherulite Micrograph: crossed-polarizer-inspired radial birefringent domains.
#define SP_SCALE 1.65
#define SP_SAT .88
#define SP_FIBER .27
void mainImage(out vec4 color,in vec2 pixel){vec2 p=uvp(pixel)*SP_SCALE;vec2 cell=floor(p);float best=1e5,second=1e5;vec2 d=vec2(0),seed=vec2(0);for(int y=-1;y<=1;y++)for(int x=-1;x<=1;x++){vec2 k=cell+vec2(x,y);vec2 center=k+.18+.64*vec2(h2(k),h2(k+31.));vec2 v=p-center;float r=dot(v,v);if(r<best){second=best;best=r;d=v;seed=k;}else second=min(second,r);}
float r=sqrt(best),ang=atan(d.y,d.x+1e-6);float a=ang+uTime*.12;float pol=sin(2.*a);float cross=pol*pol;float retard=(10.+5.*h2(seed+13.))*r+1.5*sin(11.*r)+2.5*h2(seed);vec3 spec=.5+.5*cos(retard+vec3(0.,1.5,3.7));spec=mix(spec,vec3(.95,.64,.27),.15);float arg=ang*95.+7.*sin(r*12.);float f=sin(arg)*(1.-smoothstep(.8,2.5,fwidth(arg)))*smoothstep(.015,.10,r);float fib=1.-SP_FIBER*(.5+.5*f);float edge=smoothstep(.0,.037,second-best);vec3 c=vec3(.012,.013,.023)+cross*edge*fib*mix(vec3(.55),spec,SP_SAT);c*=.87+.13*noise2(p*95.);c*=.72+.28*exp(-dot(uvp(pixel),uvp(pixel))*.5);c+=vec3(.16,.11,.08)*exp(-r*55.);color=vec4(tone(c),1.);}
