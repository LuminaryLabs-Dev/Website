#define REV 3
float disk(vec2 p,float r){return 1.-smoothstep(r-.008,r+.008,length(p));}
void mainImage(out vec4 color,in vec2 pixel){vec2 p=uvp(pixel);if(uResolution.y>uResolution.x)p=rot(PI*.5)*p;p*=1.22;float t=uTime*.35;vec3 c=vec3(.015,.019,.027);float a=.85*sin(t+.65)+.35;vec2 q=p;float x=q.x;float y=q.y;vec3 wave=vec3(.0);for(int i=0;i<3;i++){float j=float(i);float angle=(.45+j*.38)*sin(t)*smoothstep(-.38,.38,x);float w=sin(x*25.-t*7.+j*.8);float disp=w*.18*cos(angle);float dy=(y-disp)*95.;float l=exp(-dy*dy);float transmission=cos(angle-a);wave+=l*vec3(i==0?1.:.08,i==1?1.:.12,i==2?1.:.10)*mix(1.,transmission*transmission,smoothstep(.42,.56,x));}c+=wave*.85* (1.-smoothstep(1.00,1.04,abs(x)));float glass=(1.-smoothstep(.37,.39,abs(x)))*(1.-smoothstep(.25,.27,abs(y)));c+=glass*vec3(.035,.09,.105);float frame=exp(-abs(max(abs(x)-.38,abs(y)-.26))*130.);c+=frame*vec3(.1,.32,.36);for(int k=0;k<2;k++){vec2 z=p-vec2(float(k)*1.08-.54,0.);float ellipse=length(z*vec2(3.8,1.));float rim=exp(-abs(ellipse-.29)*100.);c+=rim*vec3(.52,.32,.12);float ang=k==0?0.:a;vec2 zz=rot(ang)*z;float stripe=(1.-smoothstep(.018,.05,abs(sin(zz.y*85.))))*disk(z*vec2(3.8,1.),.275);c+=stripe*vec3(.12,.17,.18);}
#if REV >= 2
 float beam=exp(-y*y*120.)*smoothstep(-.9,-.7,x)*(1.-smoothstep(.75,.91,x));c+=beam*vec3(.022,.037,.045);float grid=min(abs(fract(p.x*6.+.5)-.5),abs(fract(p.y*6.+.5)-.5));c+=.018*(1.-smoothstep(.01,.035,grid))*exp(-dot(p,p)*.8);float marker=exp(-abs(y+.43)*100.)*(1.-smoothstep(.84,.86,abs(x)));c+=marker*vec3(.14,.19,.19);
#endif
#if REV >= 3
 for(int k=0;k<3;k++){float j=float(k);vec2 z=p-vec2((j-1.)*.35,-.58);float a2=(.45+j*.38)*sin(t)-a;float v=cos(a2)*cos(a2);float bar=(1.-smoothstep(.006,.012,abs(z.y)))*(1.-smoothstep(.0,.012,abs(z.x+.12)-.12));float fill=bar*step(z.x,-.24+.24*v);c+=bar*vec3(.035,.04,.045)+fill*vec3(k==0?.8:.07,k==1?.7:.06,k==2?.8:.06);}
 c*=.72+.28*exp(-dot(p,p)*.45);
#endif
 color=vec4(tone(c),1.);}
