// An incandescent lava river crosses a dark volcanic caldera.
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float t=uTime*.21;float h=.03;
 vec3 c=mix(vec3(.24,.065,.045),vec3(.014,.025,.075),smoothstep(h,1.,p.y));
 float plume=fb(vec2(p.x*5.-t*.28,p.y*3.-t*.65));float plumeX=p.x+.48-.26*max(p.y-.35,0.);
 c+=vec3(.38,.09,.027)*smoothstep(.28,.7,plume)*exp(-abs(plumeX)*5.)*smoothstep(.28,.60,p.y);
 c+=star(p*55.)*vec3(.24,.23,.29)*smoothstep(.48,.9,p.y);
 for(int i=0;i<3;i++){float j=float(i),ridge=h+.075+j*.045+.13*fb(vec2(p.x*(2.+j),j*8.+4.));
  float cone=(p.x+.48-j*.08)*2.75,crater=(p.x+.47)*22.;ridge+=.35*exp(-cone*cone)*(1.-.20*exp(-crater*crater));
  vec3 rock=mix(vec3(.11,.065,.08),vec3(.018,.023,.036),j/2.);c=mix(c,rock,1.-smoothstep(ridge-.005,ridge+.005,p.y));}
 if(p.y<h){float depth=max(.035,h-p.y),z=.42/depth,x=p.x*z;float river=.37*sin(z*1.22)+.24*sin(z*.65+1.);float w=.22+.06*sin(z*.9);float d=abs(x-river);float n=fb(vec2(x*8.,z*5.));
  float rocks=noise2(vec2(x*12.,z*11.));vec3 ground=vec3(.024,.019,.025)*(.40+2.*n);ground+=vec3(.027,.018,.012)*smoothstep(.55,.74,rocks);
  float px=2./min(uResolution.x,uResolution.y);float dz=z/depth;float aa=min(.12,px*(z+dz*(abs(p.x)+.37*1.22+.24*.65)));float lava=1.-smoothstep(w*.82-aa,w+aa,d);float crust=smoothstep(.28,.64,fb(vec2(x*13.,z*9.-t*2.)));vec3 hot=mix(vec3(.46,.022,.003),vec3(2.8,.58,.035),crust);float veins=exp(-abs(crust-.52)*18.);hot+=vec3(.65,.15,.008)*veins;
  float distanceFog=smoothstep(4.,12.,z);c=mix(ground+hot*lava+vec3(.32,.048,.008)*exp(-d*5.)*.55,vec3(.026,.021,.029)+hot*lava*.18,distanceFog*.8);}
 color=vec4(tone(c),1.);
}
