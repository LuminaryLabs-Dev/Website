float zg(float x,float w){float v=x/w;return exp(-v*v);}
void mainImage(out vec4 color,in vec2 px){
 vec2 p=uvp(px);p.x*=min(uResolution.x,uResolution.y)/uResolution.x;float b=.5+.5*sin(uTime*.55);vec3 c=vec3(.004,.009,.019);float aa=2./min(uResolution.x,uResolution.y);
 float frame=1.-smoothstep(.86,.88,max(abs(p.x),abs(p.y)));c+=frame*vec3(.005,.018,.027)*(1.-.25*dot(p,p));
 float grid=1.-smoothstep(aa,aa*2.,abs(fract(p.x*8.+.5)-.5)/8.);c+=vec3(.006,.019,.028)*grid*frame;
 for(int i=0;i<5;i++){float k=float(i),y=(k-2.)*.30,x=p.x-.08*sin(k*1.9),split=(.18+.08*k)*b;float band=1.-smoothstep(.09,.115,abs(p.y-y));vec3 hue=pal(.04+k*.14);
 float width=max(.009,aa);float lines=zg(x,width)+.65*(zg(x-split,width)+zg(x+split,width));float glow=zg(x,.042)+.55*(zg(x-split,.042)+zg(x+split,.042));c+=hue*(lines*2.5+glow*.20)*band; c+=vec3(.015,.034,.05)*zg(abs(p.y-y)-.125,aa)*frame;}
 float border=zg(max(abs(p.x),abs(p.y))-.87,aa);c+=vec3(.035,.065,.085)*border;
 float bar=step(-.77,p.x)*step(p.x,-.77+1.54*b)*zg(p.y+.81,.009);c+=vec3(.03,.48,.33)*bar;
 color=vec4(tone(c),1.);
}
