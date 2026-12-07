// Original rotating host sphere, procedural dimpled ceramic relief, GGX.
float dimpleH(vec3 p){
 p=normalize(p);float lat=asin(clamp(p.y,-1.,1.));float lon=length(p.xz)>.000001?atan(p.z,p.x):0.;float k=16.;float row=floor((lat+PI*.5)*k/PI);
 float best=10.;for(int j=-1;j<=1;j++){float r=clamp(row+float(j),0.,k-1.);float la=(r+.5)*PI/k-PI*.5;float n=max(3.,floor(2.*k*cos(la)+.5));float cell=lon*n/(2.*PI)+.5*mod(r,2.);float lo=(floor(cell+.5)-.5*mod(r,2.))*2.*PI/n;vec3 c=vec3(cos(la)*cos(lo),sin(la),cos(la)*sin(lo));best=min(best,length(p-c));}
 return -.026*pow(1.-smoothstep(.018,.085,best),1.4);
}
void mainImage(out vec4 color,in vec2 pixel){
 vec3 p=normalize(vObject);float h=dimpleH(p);float e=.003;vec3 grad=vec3(dimpleH(p+vec3(e,0,0))-h,dimpleH(p+vec3(0,e,0))-h,dimpleH(p+vec3(0,0,e))-h)/e;grad-=p*dot(grad,p);vec3 no=normalize(p-grad);float a=uTime*.25;vec3 n=vec3(cos(a)*no.x+sin(a)*no.z,no.y,-sin(a)*no.x+cos(a)*no.z);
 vec3 base=mix(vec3(.025,.17,.21),vec3(.18,.63,.56),smoothstep(-.83,-.65,p.y)* (1.-smoothstep(.65,.83,p.y)));float stripe=1.-smoothstep(.012,.027,abs(abs(p.y)-.70));float diagonal=1.-smoothstep(.025,.045,abs(dot(p,normalize(vec3(.8,.18,.55)))));stripe=max(stripe,diagonal*.88);base=mix(base,vec3(.76,.52,.16),stripe);base*=1.+h*8.;
 vec3 v=normalize(vec3(0,0,3.5)-vPosition);vec3 c=studio(base,stripe*.75,.24,n,v);color=vec4(tone(c),1.);
}
