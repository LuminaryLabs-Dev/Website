// Sevenfold Cabinet: seven rigid pieces of a square dissection, animated apart and back.
const float tangramSpread=.38,tangramBevel=.028,tangramShadow=.33;
float tangramPoly(vec2 p,vec2 a,vec2 b,vec2 c,vec2 d,int n){float dist=10.;float signv=1.;vec2 prev=n==3?c:d;for(int i=0;i<4;i++){if(i>=n)break;vec2 v=i==0?a:(i==1?b:(i==2?c:d));vec2 e=v-prev,w=p-prev;dist=min(dist,seg(p,prev,v));if(e.x*w.y-e.y*w.x<0.)signv=-1.;prev=v;}return -signv*dist;}
float tangramPiece(vec2 p,int i){
 if(i==0)return tangramPoly(p,vec2(-1.,-1.),vec2(0.,-1.),vec2(-1.,1.),vec2(0.),3);
 if(i==1)return tangramPoly(p,vec2(-1.,1.),vec2(0.,-1.),vec2(0.,1.),vec2(0.),3);
 if(i==2)return tangramPoly(p,vec2(0.,0.),vec2(1.,0.),vec2(1.,1.),vec2(0.),3);
 if(i==3)return tangramPoly(p,vec2(0.,0.),vec2(1.,1.),vec2(0.,1.),vec2(0.),3);
 if(i==4)return tangramPoly(p,vec2(0.,-1.),vec2(.5,-1.),vec2(.5,0.),vec2(0.,0.),4);
 if(i==5)return tangramPoly(p,vec2(.5,-1.),vec2(1.,-1.),vec2(1.,0.),vec2(0.),3);
 return tangramPoly(p,vec2(.5,-1.),vec2(1.,0.),vec2(.5,0.),vec2(0.),3);
}
void mainImage(out vec4 color,in vec2 pixel){vec2 p=uvp(pixel),q=p*1.86;float aa=3.72/min(uResolution.x,uResolution.y);float motion=.5-.5*cos(uTime*.65);vec3 c=vec3(.075,.115,.13)+.045*(noise2(p*130.)-.5);c+=.06*exp(-dot(p,p));float grid=exp(-abs(fract(q.x*2.)-.5)*60.)+exp(-abs(fract(q.y*2.)-.5)*60.);c+=grid*.025;
 for(int i=0;i<7;i++){float k=float(i);vec2 center=i==0?vec2(-.67,-.33):(i==1?vec2(-.33,.33):(i==2?vec2(.67,.33):(i==3?vec2(.33,.67):(i==4?vec2(.25,-.5):(i==5?vec2(.83,-.67):vec2(.67,-.33))))));vec2 shift=center*motion*tangramSpread;float angle=0.;vec2 v=rot(angle)*(q-center-shift)+center;float d=tangramPiece(v,i);float sh=tangramPiece(v+vec2(-.035,.055),i);c*=1.-tangramShadow*(1.-smoothstep(-.005,.07,sh));vec3 base=i==0?vec3(.72,.23,.13):(i==1?vec3(.15,.48,.45):(i==2?vec3(.87,.65,.29):(i==3?vec3(.82,.76,.61):(i==4?vec3(.32,.43,.60):(i==5?vec3(.68,.40,.24):vec3(.27,.57,.51))))));float ridge=1.-smoothstep(-tangramBevel,0.,d);vec3 board=base*(.82+.18*ridge)+.045*(noise2(v*vec2(11.,95.))-.5);board+=.13*exp(-abs(d+tangramBevel)*95.);c=mix(c,board,1.-smoothstep(-aa,aa,d+.008));}
 color=vec4(clamp(c,0.,1.),1.);}
