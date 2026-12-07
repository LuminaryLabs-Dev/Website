float cuvGauss(float x){return exp(-x*x);}
float cuvBox(vec2 p,vec2 b,float r){vec2 q=abs(p)-b+r;return length(max(q,0.))+min(max(q.x,q.y),0.)-r;}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);vec3 c=vec3(.007,.018,.031)+.035*exp(-dot(p,p)*1.6);
 vec2 q=p/vec2(.68,.83);float wall=cuvBox(q,vec2(1.),.10);
 if(wall<0.){
 vec3 bg=vec3(.035,.070,.10);float T=1.;vec3 accum=vec3(0.);int count=int(mix(16.,30.,sat(uQuality)));float dt=2./float(count);float time=uTime*.37;
 float turbulence=fb(q*5.+vec2(0.,-time*.35));float spread=.075+.18*smoothstep(-.82,.65,q.y);float cutoff=1.-smoothstep(.50,.78,q.y);
 for(int i=0;i<30;i++){if(i>=count)break;float z=-1.+(float(i)+.5)*dt;vec3 v=vec3(q,z);
 float swirl=.18*sin(8.*q.y-time+z*4.)+.22*(turbulence-.5);
 vec2 a=vec2((q.x+.32-swirl)/spread,(z-.14*sin(q.y*6.+time))/.45),b=vec2((q.x-.32+swirl)/spread,(z+.16*cos(q.y*6.-time))/.45);
 float plume=noise3(v*7.+vec3(z,-time,0.));float detail=smoothstep(.22,.75,plume);
 float d1=exp(-dot(a,a))*detail*cutoff;float d2=exp(-dot(b,b))*(.18+.82*(1.-detail))*cutoff;
 float dens=(d1+d2)*4.2;float alpha=1.-exp(-dens*dt);vec3 ink=(d1*vec3(1.9,.055,.18)+d2*vec3(.025,.60,1.9))/max(d1+d2,.0001);ink*=.65+.65*(1.-plume);accum+=T*alpha*ink;T*=1.-alpha;}
 c=accum+T*bg;c+=vec3(.10,.20,.26)*exp(-abs(q.x+.88)*46.);c+=vec3(.13,.22,.25)*exp(-abs(q.y-.78-.012*sin(q.x*9.))*100.);
 float nozzle=cuvGauss((q.y+.78)*70.)*(cuvGauss((q.x+.32)*16.)+cuvGauss((q.x-.32)*16.));c+=nozzle*vec3(.22,.29,.32);
 }
 c+=vec3(.13,.35,.49)*exp(-abs(wall)*130.);c+=vec3(.07,.13,.20)*exp(-abs(wall+.035)*120.);color=vec4(tone(c),1.);
}
