// Vesicle Observatory — stylized membrane-bound organelle, emission/absorption integral.
float voSq(float x){return x*x;}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float t=uTime*.27;float r=.82;float zz=r*r-dot(p,p);
 vec3 bg=vec3(.003,.008,.019)+vec3(.012,.04,.052)*exp(-dot(p,p)*1.4)+vec3(.003,.008,.012)*noise2(p*60.);vec3 c=bg;
 if(zz>0.){float z=sqrt(zz),tr=1.;vec3 sum=vec3(0);int steps=uQuality>.5?32:20;
 for(int i=0;i<32;i++){if(i>=steps)break;float ds=2.*z/float(steps);vec3 q=vec3(p,z-(float(i)+.5)*ds);q.xy=rot(t*.7)*q.xy;
 float d=length(q);float membrane=exp(-voSq((d-r)/.027))*3.5;vec3 n=q-vec3(.16+.035*sin(t),-.09+.028*cos(t),.12);float nuc=exp(-voSq((length(n)-.23)/.035))*2.8;
 float fil=exp(-voSq((length(q.xy-vec2(.16,-.09))-(.39+.035*cos(9.*atan(q.y+.09,q.x-.16+1e-5)+q.z*7.)))/.024))*exp(-q.z*q.z*10.)*1.7;
 vec3 v=q*12.+.32*sin(q.yzx*17.);vec3 cell=floor(v);vec3 g=fract(v)-.5;g-=.65*(vec3(h3(cell+1.),h3(cell+2.),h3(cell+3.))-.5);float gran=exp(-dot(g,g)*80.)*step(.77,h3(cell))*2.2;
 float fold=exp(-voSq((length(n.xy)-(.32+.043*sin(6.*atan(n.y,n.x+1e-5)+n.z*11.)))/.017))*exp(-n.z*n.z*18.)*.85;float den=.035+membrane+nuc+fil+gran+fold;vec3 ink=membrane*vec3(.08,.55,.46)*(1.+.8*max(0.,q.y))+nuc*vec3(.95,.16,.42)+fil*vec3(.12,.55,.85)+gran*vec3(.80,.67,.22)+fold*vec3(.13,.70,.92);float a=1.-exp(-den*ds);sum+=tr*a*ink/max(den,.001);tr*=1.-a;}
 c=bg*tr+sum*2.6;}
 float halo=exp(-abs(length(p)-r)*45.);c+=vec3(.013,.12,.10)*halo; color=vec4(tone(c),1.);
}
