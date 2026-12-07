// Blackened cedar with deep cracked charcoal scales, warm embers and grazing light.
float ysHeight(vec2 p){
 vec2 q=p*vec2(8.,2.1);q.x+=.35*sin(q.y*2.3)+.32*noise2(q*1.4);q.y+=.20*sin(q.x*2.1);vec2 cell=floor(q);float first=10.,second=10.;
 for(int j=-1;j<=1;j++)for(int i=-1;i<=1;i++){vec2 k=cell+vec2(i,j);vec2 v=k+vec2(h2(k),h2(k+29.))-q;float d=dot(v,v);if(d<first){second=first;first=d;}else second=min(second,d);}
 float edge=sqrt(second)-sqrt(first);return smoothstep(.015,.15,edge)*(.60+.40*noise2(p*vec2(42.,8.)))+.037*sin(p.x*160.+3.*noise2(p*12.));
}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float e=2./min(uResolution.x,uResolution.y);float h=ysHeight(p),hx=ysHeight(p+vec2(e,0.)),hy=ysHeight(p+vec2(0.,e));
 vec3 n=normalize(vec3((h-hx)*.45,(h-hy)*.45,e));vec3 l=normalize(vec3(.6*cos(uTime*.3),.55,1.));float lit=sat(dot(n,l));
 vec3 base=mix(vec3(.022,.014,.013),vec3(.13,.14,.15),sat(h));vec3 c=base*(.65+lit*2.3)+vec3(.22,.23,.24)*pow(sat(dot(n,normalize(l+vec3(0.,0.,1.)))),17.)*sat(h);
 c+=vec3(.09,.025,.012)*pow(1.-sat(h),6.)*(.4+.6*noise2(p*4.));float band=sin(p.x*57.+3.*noise2(p*vec2(4.,1.2)));c*=.83+.17*band*band;
 c*=.72+.28*exp(-dot(p,p)*.48);color=vec4(clamp(c,0.,1.),1.);
}
