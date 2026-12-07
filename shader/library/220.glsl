// A swallow's wingbeats are recorded as successive exposures across the sky.
float csTri(vec2 p,vec2 a,vec2 b,vec2 c){vec2 ab=b-a,bc=c-b,ca=a-c;float x=ab.x*(p.y-a.y)-ab.y*(p.x-a.x),y=bc.x*(p.y-b.y)-bc.y*(p.x-b.x),z=ca.x*(p.y-c.y)-ca.y*(p.x-c.x);float area=ab.x*(c.y-a.y)-ab.y*(c.x-a.x);float signA=area<0.?-1.:1.;float d=min(signA*x/max(length(ab),.001),min(signA*y/max(length(bc),.001),signA*z/max(length(ca),.001)));return smoothstep(-.004,.004,d)*smoothstep(.0001,.002,abs(area));}
float csBird(vec2 p,float phase){
 float f=sin(phase);float body=1.-smoothstep(.09,.10,length(vec2((p.x-.025)*.48,p.y*1.6)));
 vec2 root=vec2(.015,0),elbow=vec2(-.03,.18+.23*f),tip=vec2(-.27,.27+.42*f),edge=vec2(-.13,.08+.11*f);
 float wing=csTri(p,root,elbow,edge)+csTri(p,elbow,tip,edge);
 vec2 el2=vec2(.075,-.14+.15*f),tip2=vec2(-.19,-.24+.24*f),ed2=vec2(-.12,-.07+.06*f);wing+=csTri(p,root,el2,ed2)+csTri(p,el2,tip2,ed2);
 float tail=csTri(p,vec2(-.10,.00),vec2(-.31,-.10),vec2(-.22,.03))+csTri(p,vec2(-.10,0),vec2(-.22,.03),vec2(-.30,.095));return sat(max(body,wing+tail));
}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float aspect=uResolution.x/min(uResolution.x,uResolution.y);float xnorm=p.x/aspect;float t=2.*PI*fract(uTime/uDuration);vec3 c=vec3(.075,.115,.15)+vec3(.17,.13,.075)*exp(-dot(p,p)*.55);
 c+=.018*noise2(pixel*.85);float guide=exp(-abs(p.y-.26*sin(xnorm*3.+t))*105.);c+=vec3(.07,.10,.11)*guide;float tick=1.-smoothstep(.04,.10,abs(fract(xnorm*8.+.5)-.5));c+=vec3(.07,.09,.08)*tick*exp(-abs(abs(p.y)-.77)*70.);
 for(int i=0;i<7;i++){float j=float(i),x=-.78+j*.26;float y=.26*sin(x*3.+t);vec2 q=(p-vec2(x*aspect,y))*mix(2.8,1.65,smoothstep(1.,1.7,aspect));q=rot(-.20*cos(x*3.+t))*q;float bird=csBird(q,t*5.+j*1.13);vec3 ink=mix(vec3(.19,.38,.42),vec3(.95,.78,.44),j/6.);c=mix(c,ink,bird*(.50+.50*j/6.));}
 color=vec4(clamp(c,0.,1.),1.);
}
