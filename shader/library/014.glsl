float scene(vec3 p){p.xz=rot(uTime*.14)*p.xz;vec3 cell=floor(p*3.),f=fract(p*3.)-.5;float d=1.;for(int z=-1;z<=1;z++)for(int y=-1;y<=1;y++)for(int x=-1;x<=1;x++){vec3 j=vec3(float(x),float(y),float(z));vec3 v=j+vec3(h3(cell+j),h3(cell+j+31.),h3(cell+j+71.))*.7-.35;d=min(d,length(f-v));}return max(sdBox(p,vec3(1.1)),(.36-d)/3.);}
vec3 surfaceColor(vec3 p,vec3 n,vec3 v){return studio(vec3(.38,.19,.09)*(.65+.55*fb3(p*9.)),.48,.35,n,v);}
void mainImage(out vec4 color,in vec2 px){vec3 ro=vec3(2.8,2.,4.),rd=camera(ro,vec3(0),uvp(px),1.9);color=vec4(tone(traceScene(ro,rd,sky(rd)*.4)),1.);}
