// Blackwater Sonar — stylized acoustic return display, no external inputs.
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float r=length(p),a=r<.000001?0.:atan(p.y,p.x);float t=uTime*.5;
 vec3 c=vec3(.008,.021,.022); float clip=1.-smoothstep(.91,.925,r);
 float range=exp(-abs(sin(r*PI*5.))*65.);float bearing=exp(-abs(sin(a*6.))*65.);c+=clip*vec3(.10,.32,.23)*(range+bearing*.65);
 float field=fb(p*5.+vec2(2.,6.));float edge=exp(-abs(field-.48)*36.)+.45*exp(-abs(field-.58)*38.);float sweep=exp(-mod(t-a,2.*PI)*1.3);float line=exp(-abs(sin(.5*(a-t)))*100.); float blips=0.; for(int i=0;i<5;i++){float j=float(i);vec2 pos=vec2(cos(j*2.399),sin(j*2.399))*(.24+.13*j);float b=atan(pos.y,pos.x);float age=mod(t-b,2.*PI);blips+=exp(-dot(p-pos,p-pos)*1700.)*exp(-age*.65); }
 c+=clip*vec3(.12,.9,.47)*edge*(.26+.74*sweep);c+=clip*vec3(.18,.95,.51)*line*.65;c+=clip*vec3(.5,1.,.54)*blips*.85;c+=vec3(.09,.45,.32)*exp(-abs(r-.93)*100.);float ticks=pow(abs(cos(a*30.)),40.);c+=vec3(.20,.58,.35)*ticks*(smoothstep(.87,.89,r)-smoothstep(.92,.93,r)); c+=clip*vec3(.012,.07,.035)*exp(-r*2.);c+=clip*.018*vec3(.3,1.,.5)*(.5+.5*cos(pixel.y*1.57));color=vec4(clamp(c,0.,1.),1.);
}
