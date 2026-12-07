float svM(float d,float a){return 1.-smoothstep(-a,a,d);}
float svDigit(vec2 p,int n,float a){
 int bits[10]=int[10](63,6,91,79,102,109,125,7,127,111);int b=bits[n];float d=10.;
 if((b&1)!=0)d=min(d,seg(p,vec2(-.22,.40),vec2(.22,.40)));
 if((b&2)!=0)d=min(d,seg(p,vec2(.25,.36),vec2(.25,.035)));
 if((b&4)!=0)d=min(d,seg(p,vec2(.25,-.035),vec2(.25,-.36)));
 if((b&8)!=0)d=min(d,seg(p,vec2(-.22,-.40),vec2(.22,-.40)));
 if((b&16)!=0)d=min(d,seg(p,vec2(-.25,-.36),vec2(-.25,-.035)));
 if((b&32)!=0)d=min(d,seg(p,vec2(-.25,.035),vec2(-.25,.36)));
 if((b&64)!=0)d=min(d,seg(p,vec2(-.22,0),vec2(.22,0)));
 return svM(d-.047,a);
}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float aa=2./min(uResolution.x,uResolution.y);float phase=mod(uTime,18.);int stage=int(min(4.,floor(phase/3.)));float scan=stage==4?clamp((phase-12.)/3.,0.,1.):fract(phase/3.);vec3 c=vec3(.013,.026,.035)+vec3(.04,.055,.038)*exp(-dot(p,p)*.8);
 vec2 g=(p+vec2(.8,.72))*6.25;ivec2 cell=ivec2(floor(g));vec2 f=fract(g)-.5;
 if(cell.x>=0&&cell.x<10&&cell.y>=0&&cell.y<10){int n=(9-cell.y)*10+cell.x+1;int first=0;if(n>2&&n%2==0)first=1;else if(n>3&&n%3==0)first=2;else if(n>5&&n%5==0)first=3;else if(n>7&&n%7==0)first=4;
 bool gone=n==1||(first>0&&(first<stage||(first==stage&&scan>float(n)/100.)));bool prime=n>1&&first==0;vec3 tile=gone?vec3(.045,.075,.084):vec3(.18,.31,.32);if(prime&&stage==4)tile=mix(tile,vec3(.16,.49,.36),smoothstep(.0,1.,scan));if(first==stage&&stage>0&&!gone)tile=mix(tile,vec3(.67,.28,.09),.7);float inside=svM(max(abs(f.x),abs(f.y))-.465,aa*6.25);c=mix(c,tile*(.86+.14*smoothstep(-.5,.35,f.y)),inside);float rim=svM(abs(max(abs(f.x),abs(f.y))-.452)-.012,aa*6.25);c+=rim*vec3(.045,.07,.065);if(first==stage&&stage>0&&!gone)c+=vec3(.16,.07,.016)*inside*exp(-abs(scan-float(n)/100.)*20.);
 vec2 q=f*1.9;float num=0.;if(n<10)num=svDigit(q,n,aa*12.);else if(n<100)num=max(svDigit((q+vec2(.34,0))*1.28,n/10,aa*12.),svDigit((q-vec2(.34,0))*1.28,n%10,aa*12.));else num=max(svDigit((q+vec2(.54,0))*1.55,1,aa*12.),max(svDigit(q*1.55,0,aa*12.),svDigit((q-vec2(.54,0))*1.55,0,aa*12.)));c=mix(c,gone?vec3(.26,.34,.34):vec3(.90,.83,.48),num*inside);}
 for(int i=0;i<4;i++){float k=float(i);vec2 z=(p-vec2((k-1.5)*.28,-.85))*7.;float panel=svM(max(abs(z.x)-.78,abs(z.y)-.43),aa*7.);vec3 pc=(i+1)<stage?vec3(.13,.30,.25):vec3(.055,.09,.095);if(i+1==stage)pc=mix(vec3(.68,.25,.065),vec3(.13,.35,.27),scan);c=mix(c,pc,panel);int nn=i==0?2:(i==1?3:(i==2?5:7));c=mix(c,vec3(.88,.79,.48),svDigit(z*1.05,nn,aa*8.)*panel);}c*=1.-.55*smoothstep(17.5,18.,phase);color=vec4(clamp(c,0.,1.),1.);
}
