// Extinction and in-scattering through a moving mist layer.
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float t=uTime;vec3 ro=vec3(0.,.3,-3.5),rd=normalize(vec3(p.x,p.y-.12,1.65));
 vec3 background=mix(vec3(.012,.035,.038),vec3(.10,.19,.15),sat(p.y*.45+.6));
 float trans=1.;vec3 sum=vec3(0.);int count=uQuality>.5?24:16;float stepLen=8./float(count);
 for(int i=0;i<24;i++){if(i>=count)break;float z=(float(i)+.5)*stepLen;vec3 q=ro+rd*z;
 float n=.5+.25*sin(q.x*3.1+q.z*1.8+t*.45)+.25*sin(q.z*3.7-q.y*4.3-t*.23);float height=(q.y+.28)*.9;float fog=(.045+.32*n)*exp(-height*height);
 float canopy=smoothstep(.18,.82,.5+.5*sin(q.x*.9+q.z*.33));float shaft=pow(max(0.,sin(q.x*2.2+q.z*.75+.35*sin(t*.3))),18.)*(1.-canopy);
 float a=1.-exp(-fog*stepLen);vec3 light=vec3(.03,.10,.12)+shaft*vec3(6.2,4.7,1.25);
 sum+=trans*a*light;trans*=1.-a;}
 vec3 c=sum+background*trans;
 for(int j=0;j<9;j++){float k=float(j);float x=(k-4.)*.35+.15*(h2(vec2(k,3.))-.5);float trunk=abs(p.x-x-.035*sin(p.y*2.+k));float width=.013+.015*h2(vec2(k,4.));float tree=1.-smoothstep(width,width+.008,trunk);float top=1.-smoothstep(.50,.95,p.y);c=mix(c,vec3(.011,.023,.021),tree*top*.76);}
 float leaves=fb(vec2(p.x*4.,p.y*5.));c=mix(c,vec3(.018,.04,.027),(smoothstep(.46,.66,leaves)*smoothstep(.35,.90,p.y))*.94);float distant=0.;for(int j=0;j<13;j++){float k=float(j);float x=(k-6.)*.23+.10*h2(vec2(k,9.));float w=.006+.008*h2(vec2(k,7.));distant=max(distant,(1.-smoothstep(w,w+.007,abs(p.x-x-.019*sin(p.y*4.+k))))*smoothstep(-.9,-.50,p.y)*(1.-smoothstep(.4,.78,p.y)));}c=mix(c,vec3(.035,.09,.075),distant*.48);
 float ground=(1.-smoothstep(-.85,-.22,p.y));c*=1.-.62*ground;float fern=abs(sin(p.x*18.+sin(p.y*11.)));c=mix(c,vec3(.005,.017,.013),ground*smoothstep(.45,.9,fern)*(1.-smoothstep(-.96,-.65,p.y)));
 color=vec4(tone(c),1.);
}
