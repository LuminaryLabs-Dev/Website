float tower(vec2 p,float x,float h){p.x-=x;float y=(p.y+.52)/h;float w=.105+.10*pow(abs(y-.54),1.7);return max(abs(p.x)-w,max(-y,y-1.)*.25);}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float t=uTime*.16;float aa=2./min(uResolution.x,uResolution.y);
 vec3 c=mix(vec3(.23,.29,.37),vec3(.97,.63,.34),exp(-max(p.y+.15,0.)*2.8));
 c+=vec3(.28,.16,.05)*exp(-length(p-vec2(.42,.24))*4.);
 float hill=-.40+.045*sin(p.x*7.)+.025*sin(p.x*16.);c=mix(c,vec3(.17,.21,.25),1.-smoothstep(hill-aa,hill+aa,p.y));
 float sun=1.-smoothstep(.073-aa,.073+aa,length(p-vec2(.69,.19)));c=mix(c,vec3(1.,.91,.69),sun*.84);float tr=1.;vec3 vapor=vec3(0.);
 for(int k=0;k<10;k++){float z=(float(k)+.5)/10.;float den=0.;for(int j=0;j<3;j++){float x=(float(j)-1.)*.39;float h=.58+.08*sin(float(j)*2.);float y=p.y+.52-h;float w=.07+.25*max(y,0.);vec2 q=vec2((p.x-x-.26*y-.045*sin(y*8.-t))/max(w,.04),(z-.5)*2.2);float envelope=exp(-dot(q,q)*2.)*smoothstep(-.02,.05,y)*exp(-max(y,0.)*1.4);if(envelope>.014) den+=envelope*max(0.,noise3(vec3(p*12.+vec2(-t,-t*2.),z*5.+float(j)*9.))-.24);}
 float op=1.-exp(-den*1.35);vapor+=tr*op*mix(vec3(.32,.38,.48),vec3(1.,.86,.68),z);tr*=1.-op;}
 c=c*tr+vapor;
 for(int j=0;j<3;j++){float x=(float(j)-1.)*.39;float h=.58+.08*sin(float(j)*2.);float d=tower(p,x,h);float y=(p.y+.52)/h;float stripe=pow(max(0.,1.-abs((p.x-x)/.14)),.55);vec3 m=mix(vec3(.15,.18,.21),vec3(.39,.34,.29),stripe)*(.9+.1*sin(y*65.));c=mix(c,m,1.-smoothstep(-aa,aa,d));}
 float y=p.y+.54;vec3 water=vec3(.12,.16,.20)+vec3(.16,.09,.03)*exp(-abs(p.x-.42)*2.)*(.5+.5*sin(p.y*170.+p.x*15.+t));float grid=step(.65,noise2(vec2(p.x*32.,floor(p.y*60.))));water+=.035*grid;for(int j=0;j<3;j++){float x=(float(j)-1.)*.39;float h=.58+.08*sin(float(j)*2.);vec2 rp=vec2(p.x+.019*sin(p.y*95.+t),-.54-y);float d=tower(rp,x,h);water=mix(water,vec3(.09,.12,.16),(1.-smoothstep(-aa,aa,d))*.48*exp(y*5.));}c=mix(c,water,1.-smoothstep(-aa,aa,y));color=vec4(clamp(c,0.,1.),1.);
}
