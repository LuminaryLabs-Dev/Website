// Cayley Coral: recursive three-way branch field, rendered as illuminated print.
float ccSeg(vec2 p,float l){return length(p-vec2(0.,clamp(p.y,0.,l)));}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel)*.91;vec2 q=(p-vec2(0.,-.74))/.48;float scale=.48,t=uTime*.25;
 vec3 c=vec3(.035,.022,.016)+vec3(.1,.052,.028)*exp(-dot(p,p));float aa=2./min(uResolution.x,uResolution.y);float rad=length(p-vec2(0,.05));float ring=exp(-abs(rad-.87)*180.)+exp(-abs(rad-.90)*180.);c+=vec3(.08,.042,.018)*ring;c+=vec3(.045,.022,.009)*noise2(p*110.);
 for(int i=0;i<8;i++){float d=ccSeg(q,1.)*scale;float k=float(i),th=scale*(.041-.003*k);float m=1.-smoothstep(th,th+aa,d);vec3 ink=mix(vec3(.92,.38,.13),vec3(1.,.85,.45),k/7.);c=mix(c,ink*(.72+.28*sat(1.-d/max(th,.001))),m);c+=ink*.035*exp(-d/max(.006,th*4.));c=mix(c,ink*.35,0.14*m*(.5+.5*sin(q.y*70.)));
  vec2 s=q-vec2(0.,1.);float a=.66+.10*sin(t+k*.7);vec2 l=rot(a)*s/.67,r=rot(-a)*s/.67,v=s/.61;float dl=ccSeg(l,1.)*.67,dr=ccSeg(r,1.)*.67,dv=ccSeg(v,1.)*.61;q=dl<dr?(dl<dv?l:v):(dr<dv?r:v);scale*=.65;
 }
 for(int j=0;j<7;j++){float f=float(j)-3.;vec2 a=vec2(0.,-.74),b=vec2(f*.085,-.86+.02*abs(f));float root=seg(p,a,b);c=mix(c,vec3(.62,.29,.11),.8*(1.-smoothstep(.005,.005+aa,root)));}color=vec4(clamp(c,0.,1.),1.);
}
