// Neon Megacity — street-level procedural city.
vec2 cityCell(vec3 p){return floor((p.xz+vec2(3.2,2.5))/vec2(6.4,5.));}
vec3 cityLocal(vec3 p,vec2 cell){return p-vec3(cell.x*6.4,0.,cell.y*5.);}
float cityHeight(vec2 id){return 3.2+6.8*h2(id+19.);}
float cityBuildings(vec3 p){
 vec2 id=cityCell(p);vec3 q=cityLocal(p,id);float h=cityHeight(id);
 float width=1.38+.34*h2(id+8.);
 float b=sdBox(q-vec3(0.,h*.31,0.),vec3(width,h*.31,1.85));
 b=min(b,sdBox(q-vec3(0.,h*.70,0.),vec3(width*.78,h*.30,1.52)));
 b=min(b,sdBox(q-vec3(0.,h+.14,0.),vec3(width*.54,.14,.98)));
 // Lower bound for neighboring cells whose height can differ.
 float bound=min(3.2-abs(q.x)+1.48,2.5-abs(q.z)+.65);
 return min(b,bound);
}
float scene(vec3 p){return min(p.y,cityBuildings(p));}
float stripe(float x,float w,float aa){return 1.-smoothstep(w,w+aa,abs(x));}
vec3 cityPalette(vec2 id){return mix(vec3(.035,.64,1.5),vec3(1.65,.035,.28),smoothstep(.25,.75,h2(id+53.)));}
vec3 facade(vec3 p,vec3 n,vec3 v){
 vec2 id=cityCell(p-n*.012);vec3 q=cityLocal(p,id);float h=cityHeight(id);
 vec3 neon=cityPalette(id);float face=mix(q.x,q.z,step(.5,abs(n.x)));
 vec2 uv=vec2(face*4.2,p.y*3.5);vec2 f=abs(fract(uv)-.5);float aa=.045;
 float window=(1.-smoothstep(.31,.31+aa,f.x))*(1.-smoothstep(.31,.31+aa,f.y));
 float seed=h2(floor(uv)+id*37.);float lit=smoothstep(.27,.45,seed);
 float style=h2(id+87.);float fins=stripe(f.x-.37,.022,.028);
 float dist=max(.1,length(p-vec3(3.2,1.38,uTime*.72)));
 float detail=1.-smoothstep(12.,32.,dist);
 float glass=mix(.21,window*lit,detail)*(1.-step(.65,abs(n.y)))*(1.-.28*step(.55,style)*stripe(f.y-.08,.015,.025));
 float floorBand=stripe(fract(p.y*3.5)-.04,.015,.04);
 float corner=stripe(abs(face)-1.31,.018,.025)*(1.-step(.65,abs(n.y)));
 float roof=stripe(p.y-h*.62,.035,.025)+stripe(p.y-h,.04,.025);
 vec3 base=vec3(.014,.021,.037)*( .6+.45*abs(n.x)+.25*max(n.y,0.));
 vec3 emit=mix(neon,vec3(.9,.52,.19),smoothstep(.75,.98,seed)*.7);
 float signPanel=(1.-smoothstep(.24,.26,abs(face+.55)))*(1.-smoothstep(.45,.47,abs(p.y-1.3)))*step(.55,h2(id+72.));
 float glyph=step(.43,fract((p.y+face*.08)*13.))*step(.18,fract(face*16.));
 float shop=(1.-smoothstep(.62,.67,p.y))*stripe(face,.78,.035)*step(.45,h2(id+9.));
 float mullion=fins*(1.-step(.65,abs(n.y)))*.018;
 float upper=smoothstep(.2,1.,p.y/h);float rim=pow(1.-sat(dot(n,v)),3.);
 return base*(.9+.7*upper)+mullion+glass*emit*(.12+.65*seed)+floorBand*.014+neon*(corner*.9+roof*1.5+signPanel*(.28+glyph*2.)+shop*.15+rim*.025);
}
vec3 citySky(vec3 r){float horizon=exp(-max(r.y,0.)*5.);float glow=pow(sat(dot(r,normalize(vec3(.08,.10,1.)))),18.);return mix(vec3(.002,.004,.016),vec3(.035,.025,.085),horizon)+glow*vec3(.13,.035,.15);}
vec3 surfaceColor(vec3 p,vec3 n,vec3 v){
 if(p.y>.07 || n.y<.65)return facade(p,n,v);
 float x=abs(mod(p.x+3.2,6.4)-3.2),edge=stripe(x-2.04,.016,.018),center=stripe(x-3.2,.018,.015);
 float dash=1.-smoothstep(.32,.35,abs(fract(p.z*.42)-.5));
 float asphalt=noise2(vec2(p.x*40.,p.z*35.));float wet=.55+.45*noise2(p.xz*vec2(5.,.7));
 vec3 c=vec3(.008,.012,.022)*(.75+.5*asphalt)+edge*vec3(.04,.45,.65)+center*dash*vec3(.7,.32,.06);
 vec3 r=reflect(-v,vec3(0.,1.,0.));
 // Stable planar reflection, attenuated by wetness; no random per-pixel ray jitter.
 r=normalize(r+vec3(.008*sin(p.z*6.)*sin(p.x*9.),0.,0.));
 vec3 origin=vec3(p.x,.10,p.z);float t=.1;vec3 reflected=citySky(r);
 for(int i=0;i<32;i++){if(i>=int(mix(18.,32.,uQuality)))break;vec3 rp=origin+r*t;float d=cityBuildings(rp);if(d<.012*(1.+t*.05)&&rp.y>.13){vec3 rn=normScene(rp);reflected=mix(facade(rp,rn,-r),citySky(r),1.-exp(-t*.085));break;}t+=max(.04,d*.8);if(t>17.)break;}
 float f=.12+.68*pow(1.-sat(v.y),3.);
 float curb=exp(-10.*abs(x-2.02));
 // Sequential embedded road lights follow the direction of travel.
 float pulse=exp(-14.*abs(fract((p.z-uTime*3.)*.125)-.5));
 float marker=stripe(x-2.05,.045,.025)*pulse;
 float zebra=step(.46,fract(p.z*2.4))*stripe(fract(p.z*.2)-.5,.07,.01)*smoothstep(2.05,2.15,x);
 return c+reflected*wet*f+vec3(.06,.32,.65)*(curb*.35+marker*1.8)+zebra*.055;
}
vec3 cityTrace(vec3 ro,vec3 rd,vec3 bg){
 float t=0.;vec3 glow=vec3(0.);
 float ground=rd.y<-.0001?-ro.y/rd.y:1e5;
 float limit=min(40.,ground);
 for(int i=0;i<96;i++){
  if(i>=int(mix(48.,96.,uQuality)))break;
  vec3 p=ro+rd*t;float d=cityBuildings(p);
  if(d<.0025*(1.+t*.07)){
   vec3 n=normScene(p);vec3 surf=surfaceColor(p,n,-rd);
   float fog=1.-exp(-t*.047);
   return mix(surf,bg,fog)+glow;
  }
  float ds=max(.003,d*.78);
  // A modest integrated colored airlight concentrated near the horizon.
  glow+=vec3(.034,.011,.051)*exp(-t*.1)*exp(-max(p.y,0.)*.45)*min(ds,1.)*.035;
  t+=ds;if(t>=limit)break;
 }
 if(ground<=40. && t>=ground){vec3 p=ro+rd*ground;return mix(surfaceColor(p,vec3(0,1,0),-rd),bg,1.-exp(-ground*.047))+glow;}
 return bg+glow;
}
void mainImage(out vec4 color,in vec2 px){
 float z=uTime*.72;vec3 ro=vec3(3.2+.12*sin(z*.25),1.38+.09*sin(z*.32),z);
 vec2 uv=(2.*px-uResolution)/max(1.,uResolution.y);float focal=1.45+max(0.,uResolution.x/uResolution.y-1.8)*.25;
 vec3 rd=camera(ro,ro+vec3(.19*sin(z*.12),.38,4.),uv,focal);
 vec3 bg=citySky(rd);vec3 c=cityTrace(ro,rd,bg);c*=1.-.15*sat(dot(uv,uv)*.25);
 color=vec4(tone(c),1.);
}
