void mainImage(out vec4 color,in vec2 px){
 vec2 p=uvp(px);vec2 z=p*vec2(2.35,3.65)+vec2(.15+.15*sin(uTime*.16),.08*cos(uTime*.13));float it=0.,trap=10.,last=0.;int limit=uQuality>.5?48:36;
 for(int i=0;i<48;i++){if(i>=limit||z.x>9.||abs(z.y)>500.)break;float v=exp(clamp(z.x,-16.,9.));z=v*vec2(cos(z.y),sin(z.y))+vec2(-.78,.08);trap=min(trap,abs(z.y));last=length(z);it+=1.;}
 float escaped=1.-step(float(limit)-.5,it);float smoothIt=it+1.-clamp(log(max(1.,log(max(last,2.)))),0.,3.);float band=.5+.5*cos(smoothIt*.62);vec3 hue=mix(vec3(.018,.11,.15),vec3(1.3,.34,.055),band*band);float energy=exp(-it*.027)*(.48+.52*exp(-trap*4.));vec3 c=vec3(.003,.007,.015)+escaped*hue*energy;c+=vec3(.03,.18,.22)*exp(-trap*9.)*(1.-escaped);c*=.92+.08*cos(p.y*1.7);color=vec4(tone(c),1.);
}
