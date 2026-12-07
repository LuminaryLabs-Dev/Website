// Wankel-style rotary cutaway. All three apexes trace the same epitrochoid.
vec2 wkHousing(float a){return .67*vec2(cos(a),sin(a))+.16*vec2(cos(3.*a),sin(3.*a));}
float wkCross(vec2 a,vec2 b){return a.x*b.y-a.y*b.x;}
float wkMask(float d,float aa){return 1.-smoothstep(-aa,aa,d);}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float aa=2./min(uResolution.x,uResolution.y);float bt=uTime*uBpm/60.,t=bt*PI/6.;vec2 cen=.16*vec2(cos(3.*t),sin(3.*t));
 float d=9.;bool inside=false;vec2 prev=wkHousing(0.);int slices=int(mix(48.,64.,uQuality));for(int j=1;j<=64;j++){if(j>slices)break;vec2 v=wkHousing(2.*PI*float(j)/float(slices));d=min(d,seg(p,prev,v));if((prev.y>p.y)!=(v.y>p.y)){float ix=prev.x+(p.y-prev.y)*(v.x-prev.x)/(v.y-prev.y);if(p.x<ix)inside=!inside;}prev=v;}
 float sd=inside?-d:d;vec3 c=mix(vec3(.012,.020,.031),vec3(.065,.087,.105),exp(-dot(p,p)*1.6));
 float grid=min(abs(fract(p.x*10.+.5)-.5),abs(fract(p.y*10.+.5)-.5));c+=vec3(.025,.040,.055)*(1.-smoothstep(.015,.040,grid))*.7;
 c=mix(c,vec3(.30,.21,.10)+.14*exp(-abs(sd-.070)*140.),wkMask(sd-.076,aa));c=mix(c,vec3(.13,.17,.19),wkMask(sd-.047,aa));
 vec3 chamber=vec3(.03,.06,.08);float side=-10.;int region=0;
 for(int i=0;i<3;i++){float a=t+2.*PI*float(i)/3.,b=a+2.*PI/3.;vec2 v=cen+.67*vec2(cos(a),sin(a)),w=cen+.67*vec2(cos(b),sin(b));vec2 e=w-v;float proj=clamp(dot(p-v,e)/dot(e,e),0.,1.);float q=-wkCross(e,p-v)/length(e)-.045*sin(PI*proj);if(q>side){side=q;region=i;}}
 float phase=fract(bt/4.+float(region)/3.);vec3 hue=mix(vec3(.025,.23,.32),vec3(.97,.26,.045),exp(-25.*(phase-.52)*(phase-.52)));chamber=hue*(.14+.32*exp(-d*3.));chamber+=hue*.10*pow(.5+.5*sin(length(p-cen)*36.-bt*3.),5.);c=mix(c,chamber,wkMask(sd,aa));
 float rotor=wkMask(side,aa)*wkMask(sd,aa);float bevel=exp(-abs(side)*85.);vec3 metal=vec3(.14,.22,.25)+vec3(.34,.39,.39)*(.5+.5*sin((p.x+p.y)*5.));metal*=.92+.09*noise2((p-cen)*95.);c=mix(c,metal+vec3(.25,.29,.26)*bevel,rotor);
 c=mix(c,vec3(.83,.62,.29),wkMask(abs(sd)-.008,aa));
 for(int i=0;i<3;i++){float a=t+2.*PI*float(i)/3.;vec2 v=cen+.67*vec2(cos(a),sin(a));float r=length(p-v);c+=vec3(1.,.33,.035)*exp(-r*43.);c=mix(c,vec3(.93,.85,.58),wkMask(r-.016,aa));}
 for(int j=0;j<8;j++){vec2 b=wkHousing(2.*PI*float(j)/8.);vec2 n=normalize(b+vec2(1e-6));float r=length(p-b-n*.055);c=mix(c,vec3(.045,.055,.06),wkMask(r-.023,aa));c=mix(c,vec3(.65,.69,.66),wkMask(r-.013,aa));}
 float hub=length(p-cen);c=mix(c,vec3(.075,.092,.10),wkMask(hub-.148,aa));c=mix(c,vec3(.75,.48,.18),wkMask(hub-.114,aa));c=mix(c,vec3(.13,.18,.20),wkMask(hub-.073,aa));
 float angle=atan(p.y-cen.y,p.x-cen.x+1e-6)-t;float teeth=1.-smoothstep(.15,.28,abs(fract(angle*6./PI)-.5));c+=vec3(.18,.22,.21)*teeth*wkMask(abs(hub-.12)-.012,aa);
 color=vec4(clamp(c,0.,1.),1.);
}
