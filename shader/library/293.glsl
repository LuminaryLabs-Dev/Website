// A 24-second illustrated journey from riverbank to star-lit sky.
float launchLamp(vec2 p,vec2 at,float s){vec2 q=(p-at)/s;float d=max(abs(q.x)-(.62-.13*abs(q.y)),abs(q.y)-.82);return 1.-smoothstep(0.,.12,d);}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float phase=fract(uTime/max(uDuration,1.));float rise=smoothstep(.12,.78,phase),night=smoothstep(.04,.64,phase)*(1.-smoothstep(.9,1.,phase));
 vec3 skyA=mix(vec3(.53,.20,.13),vec3(.014,.026,.10),night),skyB=mix(vec3(.10,.18,.31),vec3(.02,.04,.14),night);vec3 c=mix(skyA,skyB,sat((p.y+.48)*.75));c+=vec3(.17,.08,.035)*exp(-9.*(p.y+.28)*(p.y+.28))*(1.-night);
 c+=star(p*66.)*night*vec3(.8,.72,.46)*.7;
 float hill=-.38+.12*sin(p.x*2.1)+.07*sin(p.x*5.4+1.);c=mix(c,vec3(.025,.035,.05),1.-smoothstep(hill,hill+.009,p.y));
 float farHill=-.21+.11*sin(p.x*1.6-1.)+.045*sin(p.x*6.);c=mix(c,vec3(.08,.105,.15), (1.-smoothstep(farHill,farHill+.009,p.y)) * smoothstep(hill,hill+.009,p.y));
 float water=1.-smoothstep(-.57,-.55,p.y);vec3 river=mix(vec3(.025,.052,.077),skyA*.45,.4+.3*sin(50.*p.y+sin(p.x*9.+phase*2.*PI*4.)));c=mix(c,river,water);
 for(int i=0;i<8;i++){float j=float(i),delay=j*.035;float r=smoothstep(.13+delay,.75+delay,phase);vec2 at=vec2((j-3.5)*.17+.10*sin(j+rise*2.),-.53+1.2*r+.065*sin(j*1.7));float s=.055-.024*r;float vanish=1.-smoothstep(.82,.98,phase);float mask=launchLamp(p,at,s);float glow=exp(-length((p-at)/s)*.8);c+=vec3(1.2,.40,.055)*glow*.6*vanish;vec2 lq=(p-at)/s;float ribs=.82+.18*cos(lq.y*12.);c=mix(c,vec3(1.5,.61,.12)*ribs,mask*.96*vanish);float reflectGlow=exp(-abs(p.x-at.x)*22.-abs(p.y+.58+max(at.y+.55,0.)*.15)*16.);c+=vec3(.5,.17,.02)*reflectGlow*water*(1.-r)*vanish;}
 // New lanterns emerge at the waterline as the old lights dissolve.
 float reset=smoothstep(.87,1.,phase);for(int i=0;i<8;i++){float j=float(i);vec2 at=vec2((j-3.5)*.17+.10*sin(j),-.53+.065*sin(j*1.7));float mask=launchLamp(p,at,.055);c+=reset*vec3(.72,.24,.033)*exp(-length((p-at)/.055)*.8);c=mix(c,vec3(1.5,.61,.12)*(.82+.18*cos((p.y-at.y)/.055*12.)),mask*.96*reset);float reflection=exp(-abs(p.x-at.x)*22.-abs(p.y+.58+max(at.y+.55,0.)*.15)*16.);c+=vec3(.5,.17,.02)*reflection*water*reset;}
 float fade=1.;color=vec4(tone(c*fade),1.);
}
