#define REV 3
float wingShape(vec2 p){return max(abs(p.y)-.17*sin(PI*clamp(p.x,0.,1.))*(1.-.25*p.x),max(-p.x,p.x-1.));}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);if(uResolution.y>uResolution.x)p=rot(PI*.5)*p;float t=uTime*.25;vec2 q=rot(.13*sin(t))*p;q.x=abs(q.x);q*=.84;vec3 c=vec3(.012,.027,.036)+.025*exp(-dot(p,p)*1.3);
 for(int i=0;i<2;i++){float j=float(i);vec2 w=rot((j-.5)*.49)*(q-vec2(.045,.02));w.y-=.04*(1.-j*2.);float d=wingShape(w);float mask=1.-smoothstep(-.004,.004,d);float vein=abs(w.y-.045*sin(w.x*PI));float mainv=1.-smoothstep(.003,.009,vein);float cells=1.;vec2 z=w*vec2(17.,26.);vec2 cell=floor(z);vec2 f=fract(z);float a=1e3,b=1e3;
 for(int y=-1;y<=1;y++)for(int x=-1;x<=1;x++){vec2 o=vec2(x,y),id=cell+o;vec2 v=o+vec2(h2(id),h2(id+23.))*.65+.175-f;float l=dot(v,v);if(l<a){b=a;a=l;}else b=min(b,l);}
 cells=1.-smoothstep(.018,.075,b-a);float tint=.5+.5*sin(17.*w.x+9.*w.y+2.*sin(t));vec3 pane=mix(vec3(.025,.24,.28),vec3(.53,.24,.06),tint);pane+=.19*pow(.5+.5*sin(11.*w.x-8.*w.y-t),8.);
#if REV >= 2
 pane*=.65+.55*smoothstep(.0,.22,w.x);pane+=vec3(.13,.24,.22)*exp(-abs(w.y+.12*sin(PI*w.x))*24.);float crossv=abs(fract((w.x+.35*w.y)*8.)-.5);mainv=max(mainv,(1.-smoothstep(.015,.055,crossv))*.5);
#endif
#if REV >= 3
 pane+=vec3(.32,.17,.055)*exp(-abs(w.x-.78)*85.)*smoothstep(.08,.14,abs(w.y));pane*=.85+.15*noise2(w*140.);cells*=smoothstep(.01,.05,-d);pane+=vec3(.4,.65,.6)*exp(-abs(d)*130.);
#endif
 pane=mix(pane,vec3(.055,.065,.045),max(cells*.8,mainv*.88));c=mix(c,pane,mask*.88);c+=vec3(.1,.27,.24)*exp(-abs(d)*140.);}
 float body=length(vec2(p.x*19.,p.y*1.55));c=mix(c,vec3(.24,.15,.07)*(.8+.2*sin(p.y*85.)),1.-smoothstep(.65,.75,body));float head=1.-smoothstep(.035,.043,length(p-vec2(0.,.49)));c=mix(c,vec3(.10,.31,.24),head);float eye=1.-smoothstep(.015,.019,length(vec2(abs(p.x)-.026,p.y-.497)));c=mix(c,vec3(.38,.48,.28),eye);color=vec4(tone(c),1.);
}
