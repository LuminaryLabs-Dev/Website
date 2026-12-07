// Axial section of a cone and two tangent Dandelin spheres.
float dsStroke(float d,float aa){return 1.-smoothstep(.004,.004+aa,abs(d));}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float aa=2./min(uResolution.x,uResolution.y);p=p*1.65+vec2(0,1.25);aa*=1.65;float k=.58,h=.64,m=.25+.12*sin(uTime*.35),s=k/sqrt(1.+k*k),a=s*sqrt(1.+m*m);
 float y1=h/(1.+a),y2=h/(1.-a),r1=s*y1,r2=s*y2;
 vec3 c=vec3(.035,.063,.10)+.045*exp(-dot(p-vec2(0,1.2),p-vec2(0,1.2)));float cone=abs(p.x)-k*p.y;c+=vec3(.025,.11,.14)*step(cone,0.)*step(0.,p.y);
 c+=vec3(.18,.48,.55)*dsStroke(cone,aa)*step(0.,p.y);
 float d1=length(p-vec2(0,y1))-r1,d2=length(p-vec2(0,y2))-r2;
 vec2 v1=(p-vec2(0,y1))/r1,v2=(p-vec2(0,y2))/r2;float light1=.35+.65*sqrt(max(0.,1.-dot(v1,v1))),light2=.35+.65*sqrt(max(0.,1.-dot(v2,v2)));c=mix(c,vec3(.85,.43,.13)*light1,1.-smoothstep(-aa,aa,d1));c=mix(c,vec3(.17,.62,.78)*light2,1.-smoothstep(-aa,aa,d2));
 c+=vec3(.58,.60,.36)*(dsStroke(d1,aa)+dsStroke(d2,aa));
 c+=vec3(.95,.76,.31)*dsStroke((p.y-h-m*p.x)/sqrt(1.+m*m),aa);
 vec2 normal=normalize(vec2(-m,1));vec2 f1=vec2(0,y1)+normal*r1,f2=vec2(0,y2)-normal*r2;
 c+=vec3(.95,.65,.22)*(exp(-length(p-f1)*38.)+exp(-length(p-f2)*38.));
 c+=vec3(.10,.18,.22)*dsStroke(p.x,aa)*step(0.,p.y)*step(p.y,2.6);color=vec4(clamp(c,0.,1.),1.);
}
