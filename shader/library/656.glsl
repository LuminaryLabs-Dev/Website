float cryDensity(vec3 p,float t){
 float shelf=.04+.31*(1.-smoothstep(-.20,-.01,p.x));
 float y=p.y-shelf,flow=exp(-abs(y-.045)*9.);
 float plume=exp(-pow((p.x+.65)*3.0,2.)-pow(p.z*1.6,2.));
 float sheet=exp(-pow(p.z*.85,2.))*smoothstep(-1.55,-.9,p.x)*(1.-smoothstep(.8,2.0,p.x));
 float n=noise3(p*4.+vec3(-t*.78,t*.13,0.));float eddies=.78+.22*sin(5.*p.x+6.*p.z-1.7*t);
 float waterfall=exp(-pow((p.x+.17)*5.,2.)-pow(p.z*1.1,2.))*smoothstep(-.02,.07,p.y)*(1.-smoothstep(.34,.46,p.y));
 return max(0.,((flow*sheet+plume*exp(-max(y,0.)*4.))*smoothstep(-.08,.025,y)+waterfall*.65)*(.13+1.3*n)*eddies);
}
vec2 cryBox(vec3 ro,vec3 rd,vec3 c,vec3 b){vec3 inv=1./(mix(vec3(-1.),vec3(1.),step(vec3(0.),rd))*max(abs(rd),vec3(1e-5)));vec3 a=(c-b-ro)*inv,z=(c+b-ro)*inv;vec3 mn=min(a,z),mx=max(a,z);return vec2(max(max(mn.x,mn.y),mn.z),min(min(mx.x,mx.y),mx.z));}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float t=uTime;vec3 ro=vec3(0.,1.5,3.1),rd=normalize(vec3(p.x*.58,p.y*.58-.38,-1.));
 vec3 c=mix(vec3(.018,.032,.060),vec3(.12,.23,.30),exp(-p.y*p.y*2.));
 float hit=rd.y<-.001?-ro.y/rd.y:20.;
 if(hit<20.){vec3 g=ro+rd*hit;vec2 grid=abs(fract(g.xz*1.5)-.5);float tile=1.-smoothstep(.47,.495,max(grid.x,grid.y));c=mix(c,mix(vec3(.035,.055,.065),vec3(.085,.13,.16),tile)*exp(-hit*.07),1.-smoothstep(9.,20.,hit));}
 vec3 center=vec3(-.82,.16,0.),sz=vec3(.65,.16,.68);vec2 box=cryBox(ro,rd,center,sz);
 if(box.x>0.&&box.x<box.y&&box.x<hit){hit=box.x;vec3 g=ro+rd*hit;vec3 s=abs((g-center)/sz);float top=step(max(s.x,s.z),s.y);c=mix(vec3(.055,.085,.11),vec3(.25,.32,.33),top)+.018*noise2(g.xz*40.);float lip=1.-smoothstep(.03,.045,abs(g.y-.30));c+=vec3(.20,.28,.29)*lip;}
 vec2 can=cryBox(ro,rd,vec3(-.84,.52,0.),vec3(.19,.20,.24));if(can.x>0.&&can.x<can.y&&can.x<hit){hit=can.x;vec3 g=ro+rd*hit;float brushed=.04*noise2(vec2(g.y*120.,g.x*6.));c=vec3(.19,.27,.32)+brushed+vec3(.20,.24,.25)*smoothstep(.47,.70,g.y);float band=1.-smoothstep(.007,.017,abs(g.y-.64));c+=band*vec3(.33,.48,.51);}
 vec3 accum=vec3(0);float trans=1.;int count=uQuality>.5?32:20;vec2 bounds=cryBox(ro,rd,vec3(.2,.55,0.),vec3(2.25,.60,1.8));float begin=max(0.,bounds.x),end=min(hit,bounds.y);float dt=max(0.,end-begin)/float(count);
 for(int i=0;i<32;i++){if(i>=count||dt<=0.||trans<.015)break;vec3 pos=ro+rd*(begin+(float(i)+.5)*dt);float den=cryDensity(pos,t);float opacity=1.-exp(-den*dt*3.);vec3 light=mix(vec3(.19,.46,.67),vec3(.89,.96,1.),sat(pos.y*1.8+.35));accum+=trans*opacity*light;trans*=1.-opacity;}
 c=c*trans+accum; c*=1.-.20*smoothstep(.8,1.8,length(p));color=vec4(clamp(c,0.,1.),1.);
}
