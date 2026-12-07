// Original stylized under-ice brine icicle and spreading cold plume.
void mainImage(out vec4 color,in vec2 px){
 vec2 p=uvp(px);float t=uTime*.16;float aa=2./min(uResolution.x,uResolution.y);float x=p.x,y=p.y;
 vec3 c=mix(vec3(.012,.045,.078),vec3(.075,.29,.35),sat((y+1.)*.5));float bands=fb(vec2(x*2.5,y*5.)+vec2(t*.1,0));c+=vec3(.04,.12,.16)*bands;
 float ceiling=.68+.045*sin(x*6.)+.035*noise2(vec2(x*10.,7.));float floorY=-.72+.05*noise2(vec2(x*5.,2.));
 float ray=pow(.5+.5*sin(x*8.+y*3.+t),5.)*exp(-max(0.,ceiling-y)*2.);c+=vec3(.12,.28,.30)*ray;
 float center=.025*sin(6.*y+t)*(.8-y);float width=.05+.15*smoothstep(-.68,.68,y)+.016*(noise2(vec2(y*24.,4.))-.5);float tube=abs(x-center)-width;float mask=(1.-smoothstep(-aa,aa,tube))*smoothstep(-.69,-.63,y)*(1.-smoothstep(ceiling,ceiling+aa,y));
 float r=(x-center)/max(width,.02);float z=sqrt(max(0.,1.-r*r));float ribs=.5+.5*sin(r*19.+4.*fb(p*17.));vec3 ice=mix(vec3(.05,.23,.33),vec3(.65,.89,.93),sat(z*.76+ribs*.24));ice+=.16*fb(p*28.)+.12*pow(1.-z,2.);c=mix(c,ice,mask);
 float pool=exp(-pow(abs((y-floorY-.065-.025*sin(x*12.-t*3.))/.10),2.))*exp(-abs(x)*1.35)*(.35+.65*fb(vec2(x*10.-sign(x)*t,y*24.)));c+=pool*vec3(.22,.46,.50); float plume=exp(-pow(abs((x-center)/(.055+.07*(1.-smoothstep(-.6,.65,y)))),2.))*smoothstep(-.73,-.6,y)*(1.-smoothstep(.3,.65,y));c+=vec3(.025,.10,.13)*plume;
 if(y>ceiling){float n=fb(vec2(x*5.,y*14.));c=mix(vec3(.12,.35,.42),vec3(.58,.79,.79),n);}
 if(y<floorY){float n=fb(p*17.);c=mix(vec3(.028,.08,.11),vec3(.15,.23,.27),n);}
 float snow=star(vec2(x*35.,y*40.+t*1.8));if(uQuality>.5)snow+=.4*star(vec2(x*19.+t*.12,y*21.+t*.9));c+=snow*.22; color=vec4(clamp(c,0.,1.),1.);
}
