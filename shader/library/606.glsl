float teaSq(float x){return x*x;}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float aa=2./min(uResolution.x,uResolution.y),t=fract(uTime/max(uDuration,1.));
 vec3 c=mix(vec3(.018,.023,.025),vec3(.20,.24,.19),exp(-dot(p-vec2(-.4,.35),p-vec2(-.4,.35))*.8));
 float table=1.-smoothstep(-.72,-.68,p.y);c=mix(c,vec3(.17,.102,.056)+.03*noise2(p*vec2(9.,150.)),table);
 float shadow=exp(-2.*dot((p-vec2(.10,-.73))/vec2(.80,.11),(p-vec2(.10,-.73))/vec2(.80,.11)));c*=1.-.68*shadow;
 float y=p.y+.04;float width=.54+.065*y-.055*exp(-teaSq((y+.62)*12.));float glass=max(abs(p.x)-width,max(-y-.65,y-.63));
 float vessel=1.-smoothstep(-aa,aa,glass);float rise=smoothstep(.02,.69,t),fade=1.-smoothstep(.83,1.,t),bloom=rise*fade;
 float surface=.36+.006*sin(p.x*17.+6.2831853*t)*sin(3.14159265*t);float water=1.-smoothstep(-aa,aa,y-surface);
 vec2 q=p-vec2(0.,-.64);float height=max(q.y,0.);float stretch=.065+.41*height;
 float curl=q.x-.10*sin(q.y*10.-6.2831853*t)*smoothstep(0.,.25,height);
 float n=fb(vec2(q.x*15.+sin(q.y*7.-t*6.2831853)*1.5,q.y*11.-t*4.));
 float plume=exp(-teaSq(curl/max(stretch,.02))*1.8)*smoothstep(-.035,.04,q.y)*exp(-teaSq(q.y/(.12+1.45*rise))*1.3);
 float filaments=smoothstep(.25,.72,n);float pigment=clamp(bloom*(.24+plume*(.45+1.15*filaments))*1.9,0.,1.);
 vec3 liquid=mix(vec3(.52,.58,.39),vec3(.61,.135,.012),pigment);liquid+=vec3(.21,.085,.015)*plume*filaments*bloom;liquid*=.75+.25*exp(-abs(p.x)*3.5);
 c=mix(c,liquid,vessel*water*.93);float rim=exp(-abs(glass)*130.);c+=rim*vec3(.39,.46,.38);c+=vessel*exp(-abs(y-surface)*110.)*vec3(.42,.32,.14);
 for(int i=0;i<9;i++){float k=float(i),a=(k-4.)*(.13+.24*bloom);vec2 z=rot(a)*(q-vec2(.028*(k-4.)*bloom,.045+.11*bloom));float l=length(z/vec2(.018+.008*bloom,.046+.105*bloom));float leaf=1.-smoothstep(.90,1.06,l);vec3 leafCol=mix(vec3(.065,.038,.009),vec3(.29,.19,.041),sat(z.x*29.+.5));leafCol+=vec3(.12,.08,.018)*exp(-abs(z.x)*200.);c=mix(c,leafCol,leaf*vessel*water);}
 float ref=exp(-teaSq((p.x+.42+.02*y)*88.));c+=vessel*(ref*.30+exp(-teaSq((p.x-.46)*48.))*.10)*vec3(.88,.93,.72);
 float ellipse=length(vec2(p.x/.58,(y-.63)/.085));c+=exp(-abs(ellipse-1.)*46.)*vec3(.30,.35,.26);float bottom=length(vec2(p.x/.47,(y+.61)/.062));c+=exp(-abs(bottom-1.)*50.)*vec3(.28,.29,.18);
 c+=table*vec3(.22,.09,.018)*exp(-teaSq((p.y+.76)*15.)-teaSq((p.x-.25)*1.8))*(.25+bloom*.7);
 color=vec4(clamp(c,0.,1.),1.);
}
