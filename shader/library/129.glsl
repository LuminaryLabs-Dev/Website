// Burnished chestnut leather with soft pebbled grain and a raised hand-sewn saddle seam.
float pebbleHeight(vec2 p,out float variation){
 vec2 cell=floor(p),f=fract(p),nearId=vec2(0.);
 float first=10.,second=10.;
 for(int j=-1;j<=1;j++)for(int i=-1;i<=1;i++){
  vec2 g=vec2(float(i),float(j)),id=cell+g;
  vec2 jitter=(vec2(h2(id+vec2(13.1,2.7)),h2(id+vec2(4.2,19.3)))-.5)*.66;
  vec2 v=g+.5+jitter-f;
  float d=dot(v,v);
  if(d<first){second=first;first=d;nearId=id;}else second=min(second,d);
 }
 variation=h2(nearId+vec2(23.7,9.2));
 float radius=sqrt(first)*mix(.90,1.12,variation);
 float edge=smoothstep(.004,.13,second-first);
 float dome=1.-smoothstep(.17,.63,radius);
 return pow(max(dome,0.),1.30)*edge*(.88+.20*variation);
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
 float macro=noise2(p*1.55);
 vec2 warp=vec2(noise2(p*2.05+vec2(1.7,4.2)),noise2(p*2.05+vec2(7.1,13.4)))-.5;
 vec2 q=p*22.+warp*1.52;
 float cellTone;
 float pebble=pebbleHeight(q,cellTone);
 float mid=noise2(p*8.7+warp*1.25);
 float fiber=noise2(vec2(p.x*124.,p.y*17.)+vec2(macro*2.6,7.4));
 float seamX=.015+.092*sin(p.y*.82+.2)+.021*sin(p.y*2.85+.7);
 float seam=p.x-seamX,across=abs(seam);
 float groove=exp(-across*across*1750.);
 float welt=exp(-pow((across-.047)*24.,2.));
 float outerFold=exp(-pow((across-.074)*25.,2.));
 float height=pebble*.106+(macro-.5)*.030+(mid-.5)*.009+(fiber-.5)*.0025;
 height+=welt*.055+outerFold*.012-groove*.047;
 float bumpScale=min(uResolution.x,uResolution.y)*.165;
 vec3 n=normalize(vec3(-dFdx(height)*bumpScale,-dFdy(height)*bumpScale,1.));
 float patina=sat(macro*.52+mid*.27+cellTone*.12+fiber*.09);
 vec3 base=mix(vec3(.040,.011,.005),vec3(.305,.112,.042),smoothstep(.13,.86,patina));
 base*=.89+.17*cellTone+.13*pebble+.08*fiber;
 base*=mix(.91,1.08,mid);
 float fiberLine=pow(1.-abs(fiber*2.-1.),5.);
 base*=1.-fiberLine*.035;
 float rough=clamp(.46+.13*(1.-pebble)+.06*(1.-fiber),.40,.76);
 vec3 viewDir=vec3(0.,0.,1.);
 float orbit=uTime*.32;
 vec3 key=normalize(vec3(.82*cos(orbit),.32+.18*sin(orbit*.72),.62+.26*sin(orbit)));
 vec3 fill=normalize(vec3(-.82,-.24,.68));
 vec3 light=brdf(base,0.,rough,n,viewDir,key,vec3(5.35,3.9,2.7));
 light+=brdf(base,0.,rough,n,viewDir,fill,vec3(1.18,1.34,1.62));
 float sheen=pow(max(dot(reflect(-key,n),viewDir),0.),20.)*(.10+.08*(1.-rough));
 light+=vec3(.42,.22,.105)*sheen+base*.17;
 vec3 c=tone(light);
 c*=1.-.32*groove;
 c+=vec3(.115,.045,.017)*welt+vec3(.045,.018,.007)*outerFold;
 float left=stitchDistance(vec2(seam,p.y),-.055,0.,.014);
 float right=stitchDistance(vec2(seam,p.y),.055,.5,-.014);
 float threadDist=min(left,right);
 float holes=max(stitchHole(vec2(seam,p.y),-.055,0.),stitchHole(vec2(seam,p.y),.055,.5));
 float threadShadow=1.-smoothstep(.005,.014,threadDist);
 float thread=1.-smoothstep(.003,.0062,threadDist);
 float threadGlint=1.-smoothstep(.0012,.0031,threadDist);
 c=mix(c,c*.36,holes*.34);
 c=mix(c,c*.40,threadShadow*.56);
 c=mix(c,vec3(.70,.385,.16),thread);
 c=mix(c,vec3(1.,.80,.52),threadGlint*.38);
 color=vec4(c,1.);
}
