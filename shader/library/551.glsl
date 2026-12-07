// Spore Chimney — luminous particulate volume, integrated front-to-back.
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float t=uTime*.32;vec3 rd=normalize(vec3(p,2.8));vec3 ro=vec3(0,0,-3.);
 vec3 c=vec3(.002,.008,.014);float tr=1.;int n=uQuality>.5?24:16;float ds=3.6/float(n);float clip=1.-smoothstep(.65,.95,abs(p.x));
 if(clip>0.)for(int i=0;i<24;i++){if(i>=n)break;vec3 x=ro+rd*(1.3+(float(i)+.5)*ds);float y=x.y;vec2 w=x.xz-vec2(.16*sin(y*3.+t),.12*cos(y*2.-t));float radius=.15+.22*smoothstep(-1.,1.,y);float rr=dot(w,w)/(radius*radius);if(rr>12.)continue;float curl=.5+.5*sin(17.*x.z+13.*x.x+7.*y+2.*sin(5.*y-t)-t*2.);float threads=pow(curl,5.);float den=exp(-rr)*exp(-.52*y*y)*clip*(.10+threads*1.9);float alpha=1.-exp(-den*ds*1.9);vec3 glow=mix(vec3(.015,.38,.65),vec3(.85,.78,.12),smoothstep(-.9,.9,y));c+=tr*alpha*glow*3.3;tr*=1.-alpha;}
 vec2 g=p*38.+vec2(0,-t*4.);vec2 id=floor(g),f=fract(g)-.5;float dots=exp(-dot(f,f)*170.)*step(.88,h2(id))*exp(-abs(p.x)*4.);c+=dots*vec3(.35,.75,.6);c+=tr*vec3(.009,.018,.027)*exp(-dot(p,p));color=vec4(tone(c),1.);
}
