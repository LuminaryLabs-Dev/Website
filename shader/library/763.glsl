void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=rot(.38)*uvp(pixel);p.x*=.86;vec3 c=vec3(.004,.009,.018);float tr=1.;int steps=uQuality>.5?32:24;
 for(int i=0;i<32;i++){if(i>=steps)break;float z=-.65+1.3*(float(i)+.5)/float(steps);vec3 q=vec3(p,z);q.x-=.18*sin(5.*q.y-uTime*1.2);if(abs(q.x)>.64)continue;float r=length(q.xz),a=atan(q.z,q.x+.00001);float phase=a*5.+q.y*9.-uTime*2.;float crest=pow(.5+.5*cos(phase),6.);float shell=exp(-pow(abs(r-.36)*17.,2.));float env=exp(-pow(abs(q.y)*.72,4.));float rho=shell*(.08+.92*crest)*env;float core=exp(-r*r*65.)*.09*env;float alpha=1.-exp(-(rho+core)*7.*1.3/float(steps));vec3 tint=mix(vec3(.025,.15,.48),vec3(.75,1.2,1.8),crest);tint*=.68+.32*smoothstep(-.6,.6,-z);c+=tr*alpha*tint;tr*=1.-alpha;}
 float axis=p.x-.18*sin(5.*p.y-uTime*1.2);c+=vec3(.008,.025,.065)*exp(-axis*axis*5.-p.y*p.y*.7);c+=vec3(.005,.012,.022)*exp(-dot(p,p)*1.2);color=vec4(tone(c),1.);
}
