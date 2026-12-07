float cfSq(float x){return x*x;}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float aa=2./min(uResolution.x,uResolution.y);float scan=.5+.5*sin(uTime*.32);vec3 c=vec3(.004,.010,.016);float r=length(p);
 if(r<.855){for(int j=0;j<11;j++){float k=float(j);float z=h2(vec2(k,6.));float f=exp(-cfSq((z-scan)*5.5));vec2 q=rot(.41*k+z)*p;float x=q.x;float wave=(z-.5)*.8+.115*sin(x*5.+k*1.4)+.045*sin(x*12.-k*2.);float d=abs(q.y-wave);float w=max(aa*.8,.007+.04*(1.-f));float g=exp(-cfSq(d/w));vec3 ink=mix(vec3(.06,.86,.53),vec3(.91,.075,.65),step(.54,z));c+=ink*g*(.018+1.08*f);float bead=pow(.5+.5*cos(x*38.+k*3.),12.);c+=g*bead*f*ink*.65;float branch=abs(q.y-wave-.10*sin(x*9.+k));c+=ink*exp(-cfSq(branch/(w*.7+.003)))*f*.27*pow(.5+.5*sin(x*10.+k),4.);}
 vec2 tile=p*7.7;vec2 id=floor(tile);vec2 q=fract(tile)-.5;float z=h2(id+19.);float f=exp(-cfSq((z-scan)*5.));vec2 j=(vec2(h2(id),h2(id+5.))-.5)*.43;vec2 g=rot(z*6.2831853)*(q-j);float cell=length(g/vec2(1.,.75+.36*z));float rad=.115+.08*z;float shell=exp(-cfSq((cell-rad)/(.017+.062*(1.-f))));float nucleus=exp(-cfSq(length(g-vec2(.028,-.018))/(.042+.025*(1.-f))));float density=step(.20,h2(id+73.));c+=density*f*(vec3(.095,.38,1.)*shell*.65+vec3(.31,.58,1.)*nucleus*.30);
 c*=1.-smoothstep(.82,.85,r);}
 c+=vec3(.035,.10,.15)*exp(-abs(r-.88)*180.);c+=vec3(.025,.12,.17)*exp(-abs(r-.905)*170.);
 float angle=r>1e-6?atan(p.y,p.x):0.;float tick=abs(fract((angle/6.2831853+.5)*60.)-.5);c+=vec3(.16,.35,.40)*(1.-smoothstep(.06,.16,tick))*step(.885,r)*step(r,.904);
 float scanY=scan*1.36-.68;float side=abs(p.x-.95);c+=vec3(.12,.4,.43)*(1.-smoothstep(.009,.017,side))*step(abs(p.y),.68)*step(p.y,scanY);c+=vec3(.32,.65,.60)*exp(-abs(p.y-scanY)*180.)*exp(-side*35.);
 float mark=abs(fract((p.y+.68)*12.)-.5);c+=vec3(.11,.19,.20)*step(abs(p.y),.68)*step(side,.023)*(1.-smoothstep(.06,.15,mark));
 color=vec4(tone(c),1.);
}
