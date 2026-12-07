// A glassy water flea drifts under a microscope, with beating antennae and a pulsing heart.
float dfSq(float x){return x*x;}
float dfEllipse(vec2 p,vec2 r){return (length(p/r)-1.)*min(r.x,r.y);}
float dfInk(float d,float a){return 1.-smoothstep(-a,a,d);}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float a=2./min(uResolution.x,uResolution.y),t=uTime;
 vec2 q=1.24*rot(.08*sin(t*.4))*p-vec2(.035*sin(t*.7),.02*cos(t*.5));
 vec3 c=mix(vec3(.025,.064,.071),vec3(.16,.27,.24),exp(-dot(p,p)*1.5));
 c+=vec3(.13,.23,.20)*star(p*27.+vec2(t*.06,-t*.04))*.65;
 float car=dfEllipse(rot(-.30)*(q-vec2(.08,-.08)),vec2(.42,.62));
 float head=dfEllipse(q-vec2(-.19,.43),vec2(.24,.22));float shell=min(car,head);float inside=dfInk(shell,a);
 c=mix(c,vec3(.16,.32,.22)+vec3(.19,.26,.14)*noise2(q*29.)+vec3(.18,.24,.09)*exp(-abs(car+.04)*30.),inside*.72);
 float gut=dfEllipse(rot(-.25)*(q-vec2(.12,-.14)),vec2(.105,.32));c=mix(c,vec3(.29,.23,.08)+vec3(.25,.18,.05)*noise2(q*41.),dfInk(gut,a)*inside*.8);
 float shellShade=smoothstep(0.,.13,-shell);
 c+=inside*vec3(.09,.18,.10)*shellShade*exp(-dfSq((q.x-.02)/.29));
 for(int k=0;k<3;k++){float j=float(k);vec2 egg=q-vec2(.23+.035*cos(j*2.),-.30+j*.12);float er=length(egg*vec2(1.,1.25));c=mix(c,vec3(.62,.61,.22)+vec3(.14,.18,.03)*exp(-dot(egg+vec2(.02,-.02),egg+vec2(.02,-.02))*1600.),dfInk(er-.045,a)*inside*.75);}
 float tail=seg(q,vec2(.18,-.64),vec2(.28,-.82));c=mix(c,vec3(.65,.76,.38),dfInk(tail-.012,a));
 for(int i=0;i<5;i++){float j=float(i);vec2 e=vec2(-.10+.035*j,-.36+.11*j);vec2 m=e+vec2(-.10,.035*sin(t*6.+j)),v=m+vec2(-.09-.035*sin(t*6.+j),.08*cos(t*6.+j));float limb=min(seg(q,e,m),seg(q,m,v));c=mix(c,vec3(.65,.77,.45),dfInk(limb-.013,a)*inside);}
 vec2 eye=q-vec2(-.26,.48);c=mix(c,vec3(.015,.022,.013),dfInk(length(eye)-.066,a));c+=vec3(.45,.65,.42)*dfInk(length(eye-vec2(-.02,.026))-.014,a);
 float heart=dfEllipse(q-vec2(.24,.20),vec2(.075,.11)*(1.+.16*sin(t*12.)));c=mix(c,vec3(.94,.43,.20),dfInk(heart,a)*inside*.78);
 for(int i=0;i<2;i++){float j=float(i),side=2.*j-1.;vec2 root=vec2(-.29,.56),mid=root+vec2(-.24,.13+side*.08+.035*sin(t*5.+j)),tip=mid+vec2(-.19,.09+side*.11);float ant=min(seg(q,root,mid),seg(q,mid,tip));for(int k=1;k<=4;k++){float f=float(k)*.19;vec2 b=mix(mid,tip,f);ant=min(ant,seg(q,b,b+vec2(-.025,.065)*side));}c=mix(c,vec3(.72,.84,.56),dfInk(ant-.012,a));}
 c+=vec3(.28,.43,.25)*exp(-dfSq(shell/.010));
 c+=vec3(.18,.28,.12)*exp(-dfSq((car+.028)/.008))*inside;
 c*=.82+.18*exp(-dot(p,p)*.8);
 color=vec4(clamp(c,0.,1.),1.);
}
