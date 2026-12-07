// Analytic cave field. Water is an explicit horizontal intersection, with a reflected cave ray.
float kgField(vec3 p){
 float roof=1.85+.39*sin(p.z*.71)+.23*cos(p.x*2.3);float wall=2.30+.58*sin(p.z*.63)+.22*sin(p.y*2.8+p.z)-.18*max(p.y,0.);
 float stal=pow(.5+.5*sin(p.x*3.6+sin(p.z*2.7)),5.)*pow(.5+.5*cos(p.z*3.1),4.)*1.40;
 float floorY=-1.23+.14*sin(p.z*1.5)*cos(p.x*1.6);
 float strata=.07*sin(p.x*2.1+p.y*2.6+p.z*.6)+.04*sin(p.x*3.1+p.z*2.2);
 return min(min(roof-p.y-stal,p.y-floorY),wall-abs(p.x))+strata;
}
vec3 kgNormal(vec3 p){vec2 e=vec2(.009,0.);return normalize(vec3(kgField(p+e.xyy)-kgField(p-e.xyy),kgField(p+e.yxy)-kgField(p-e.yxy),kgField(p+e.yyx)-kgField(p-e.yyx)));}
float kgMarch(vec3 ro,vec3 rd,float limit,int steps){float d=0.;for(int i=0;i<88;i++){if(i>=steps)break;float s=kgField(ro+rd*d);if(s<.024)return d;d+=max(.022,s*.40);if(d>limit)break;}return -1.;}
vec3 kgRock(vec3 p,vec3 n,vec3 ro,float d){
 float mineral=fb(p.xz*2.+p.y*.71);float band=.5+.5*sin(p.y*19.+p.z*1.5+mineral*6.);float micro=noise3(p*20.);vec3 rock=mix(vec3(.085,.043,.019),vec3(.70,.46,.22),mineral*.55+band*.32+micro*.13);
 vec3 l=normalize(ro+vec3(-1.,.8,2.)-p);float light=max(0.,dot(n,l));float rim=max(0.,dot(n,normalize(vec3(.4,.15,-1.))));float att=1./(1.+d*d*.055);
 return rock*(.016+light*att*1.85)+vec3(.028,.11,.15)*rim*(1.-att*.7);
}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 q=uvp(pixel);vec3 ro=vec3(.27*sin(uTime*.16),.10,uTime*.22);vec3 rd=normalize(vec3(q.x,q.y-.055,1.45));int steps=int(mix(62.,80.,uQuality));
 float water=rd.y<-.001?(-.98-ro.y)/rd.y:100.;float d=kgMarch(ro,rd,min(water,20.),steps);vec3 fog=vec3(.005,.038,.051),c=fog;
 if(d>=0.){vec3 p=ro+rd*d;c=kgRock(p,kgNormal(p),ro,d);c=mix(c,fog,1.-exp(-d*.115));}
 else if(water<20.){vec3 p=ro+rd*water;float wave=.018*sin(p.z*12.+uTime*.9),wave2=.013*sin(p.x*14.-uTime*.75);vec3 n=normalize(vec3(wave,1.,wave2));vec3 rr=reflect(rd,n);rr.y=max(rr.y,.035);rr=normalize(rr);float hit=kgMarch(p+vec3(0.,.06,0.),rr,15.,int(mix(30.,42.,uQuality)));vec3 rc=fog;if(hit>=0.){vec3 rp=p+vec3(0.,.06,0.)+rr*hit;rc=kgRock(rp,kgNormal(rp),ro,water+hit);}
 float fr=.12+.88*pow(1.-sat(dot(-rd,n)),5.);float caustic=pow(.5+.5*sin(p.x*12.+sin(p.z*8.+uTime)),7.)*pow(.5+.5*sin(p.z*10.+uTime*.6),4.);
 c=mix(vec3(.005,.09,.085)+vec3(.018,.14,.12)*caustic,rc,fr);c=mix(c,fog,1.-exp(-water*.12));}
 color=vec4(tone(c),1.);
}
