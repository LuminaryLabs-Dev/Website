// Rainlit Window: analytic wet-glass lens field. Single-pass, no textures.
// Defocused street: a quiet upper sky and a low, asymmetric band of lights.
vec3 lamps(vec2 p){
 vec3 c=mix(vec3(.009,.017,.038),vec3(.025,.052,.080),1.-smoothstep(-.65,.5,p.y));
 float hy=(p.y+.32)*2.3;float haze=exp(-hy*hy);c+=vec3(.024,.035,.046)*haze;
 for(int i=0;i<18;i++){
  float k=float(i);float seed=h2(vec2(k,1.));
  vec2 a=vec2((seed-.5)*3.9,mix(-.67,.22,h2(vec2(k,7.))));
  float r=mix(.055,.20,h2(vec2(k,5.)));vec3 col=mix(vec3(.09,.40,.88),vec3(1.,.34,.065),smoothstep(.15,.8,h2(vec2(k,2.))));
  vec2 v=(p-a)/r;float d2=dot(v,v);float disc=1.-smoothstep(.34,1.44,d2);
  float aperture=disc*(.78+.22*(1.-smoothstep(.12,.50,abs(d2-.54))));
  c+=col*(aperture*.78+exp(-d2*.22)*.10)*( .45+.60*h2(vec2(k,9.)) );
 }
 // A broad warm streetlamp anchors the same rain-and-bokeh subject in both orientations.
 vec2 a=(p-vec2(.36,.11))/vec2(.23,.19);float d=length(a);
 c+=vec3(1.,.42,.09)*(.72*(1.-smoothstep(.57,1.25,d))+.12*exp(-d*d*.18));
 return c;
}
// An elliptical cap has height (1-r^2)^2; use its analytic slope for refraction.
void wetLens(vec2 p,float scale,float layer,inout vec2 offset,inout float mask,inout float spec,inout float edge){
 vec2 q=p*scale;float column=floor(q.x);float speed=mix(.20,.60,h2(vec2(column,layer+4.)));
 q.y+=uTime*speed+2.*h2(vec2(column,layer));vec2 cell=floor(q);vec2 id=cell+vec2(37.*layer,19.*layer);
 vec2 v=fract(q)-.5;v.x-=.19*(h2(id+3.)-.5);v.y-=.14*(h2(id+9.)-.5);
 float r=mix(.075,.235,h2(id+17.)),aspect=mix(.66,.98,h2(id+12.));
 float present=step(mix(.45,.77,layer),h2(id+23.));vec2 e=v*vec2(1.,aspect)/r;
 float rr=dot(e,e),d=sqrt(max(rr,0.));float aa=clamp(2.*scale/(max(1.,min(uResolution.x,uResolution.y))*r),.025,.24);
 float boundary=1.-smoothstep(.43,.49,max(abs(fract(q).x-.5),abs(fract(q).y-.5)));
 float body=(1.-smoothstep(1.-aa,1.+aa,d))*present*boundary;
 float cap=max(0.,1.-rr);vec2 slope=-4.*cap*e*vec2(1.,aspect);
 vec3 n=normalize(vec3(-slope*.82,1.));
 // Winding, connected rivulet behind each larger descending droplet.
 float width=r*.19;float tailY=max(v.y-r*.55,0.);
 float bend=.025*sin(tailY*16.+h2(id+11.)*6.28)*smoothstep(0.,.1,tailY);
 float tx=(v.x-bend)/max(width*(1.-.65*sat(tailY/.36)),.009);
 float tail=exp(-tx*tx)*smoothstep(r*.38,r*.85,v.y)*(1.-smoothstep(.27,.42,v.y))*present*(1.-layer)*smoothstep(.30,.65,h2(id+11.));
 tail*=1.-smoothstep(.43,.49,abs(fract(q).y-.5));
 offset+=(slope*.095*(1.-.42*layer)*body+vec2(-tx*.023*tail,0.));
 mask=max(mask,body*.14+tail*.095);
 float highlight=pow(max(0.,dot(n,normalize(vec3(-.45,.62,.72)))),28.);
 float glancing=pow(sat(1.-n.z),3.);
 spec+=body*(.64*highlight+.045*glancing)*(1.-.60*layer)+tail*.055;
 edge+=present*boundary*(1.-smoothstep(aa*.7,aa*2.8,abs(d-1.)))*(.008+.085*sat(-e.y*.5+.5));
}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel),off=vec2(0.);float mask=0.,spec=0.,edge=0.;
 wetLens(p,4.3,0.,off,mask,spec,edge);wetLens(p+vec2(.113,.174),11.7,1.,off,mask,spec,edge);
 vec3 c=lamps(p+off)*(1.-mask);
 // Fine condensation, only at high quality, with a quiet lower pane gradient.
 if(uQuality>.5){float haze= noise2(p*31.)*.65+noise2(p*71.)*.35;
 c+=vec3(.012,.020,.030)*haze*(1.-smoothstep(-.9,-.18,p.y));}c+=vec3(.48,.64,.83)*edge+vec3(.88,.95,1.)*spec;
 c*=.64+.36*exp(-dot(p,p)*.28);color=vec4(tone(c),1.);
}
