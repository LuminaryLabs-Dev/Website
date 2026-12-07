// Cubic Bezier ribbons; polynomial form and bounded Newton refinement.
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);vec3 c=vec3(.014,.022,.04)+vec3(.02,.05,.07)*exp(-dot(p,p));float tm=uTime*.27;
 if(abs(p.x)>1.13||abs(p.y)>1.13){color=vec4(c,1.);return;}
 int count=uQuality>.5?12:9;
 for(int j=0;j<12;j++){
  if(j>=count)break;float k=float(j)/float(count-1);
  vec2 a=vec2(-.86,-.72+k*.36),b=vec2(-.2+.36*sin(tm+k*3.),.95),cc=vec2(.4+.22*cos(tm+k*4.),-.88),d=vec2(.85,.25+k*.45);
  vec2 A=d-a+3.*(b-cc),B=3.*(a-2.*b+cc),C=3.*(b-a);
  float s=sat((p.x-a.x)/(d.x-a.x));
  for(int i=0;i<4;i++){float x=((A.x*s+B.x)*s+C.x)*s+a.x;float dx=(3.*A.x*s+2.*B.x)*s+C.x;s=sat(s-(x-p.x)/max(dx,.05));}
  for(int i=0;i<2;i++){vec2 v=((A*s+B)*s+C)*s+a;vec2 dv=(3.*A*s+2.*B)*s+C;s=sat(s+dot(p-v,dv)/max(dot(dv,dv),.001));}
  float dist=length(p-(((A*s+B)*s+C)*s+a));vec3 ink=mix(vec3(.08,.66,.80),vec3(.98,.46,.12),k);c+=ink*(.60*(1.-smoothstep(.003,.013,dist))+.12*exp(-dist*34.));
 }
 color=vec4(clamp(c,0.,1.),1.);
}
