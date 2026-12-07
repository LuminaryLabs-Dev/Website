// Original analytic circular billiard: equal-angle specular impacts.
float sq(float x){return x*x;}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float aa=2./min(uResolution.x,uResolution.y),r=length(p),t=uTime*.14;
 vec3 c=vec3(.006,.014,.022)+vec3(.015,.043,.05)*exp(-r*r*2.);
 float R=.79, a=t*.3, delta=2.*PI*9./23.; float inside=1.-smoothstep(R-aa,R+aa,r);
 c+=inside*vec3(.018,.033,.031);float lines=0.,glow=0.,nodes=0.;
 for(int i=0;i<23;i++){float j=float(i),b=a+j*delta;vec2 x=R*vec2(cos(b),sin(b)),y=R*vec2(cos(b+delta),sin(b+delta));float d=seg(p,x,y);float weight=.24+.76*exp(-.1*min(abs(j-mod(t*7.,23.)),23.-abs(j-mod(t*7.,23.))));lines+=weight*(1.-smoothstep(.001,.001+aa,d));glow+=weight*exp(-d*95.);nodes+=exp(-length(p-x)*95.);}
 c+=vec3(.11,.46,.55)*lines*.8+vec3(.04,.14,.19)*glow*.24+vec3(.95,.57,.22)*nodes*.65;
 c+=vec3(.025,.08,.08)*exp(-sq((r-R*abs(cos(delta*.5)))*125.));c+=vec3(.06,.035,.012)*exp(-sq((r-.815)*95.));float rim=1.-smoothstep(.003,.003+aa,abs(r-R));c=mix(c,vec3(.82,.59,.30),rim);float ang=r>.000001?atan(p.y,p.x):0.;float ticks=pow(.5+.5*cos(ang*72.),20.)*(1.-smoothstep(.012,.012+aa,abs(r-.84)));c+=ticks*vec3(.65,.48,.25);
 float phase=mod(t*7.,23.);float b=a+floor(phase)*delta;vec2 x=R*vec2(cos(b),sin(b)),y=R*vec2(cos(b+delta),sin(b+delta));float d=length(p-mix(x,y,fract(phase)));c+=vec3(.9,.35,.07)*exp(-seg(p,x,mix(x,y,fract(phase)))*120.)*.85;c+=vec3(1.,.63,.25)*exp(-d*40.)*1.4;
 c*=1.-.25*smoothstep(.9,1.65,r);color=vec4(tone(c),1.);
}
