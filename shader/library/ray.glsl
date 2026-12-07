float scene(vec3 p);
vec3 surfaceColor(vec3 p,vec3 n,vec3 v);
vec3 camera(vec3 ro,vec3 target,vec2 p,float focal){vec3 f=normalize(target-ro),r=normalize(cross(f,vec3(0,1,0))),u=cross(r,f);return normalize(r*p.x+u*p.y+f*focal);}
vec3 normScene(vec3 p){vec2 e=vec2(.002,0.);return normalize(vec3(scene(p+e.xyy)-scene(p-e.xyy),scene(p+e.yxy)-scene(p-e.yxy),scene(p+e.yyx)-scene(p-e.yyx))+vec3(.000001));}
vec3 traceScene(vec3 ro,vec3 rd,vec3 bg){float t=0.;for(int i=0;i<96;i++){if(i>=int(mix(48.,96.,uQuality)))break;float d=scene(ro+rd*t);if(d<.003*(1.+t*.1)){vec3 p=ro+rd*t,n=normScene(p);return mix(surfaceColor(p,n,-rd),bg,1.-exp(-t*.035));}t+=max(.003,d*.72);if(t>30.)break;}return bg;}
