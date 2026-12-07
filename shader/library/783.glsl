// Lummer-Gehrcke plate: coherent sum of finite, attenuated exit beams.
float lgLine(vec2 p,vec2 a,vec2 b,float w){return exp(-pow(seg(p,a,b)/w,2.));}
float lgIntensity(float phase,float r){vec2 z=vec2(0);float a=1.;float norm=0.;for(int j=0;j<6;j++){float k=float(j);z+=a*vec2(cos(k*phase),sin(k*phase));norm+=a;a*=r;}return dot(z,z)/(norm*norm);}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float t=uTime*.3;float aa=2./min(uResolution.x,uResolution.y);vec3 c=vec3(.022,.014,.049)+.07*exp(-dot(p,p));
 vec2 q=p-vec2(0,.32);float plate=max(abs(q.x)-.78,abs(q.y)-.13);float glass=1.-smoothstep(-aa,aa,plate);c+=glass*vec3(.055,.055,.18);c+=vec3(.40,.38,.72)*exp(-abs(plate)*100.)*.65;
 vec2 start=vec2(-.76,.19);float dy=.26;float dx=.135;
 for(int j=0;j<11;j++){float k=float(j);vec2 a=start+vec2(k*dx,mod(k,2.)*dy),b=start+vec2((k+1.)*dx,mod(k+1.,2.)*dy);float amp=pow(.92,k);c+=vec3(.64,.72,1.)*lgLine(p,a,b,.008)*amp; if(j%2==0){vec2 end=b+vec2(.16,.32);c+=vec3(.73,.61,1.)*lgLine(p,b,end,.009)*amp*.8;}}
 vec2 d=p-vec2(0,-.39);float screen=max(abs(d.x)-.78,abs(d.y)-.28);float inside=1.-smoothstep(-aa,aa,screen);float phase=30.*d.x+2.2*sin(t)+1.2*d.y*d.y;vec3 spec=vec3(0);for(int j=0;j<5;j++){float k=float(j)/4.;vec3 hue=mix(vec3(.32,.20,1.),vec3(1.,.23,.06),k);hue=mix(hue,vec3(.15,1.,.44),exp(-pow(abs(k-.50)*3.4,2.)));float v=lgIntensity(phase*mix(.87,1.14,k),.92*.92);spec+=hue*v*.48;}c+=inside*spec*(.25+.75*exp(-d.y*d.y*14.));c+=vec3(.14,.30,.34)*exp(-abs(screen)*120.);float grid=abs(fract(d.x*10.+.5)-.5);c+=inside*vec3(.04,.07,.09)*exp(-grid*35.);
 float rail=abs(max(abs(p.x)-.87,abs(p.y)-.80));c+=vec3(.16,.10,.30)*exp(-rail*120.); color=vec4(clamp(c,0.,1.),1.);
}
