// Catoptric Pavilion — a polished mirror rotunda with an open oculus and radial inlay.
vec3 cpFloor(vec2 p,float t,float aa){
 float r=length(p),a=atan(p.y,p.x+.00001);
 float phase=12.*a+4.15*r-t*.58+.14*sin(2.*a-r*.62);
 float sweep=.5+.5*cos(phase);
 float sector=fract((a/6.2831853+1.)*12.);
 float radial=fract(r*1.46);
 float ringAA=max(aa*(.8+.25*r),.001);
 float ring=1.-smoothstep(ringAA*.65,ringAA*1.8,abs(radial-.5));
 float sa=max(aa*.55,.001);
 float spoke=1.-smoothstep(sa*.75,sa*2.,abs(sector-.5));
 float pat=smoothstep(.25,.78,sweep);
 vec3 teal=mix(vec3(.014,.045,.064),vec3(.035,.15,.17),pat);
 vec3 bronze=mix(vec3(.20,.078,.034),vec3(.76,.39,.13),pat);
 vec3 c=mix(teal,bronze,.50+.23*cos(a*2.+r*.92-t*.075));
 c=mix(c,vec3(.83,.67,.42),ring*.58);
 c=mix(c,vec3(.42,.63,.64),spoke*.22);
 float outer=1.-smoothstep(.012,.030,abs(r-2.72));
 c=mix(c,vec3(.94,.74,.43),outer*.86);
 float inner=1.-smoothstep(.010,.028,abs(r-.78));
 c=mix(c,vec3(.32,.51,.53),inner*.42);
 float glimmer=pow(max(0.,cos(a-t*.045)),22.)*exp(-r*.15);
 c+=vec3(.12,.15,.15)*glimmer;
 float edge=1.-smoothstep(5.8,8.2,r);
 c=mix(vec3(.018,.037,.052),c,edge);
 return c;
}
float cpCylinder(vec3 ro,vec3 rd,vec2 center,float radius,float y0,float y1,out vec3 hp,out vec3 hn){
 vec2 q=ro.xz-center;float A=dot(rd.xz,rd.xz),B=dot(q,rd.xz),C=dot(q,q)-radius*radius;
 float disc=B*B-A*C;if(A<.00001||disc<0.)return 1e6;
 float s=sqrt(max(disc,0.));float t0=(-B-s)/A,t1=(-B+s)/A;float d=t0>0.?t0:t1;
 if(d<=0.)return 1e6;hp=ro+rd*d;if(hp.y<y0||hp.y>y1)return 1e6;
 hn=normalize(vec3(hp.x-center.x,0.,hp.z-center.y));return d;
}
float cpColumns(vec3 ro,vec3 rd,out vec3 hp,out vec3 hn,out float which){
 float best=1e6;hp=vec3(0);hn=vec3(0,1,0);which=0.;
 for(int i=0;i<8;i++){
  float a=6.2831853*(float(i)+.5)/8.;vec2 center=1.38*vec2(cos(a),sin(a));vec3 p,n;
  float d=cpCylinder(ro,rd,center,.026,.12,1.98,p,n);
  if(d<best){best=d;hp=p;hn=n;which=float(i);}
 }
 return best;
}
vec3 cpSky(vec3 rd){
 float h=sat(rd.y*.5+.5);
 vec3 c=mix(vec3(.014,.027,.050),vec3(.20,.32,.42),pow(h,.88));
 float sun=pow(sat(dot(rd,normalize(vec3(-.42,.58,.68)))),58.);
 c+=vec3(1.0,.70,.43)*sun*1.25;
 c+=vec3(.075,.15,.19)*exp(-abs(rd.y)*7.5);
 return c;
}
vec3 cpRoof(vec3 p,vec3 n,vec3 v,float t,float aa){
 float r=length(p.xz),a=atan(p.z,p.x);
 float panelU=(a+3.14159265)/6.2831853*16.;
 float panelEdge=min(fract(panelU),1.-fract(panelU));
 float panelAA=max(aa*4.,.001);
 float seam=1.-smoothstep(panelAA*.65,panelAA*2.1,panelEdge);
 float panelId=floor(panelU),alternate=mod(panelId,2.);
 float radial=fract((r-1.00)*5.2);
 float groove=1.-smoothstep(.014,.035,abs(radial-.5));
 float sweep=.5+.5*cos(a*8.-t*.18);
 vec3 base=mix(vec3(.20,.30,.33),vec3(.48,.32,.16),.24+.16*sweep+.08*alternate);
 vec3 c=studio(base,.74,.25,n,v);
 c=mix(c,vec3(.98,.79,.48),seam*.76);
 c=mix(c,vec3(.39,.64,.66),groove*.32);
 float glint=pow(max(0.,cos(a-t*.16)),24.);
 c+=vec3(.12,.17,.18)*glint*.18;
 return c;
}
vec3 cpColumn(vec3 p,vec3 n,vec3 v,float t){
 float y=p.y,a=atan(p.z,p.x);
 float flute=.5+.5*cos(a*12.);
 float baseBand=max(1.-smoothstep(.016,.038,abs(y-.16)),1.-smoothstep(.016,.038,abs(y-1.96)));
 float collar=max(1.-smoothstep(.010,.024,abs(y-.25)),1.-smoothstep(.010,.024,abs(y-1.87)));
 vec3 base=mix(vec3(.39,.27,.14),vec3(.70,.49,.25),.28+.22*flute);
 vec3 c=studio(base,.72,.22,n,v);
 c=mix(c,vec3(.98,.80,.49),baseBand*.86);
 c=mix(c,vec3(.43,.68,.70),collar*.38);
 return c;
}
vec3 cpEnvironment(vec3 ro,vec3 rd,float t,float aa){
 vec3 c=cpSky(rd);float best=1e6;
 if(rd.y<-.001){float d=-ro.y/rd.y;if(d>0.&&d<best){vec3 p=ro+rd*d;c=cpFloor(p.xz,t,aa);best=d;}}
 if(rd.y>.001){float d=(2.00-ro.y)/rd.y;vec3 p=ro+rd*d;float r=length(p.xz);if(d>0.&&d<best&&r>1.00&&r<1.90){c=cpRoof(p,vec3(0,-1,0),-rd,t,aa);best=d;}}
 vec3 hp,hn;float which;float d=cpColumns(ro,rd,hp,hn,which);if(d<best)c=cpColumn(hp,hn,-rd,t);
 return c;
}
vec3 cpMirror(vec3 p,vec3 n,vec3 rd,float t,float aa){
 float a=atan(p.z,p.x);
 float panelU=(a+3.14159265)/6.2831853*16.;
 float panelId=floor(panelU);
 float panelEdge=min(fract(panelU),1.-fract(panelU));
 float seamAA=max(aa*3.8,.001);
 float seam=1.-smoothstep(seamAA*.65,seamAA*2.0,panelEdge);
 float panelAngle=-3.14159265+(panelId+.5)*6.2831853/16.;
 vec3 facetNormal=normalize(vec3(cos(panelAngle),0.,sin(panelAngle)));
 vec3 reflectionNormal=normalize(mix(n,facetNormal,.22));
 vec3 reflected=reflect(rd,reflectionNormal);
 vec3 env=cpEnvironment(p+reflectionNormal*.003,reflected,t,aa);
 float ndv=sat(dot(-rd,reflectionNormal));float edge=pow(1.-ndv,5.);
 float alternate=mod(panelId,2.);
 float joint=max(1.-smoothstep(.010,.027,abs(p.y-.22)),1.-smoothstep(.010,.027,abs(p.y-1.51)));
 float spec=pow(sat(dot(reflected,normalize(vec3(-.62,.22,.75)))),84.);
 float movingGlint=pow(max(0.,cos(a-t*.24)),28.);
 vec3 tint=mix(vec3(.91,.99,1.04),vec3(1.02,.86,.68),alternate*.20);
 vec3 c=env*tint;
 c=mix(c,vec3(.84,.67,.42),seam*.58);
 c=mix(c,vec3(.98,.81,.52),joint*.88);
 c+=vec3(1.0,.80,.52)*(spec*.20+movingGlint*.13);
 c=mix(c,vec3(.68,.83,.85),edge*.13);
 return c;
}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float t=uTime;float aa=2.0/max(1.0,min(uResolution.x,uResolution.y));
 vec3 ro=vec3(0.,2.35,4.65),target=vec3(0.,.65,0.);
 vec3 f=normalize(target-ro),r=normalize(cross(f,vec3(0,1,0))),u=cross(r,f);
 vec3 rd=normalize(f*2.50+r*p.x+u*p.y);
 vec3 c=cpSky(rd);float best=1e6;
 if(rd.y<-.001){float d=-ro.y/rd.y;if(d>0.){best=d;vec3 h=ro+rd*d;c=cpFloor(h.xz,t,aa);}}
 vec3 cp,cn;float ci;float dc=cpColumns(ro,rd,cp,cn,ci);
 if(dc<best){best=dc;c=cpColumn(cp,cn,-rd,t);}
 if(rd.y<-.001){float d=(2.00-ro.y)/rd.y;vec3 h=ro+rd*d;float rr=length(h.xz);if(d>0.&&d<best&&rr>1.00&&rr<1.90){best=d;c=cpRoof(h,vec3(0,1,0),-rd,t,aa);}}
 vec3 mh,mn;float dm=cpCylinder(ro,rd,vec2(0),.52,.20,1.52,mh,mn);
 if(dm<best){best=dm;c=cpMirror(mh,mn,rd,t,aa);}
 if(rd.y<-.001){float d=(1.55-ro.y)/rd.y;vec3 h=ro+rd*d;float rr=length(h.xz);if(d>0.&&d<best&&rr<.52){best=d;float rim=1.-smoothstep(.010,.028,abs(rr-.47));float inner=1.-smoothstep(.12,.34,rr);vec3 cap=mix(vec3(.11,.18,.21),vec3(.90,.71,.43),rim*.82);c=mix(cap,vec3(.025,.075,.09),inner*.72);}}
 vec3 rh,rn;float dOuter=cpCylinder(ro,rd,vec2(0),1.90,1.94,2.08,rh,rn);
 if(dOuter<best){best=dOuter;c=cpColumn(rh,rn,-rd,t)*.86+vec3(.04,.06,.06);}
 vec3 ih,inorm;float dInner=cpCylinder(ro,rd,vec2(0),1.00,1.94,2.08,ih,inorm);
 if(dInner<best){best=dInner;c=cpColumn(ih,-inorm,-rd,t)*.90+vec3(.03,.05,.05);}
 vec3 bh,bn;float db=cpCylinder(ro,rd,vec2(0),.66,.025,.20,bh,bn);
 if(db<best){best=db;c=cpColumn(bh,bn,-rd,t)*.82+vec3(.035,.055,.06);}
 float haze=1.-exp(-best*.010);c=mix(c,cpSky(rd),haze*.13);
 float vignette=1.-.22*smoothstep(.70,2.15,length(p));
 c*=vignette;c=clamp(c,0.,1.);color=vec4(c,1.);
}
