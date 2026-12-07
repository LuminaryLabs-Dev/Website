float coinGauss(float x){return exp(-x*x);}
float coinRelief(vec2 p){
 float r=length(p),a=atan(p.y,p.x+(abs(p.x)<.000001?.000001:0.));
 float ring=coinGauss((r-.69)*75.)+.7*coinGauss((r-.59)*65.);
 float sun=1.-smoothstep(.115,.145,length(p-vec2(0.,.20)));
 float rays=(1.-smoothstep(.018,.047,abs(sin(a*10.))*r))*smoothstep(.28,.33,r)*(1.-smoothstep(.46,.49,r));
 float hills=1.-smoothstep(.012,.038,abs(p.y+.21-.12*cos(p.x*8.)));
 float ridges=pow(.5+.5*cos(a*62.),4.)*coinGauss((r-.735)*85.);
 return .032*ring+.037*sun+.021*rays+.025*hills*(1.-smoothstep(.47,.49,r))+.015*ridges;
}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float r=length(p),t=fract(uTime/max(uDuration,1.));
 float stamped=smoothstep(.19,.40,t)*(1.-smoothstep(.88,1.,t));float aged=smoothstep(.48,.77,t)*(1.-smoothstep(.88,1.,t));
 vec3 c=vec3(.035,.05,.069)*(.82+.18*noise2(p*65.));
 float shadow=1.-smoothstep(.71,.92,length(p-vec2(.055,-.09)));c*=1.-.65*shadow;
 float aa=2./min(uResolution.x,uResolution.y);
 if(r<.77+aa){vec2 q=rot(.13*sin(2.*PI*t))*p;float d=.0025;float h=coinRelief(q);vec3 n=normalize(vec3(stamped*(h-coinRelief(q+vec2(d,0.)))/d,stamped*(h-coinRelief(q+vec2(0.,d)))/d,1.));
 float patina=aged*smoothstep(.31,.60,fb(q*17.))*(.85+.15*noise2(q*90.));vec3 base=mix(vec3(.83,.39,.095),vec3(.025,.34,.25),patina*.98);
 vec3 l=normalize(vec3(-.62,.72,.48));float diffuse=max(0.,dot(n,l));float spec=pow(max(0.,dot(n,normalize(l+vec3(0.,0.,1.)))),24.);
 vec3 metal=base*(.14+1.02*diffuse)+vec3(1.1,.74,.37)*spec*.70*(1.-patina*.85);
 float burnish=.5+.5*cos(r*1600.+noise2(q*72.)*.9);metal*=.88+.08*noise2(q*125.)+.04*mix(.5,burnish,1.-smoothstep(.001,.006,aa));metal*=.68+.32*(1.-smoothstep(.738,.77,r));
 float strike=coinGauss((t-.32)*26.);metal+=strike*.24*coinGauss((q.y-.2)*4.)*vec3(1.,.65,.28);
 c=mix(c,metal,1.-smoothstep(.77-aa,.77+aa,r));}
 color=vec4(tone(c),1.);
}
