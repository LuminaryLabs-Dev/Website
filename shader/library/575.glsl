// Stylized aerial tidal bore: an upstream traveling hydraulic front, not CFD.
float boreCenter(float y){return .35*sin(y*1.85)+.15*sin(y*4.3);}
void mainImage(out vec4 color,in vec2 pixel){vec2 p=uvp(pixel);float t=uTime*.18;float y=p.y;float x=p.x-boreCenter(y);float n=fb(p*7.);float mud=fb(p*vec2(19.,11.));float width=.39+.11*sin(y*3.1);float shore=abs(x)-width+.05*(n-.5);float aa=2./min(uResolution.x,uResolution.y);
 vec3 sand=mix(vec3(.19,.21,.15),vec3(.66,.55,.36),.65*n+.35*mud);float channels=pow(.5+.5*sin(x*27.+5.*fb(p*3.)),12.);sand-=.035*channels;float marsh=smoothstep(.51,.70,fb(p*vec2(9.,13.)))*smoothstep(.035,.18,shore);sand=mix(sand,vec3(.21,.30,.16)*( .65+.55*mud),marsh*.72);vec3 water=mix(vec3(.035,.18,.20),vec3(.12,.42,.39),smoothstep(-.20,.02,shore));
 water+=.018*sin(y*75.+10.*x+4.*n-t*6.);float ripple=noise2(vec2(x*55.,y*90.-t*2.));water+=.035*(ripple-.5);
 float pos=.68*sin(t);float front=y-pos-.19*x*x/width;float foam=exp(-abs(front+.014*sin(x*44.)+.018*(noise2(p*35.)-.5))*58.);float waves=exp(-max(0.,front)*5.)*smoothstep(-.04,.06,front)*pow(.5+.5*cos(front*65.+n*8.),5.);water=mix(water,vec3(.83,.94,.87),sat(foam*.95+waves*.40));
 vec3 c=mix(water,sand,smoothstep(-aa,aa,shore));c=mix(c,vec3(.92,.77,.49),.35*exp(-abs(shore)*85.));c*=1.-.12*smoothstep(.4,2.1,length(p));color=vec4(clamp(c,0.,1.),1.);}
