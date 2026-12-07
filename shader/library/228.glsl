float mgCross(vec3 q){vec3 a=abs(q);return min(max(a.x,a.y),min(max(a.y,a.z),max(a.x,a.z)));}
float mg(vec3 p){float d=sdBox(p,vec3(.72));float scale=1.;for(int i=0;i<3;i++){vec3 q=mod(p*scale/.72+1.,2.)-1.;float holes=(.333333-mgCross(q))*.72/scale;d=max(d,holes);scale*=3.;}return d;}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);vec3 ro=vec3(2.35,1.65,2.65);ro.xz=rot(.21*sin(uTime*.35))*ro.xz;
 vec3 f=normalize(-ro),rt=normalize(cross(f,vec3(0,1,0))),up=cross(rt,f),rd=normalize(f*2.7+rt*p.x+up*p.y);
 float t=0.;bool hit=false;for(int i=0;i<80;i++){vec3 x=ro+rd*t;float d=mg(x);if(d<.0015){hit=true;break;}t+=max(.001,d*.85);if(t>7.)break;}
 vec3 c=vec3(.012,.020,.035)+vec3(.035,.08,.12)*exp(-dot(p,p)*.7);
 if(hit){vec3 x=ro+rd*t;vec2 e=vec2(.002,0);vec3 n=normalize(vec3(mg(x+e.xyy)-mg(x-e.xyy),mg(x+e.yxy)-mg(x-e.yxy),mg(x+e.yyx)-mg(x-e.yyx))+vec3(1e-7));vec3 l=normalize(vec3(-.4,.9,.7));float occ=1.;for(int j=1;j<=4;j++){float h=.035*float(j);occ-=max(0.,h-mg(x+n*h))*.9;}vec3 base=mix(vec3(.065,.33,.42),vec3(1.10,.66,.25),sat(x.y*.65+.5));float diff=sat(dot(n,l));float sh=1.;float st=.015;for(int j=0;j<18;j++){float sd=mg(x+n*.003+l*st);sh=min(sh,9.*sd/max(.01,st));st+=max(.004,sd*.85);if(st>1.7||sh<.02)break;}c=base*(.12+.88*diff*sat(sh))*clamp(occ,.25,1.);c+=vec3(.22,.33,.42)*pow(sat(dot(reflect(rd,n),l)),18.);}
 color=vec4(tone(c),1.);
}
