// Saltation Chronicle: calm, rising wind, peak grain transport, and settling; an illustrative periodic model.
float dune(float x,float t){return -.40+.16*sin(x*2.3+.32*sin(t))+.07*sin(x*5.7+.2*cos(t));}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float phase=fract(uTime/max(uDuration,1.));float wind=pow(max(0.,sin(PI*phase)),1.5);float t=2.*PI*phase;vec3 c=mix(vec3(.88,.48,.26),vec3(.11,.22,.39),sat(p.y*.66+.34));float sun=length(p-vec2(-.43,.35));c+=vec3(.18,.10,.035)*exp(-sun*4.);c=mix(c,vec3(1.,.85,.52),1.-smoothstep(.145,.153,sun));
 for(int i=0;i<3;i++){float k=float(i);float h=dune(p.x*(.48+k*.24)+k*2.,t)-.19*k+.30;vec3 sand=mix(vec3(.43,.22,.19),vec3(.77,.42,.21),k*.39);sand*=.93+.07*cos(p.x*2.+k);c=mix(c,sand,1.-smoothstep(h-.006,h+.006,p.y));}
 float h=dune(p.x,t);float slope=(dune(p.x+.008,t)-h)/.008;float grain=noise2(p*vec2(180.,150.));float ripple=.5+.5*sin(40.*p.x+9.*sin(p.y*12.)+3.*sin(p.x*4.));vec3 ground=mix(vec3(.27,.11,.055),vec3(.81,.43,.16),sat(.54-slope*.5));ground*=.89+.075*ripple+.07*grain;c=mix(c,ground,1.-smoothstep(h-.004,h+.004,p.y));
 if(p.y>-.70&&p.y<.18&&wind>.01)for(int i=0;i<48;i++){if(uQuality<.5&&i>=34)break;float k=float(i),base=-2.+4.*h2(vec2(k,2.));float a=fract(h2(vec2(k,5.))+phase*6.);float x=base+.65*a,y=dune(x,t)+1.45*wind*a*(1.-a);float b=max(0.,a-.045),xx=base+.65*b,yy=dune(xx,t)+1.45*wind*b*(1.-b);float d=length((p-vec2(x,y))*vec2(.8,1.));float trail=seg(p,vec2(xx,yy),vec2(x,y));float m=wind*max(1.-smoothstep(.004,.010,d),.26*(1.-smoothstep(.001,.006,trail)));c=mix(c,vec3(1.,.86,.49),m);}
 float haze=exp(-pow((p.y-h-.07)/.12,2.))*.065*wind;c=mix(c,vec3(.92,.55,.27),haze);color=vec4(clamp(c,0.,1.),1.);
}
