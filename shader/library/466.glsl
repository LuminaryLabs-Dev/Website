// Original tangent-developable sculpture: ruled surface of a helix, projected as colored linework.
vec3 curve(float a){return vec3(.45*cos(a),a*.105,.45*sin(a));}
vec3 tangent(float a){return normalize(vec3(-.45*sin(a),.105,.45*cos(a)));}
vec2 projectD(vec3 p){p.xz=rot(uTime*.18)*p.xz;p.yz=rot(-.32)*p.yz;return p.xy*1.55/(1.8-p.z*.5);}
void mainImage(out vec4 color,in vec2 pixel){vec2 p=uvp(pixel);float aa=2./min(uResolution.x,uResolution.y);vec3 c=vec3(.025,.037,.045);c+=vec3(.018,.024,.027)*exp(-dot(p,p)*1.5);if(abs(p.x)>.92||abs(p.y)>1.18){color=vec4(c,1.);return;}float d=10.;vec3 ink=vec3(.9,.46,.16);
 float spine=10.;int count=uQuality>.5?44:30;for(int i=0;i<44;i++){if(i>=count)break;float a=-6.2+12.4*float(i)/float(count-1);vec3 v=curve(a),k=tangent(a);vec2 x=projectD(v-.58*k),y=projectD(v+.58*k);float e=seg(p,x,y);spine=min(spine,length(p-projectD(v)));if(e<d){d=e;ink=mix(vec3(.08,.62,.74),vec3(.98,.47,.15),.5+.5*sin(a));}}
 c=mix(c,ink,.22*exp(-d*d*2200.));c=mix(c,ink,1.-smoothstep(.004,.004+aa,d));c=mix(c,vec3(.96,.89,.65),1.-smoothstep(.013,.013+aa,spine));color=vec4(c,1.);}
