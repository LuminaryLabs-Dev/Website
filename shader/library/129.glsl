// Burnished chestnut leather with irregular pebbled grain and waxed saddle stitching.
float pebbleHeight(vec2 p,out float variation){
 vec2 cell=floor(p),f=fract(p),nearId=vec2(0.);
 float first=10.,second=10.;
 for(int j=-1;j<=1;j++)for(int i=-1;i<=1;i++){
  vec2 g=vec2(float(i),float(j)),id=cell+g;
  vec2 random=vec2(h2(id+vec2(13.1,2.7)),h2(id+vec2(4.2,19.3)));
  float cellScale=mix(.86,1.16,random.x*.62+random.y*.38);
  vec2 jitter=(random-.5)*.74;
  vec2 v=g+.5+jitter-f;
  float d=dot(v,v)/(cellScale*cellScale);
  if(d<first){second=first;first=d;nearId=id;}else second=min(second,d);
 }
 variation=h2(nearId+vec2(23.7,9.2));
 float radius=sqrt(first)*mix(.90,1.14,variation);
 float edge=smoothstep(.007,.17,second-first);
 float dome=1.-smoothstep(.19,.70,radius);
 float shoulder=1.-smoothstep(.60,.92,radius);
 return pow(max(dome,0.),1.22)*edge*(.85+.23*variation)+shoulder*.018*edge;
}
float stitchDistance(vec2 p,float row,float phase,float slant){
 float cycle=fract(p.y*12.5+phase)-.5;
 vec2 local=vec2(p.x-row-slant*cycle,cycle*.08);
 return seg(local,vec2(-.008,-.022),vec2(.008,.022));
}
float stitchHole(vec2 p,float row,float phase){
 float cycle=fract(p.y*12.5+phase)-.5;
 float endpoint=abs(abs(cycle)-.275);
 float d=length(vec2(p.x-row,endpoint*.08));
 return 1.-smoothstep(.0025,.006,d);
}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);
 float macro=noise2(p*1.45+vec2(2.3,5.7));
 vec2 warp=vec2(noise2(p*2.05+vec2(1.7,4.2)),noise2(p*2.05+vec2(7.1,13.4)))-.5;
 vec2 q=p*19.3+warp*1.72;
 float cellTone;
 float pebble=pebbleHeight(q,cellTone);
 float mid=noise2(p*6.8+warp*1.35);
 float fiber=noise2(vec2(p.x*116.+warp.x*5.2,p.y*18.+warp.y*1.5)+vec2(macro*2.8,7.4));
 float pore=noise2(vec2(p.x*142.+mid*1.8,p.y*28.+warp.y*2.4)+vec2(4.1,11.7));
 float fiberRidge=1.-abs(fiber*2.-1.);
 float seamX=-.105+.094*sin(p.y*.82+.2)+.020*sin(p.y*2.85+.7);
 float seam=p.x-seamX,across=abs(seam);
 float groove=exp(-across*across*2180.);
 float innerWelt=exp(-pow((across-.027)*31.,2.));
 float welt=exp(-pow((across-.052)*24.,2.));
 float outerFold=exp(-pow((across-.082)*22.,2.));
 float edgeBurnish=exp(-pow((across-.111)*12.,2.));
 float left=stitchDistance(vec2(seam,p.y),-.055,0.,.014);
 float right=stitchDistance(vec2(seam,p.y),.055,.5,-.014);
 float threadDist=min(left,right);
 float holes=max(stitchHole(vec2(seam,p.y),-.055,0.),stitchHole(vec2(seam,p.y),.055,.5));
 float threadBody=exp(-threadDist*threadDist*22000.);
 float height=pebble*.094+(macro-.5)*.024+(mid-.5)*.008+(fiberRidge-.40)*.0032+(pore-.5)*.0013;
 height+=innerWelt*.020+welt*.045+outerFold*.010+edgeBurnish*.004-groove*.044;
 height+=threadBody*.014-holes*.012;
 float bumpScale=min(uResolution.x,uResolution.y)*.174;
 vec3 n=normalize(vec3(-dFdx(height)*bumpScale,-dFdy(height)*bumpScale,1.));
 float patina=sat(macro*.42+mid*.25+cellTone*.15+fiber*.11+pore*.07);
 vec3 base=mix(vec3(.028,.007,.003),vec3(.282,.087,.030),smoothstep(.10,.89,patina));
 base*=.89+.18*cellTone+.13*pebble+.055*fiber;
 base*=mix(.92,1.07,mid);
 base*=.99-.025*(1.-pore);
 float rough=clamp(.54-.14*pebble+.05*(1.-fiber)+.025*(1.-pore),.35,.79);
 vec3 viewDir=vec3(0.,0.,1.);
 float orbit=6.28318530718*uTime/24.;
 vec3 key=normalize(vec3(.82*cos(orbit),.33+.13*sin(orbit*.5),.60+.21*sin(orbit)));
 vec3 fill=normalize(vec3(-.82,-.24,.68));
 vec3 rim=normalize(vec3(-.18,.48,.86));
 vec3 light=brdf(base,0.,rough,n,viewDir,key,vec3(4.25,3.02,2.18));
 light+=brdf(base,0.,rough,n,viewDir,fill,vec3(.90,1.02,1.18));
 light+=brdf(base,0.,rough,n,viewDir,rim,vec3(.36,.23,.14));
 float clearcoat=pow(max(dot(reflect(-key,n),viewDir),0.),42.)*(.055+.045*(1.-rough));
 light+=vec3(.46,.245,.115)*clearcoat+base*.15;
 float grazing=pow(1.-sat(n.z),4.);
 light+=base*grazing*.042;
 vec3 c=tone(light);
 c*=1.-.41*groove;
 c+=vec3(.067,.025,.008)*innerWelt+vec3(.108,.041,.014)*welt+vec3(.038,.014,.005)*outerFold;
 c*=1.-.065*edgeBurnish;
 float threadShadow=1.-smoothstep(.0055,.014,threadDist);
 float thread=1.-smoothstep(.0032,.0064,threadDist);
 float threadGlint=1.-smoothstep(.0012,.0031,threadDist);
 c=mix(c,c*.20,holes*.49);
 c=mix(c,c*.39,threadShadow*.58);
 c=mix(c,vec3(.56,.275,.108),thread*.90);
 c=mix(c,vec3(.94,.70,.43),threadGlint*.50);
 float vignette=1.-.12*smoothstep(1.0,2.15,length(p*vec2(.72,.92)));
 c*=vignette;
 color=vec4(c,1.);
}
