float sgLine(vec2 p,vec2 a,vec2 b,float w){return exp(-pow(seg(p,a,b)/w,2.));}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel)*.80;float t=uTime*.5;float aa=2./min(uResolution.x,uResolution.y);float r=length(p);
 vec3 c=vec3(.012,.028,.031)+vec3(.012,.038,.027)*exp(-r*r*.8);
 vec2 g=abs(fract(p*8.+.5)-.5);c+=vec3(.018,.032,.027)*(1.-smoothstep(.008,.027,min(g.x,g.y)));
 vec2 a=vec2(-.47,0),b=vec2(0,.47),d=vec2(.47,0),e=vec2(0,-.47);float ring=min(min(seg(p,a,b),seg(p,b,d)),min(seg(p,d,e),seg(p,e,a)));
 c+=vec3(.13,.85,.48)*exp(-ring*ring*2200.)*.65;
 vec2 pts[4]=vec2[4](a,b,d,e);for(int i=0;i<4;i++){vec2 q=p-pts[i];float ang=float(i)*PI*.5+PI*.25;q=rot(ang)*q;float mirror=1.-smoothstep(.006,.006+aa,abs(q.x));mirror*=1.-smoothstep(.075,.075+aa,abs(q.y));c+=vec3(.65,.87,.77)*mirror;}
 float ph=fract(t*.65);for(int i=0;i<2;i++){float k=float(i);float z=fract(ph+k*.5);float s=z*4.;int j=int(floor(s));vec2 pos=i==0?mix(pts[j],pts[(j+1)%4],fract(s)):mix(pts[(4-j)%4],pts[(7-j)%4],fract(s));vec3 col=i==0?vec3(.18,1.,.59):vec3(.98,.28,.17);c+=col*exp(-dot(p-pos,p-pos)*1250.)*3.5;}
 c+=vec3(.6,.76,.68)*sgLine(p,a,vec2(-.77,0),.008)*.8;vec2 laser=p-vec2(-.77,0);c+=vec3(.20,.95,.44)*exp(-dot(laser,laser)*2600.)*2.;
 vec2 screen=p-vec2(0,-.72);float phase=2.8*sin(t);float fringes=.5+.5*cos(screen.x*69.+phase);float mask=(1.-smoothstep(.29,.30,abs(screen.x)))*(1.-smoothstep(.065,.075,abs(screen.y)));c+=vec3(.18,.47,.32)*sgLine(p,e,vec2(0,-.65),.009)*.6;c=mix(c,vec3(.16,.95,.50)*(.08+.92*fringes),mask);c+=vec3(.25,.45,.35)*exp(-abs(abs(screen.y)-.078)*160.)*(1.-smoothstep(.29,.30,abs(screen.x)));
 color=vec4(tone(c),1.);
}
