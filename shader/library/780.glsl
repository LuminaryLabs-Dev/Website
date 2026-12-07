// Roman surface: bounded quartic x²y²+y²z²+z²x²=xyz.
float rsF(vec3 p){vec3 a=p*p;return a.x*a.y+a.y*a.z+a.z*a.x-p.x*p.y*p.z;}
vec3 rsN(vec3 p){vec3 a=p*p;return vec3(2.*p.x*(a.y+a.z)-p.y*p.z,2.*p.y*(a.x+a.z)-p.x*p.z,2.*p.z*(a.x+a.y)-p.x*p.y);}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float a=.67+uTime*.16;vec3 ro=vec3(1.5*cos(a),1.05,1.5*sin(a));vec3 f=normalize(-ro),r=normalize(cross(f,vec3(0,1,0))),up=cross(r,f),rd=normalize(f+.35*(p.x*r+p.y*up));
 vec3 c=vec3(.018,.028,.045)+.075*exp(-dot(p,p)*1.5);c-=.018*exp(-dot((p-vec2(0,-.66))*vec2(2.,12.),(p-vec2(0,-.66))*vec2(2.,12.)));float b=dot(ro,rd),d=b*b-dot(ro,ro)+.65*.65;
 if(d>0.){float lo=-b-sqrt(d),hi=-b+sqrt(d),prev=rsF(ro+lo*rd);int steps=uQuality>.75?256:192;float dt=(hi-lo)/float(steps);bool hit=false;float root=lo;
 for(int i=1;i<=256;i++){if(i>steps)break;float z=lo+float(i)*dt;float v=rsF(ro+z*rd);if(v*prev<0.){float x=z-dt,y=z;for(int k=0;k<9;k++){float m=(x+y)*.5;if(rsF(ro+m*rd)*prev>0.)x=m;else y=m;}root=(x+y)*.5;hit=true;break;}prev=v;}
 if(hit){vec3 q=ro+root*rd,n=normalize(rsN(q)+vec3(1e-7));if(dot(n,-rd)<0.)n=-n;vec3 base=mix(vec3(.09,.37,.42),vec3(.82,.43,.12),smoothstep(-.06,.06,q.y));c=tone(studio(base,.74,.29,n,-rd));float line=1.-smoothstep(.04,.13,abs(fract((q.x+q.y+q.z)*13.)-.5));c=mix(c,c*.80,line*.22);float ridge=1.-smoothstep(.001,.018,length(rsN(q)));c=mix(c,vec3(.78,.56,.28),ridge*.18);}}
 color=vec4(c,1.);
}
