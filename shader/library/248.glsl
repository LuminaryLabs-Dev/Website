// Cylindrical mirror with an analytic reflection of a patterned surrounding floor.
vec3 printFloor(vec2 p,float t){float r=length(p),a=atan(p.y,p.x);float v=sin(5.*a+2.6*r-t);vec3 c=mix(vec3(.018,.19,.23),vec3(.78,.22,.09),smoothstep(-.1,.1,v));c*=.91+.09*noise2(p*65.);c=mix(c,vec3(.93,.76,.41),exp(-abs(v)*19.));c=mix(c,vec3(.72,.56,.28),exp(-abs(r-2.26)*100.)*.7);return mix(c,vec3(.08,.09,.105),smoothstep(2.3,2.65,r));}
void mainImage(out vec4 color,in vec2 px){
 vec2 p=uvp(px);vec3 ro=vec3(0.,2.4,4.3),fw=normalize(vec3(0.,.65,0.)-ro),rt=normalize(cross(fw,vec3(0.,1.,0.))),up=cross(rt,fw),rd=normalize(fw*2.65+rt*p.x+up*p.y);float t=uTime*.16;
 float floorT=-ro.y/min(-.0001,rd.y);vec3 f=ro+rd*floorT,c=printFloor(f.xz,t)*(.72+.28*exp(-length(f.xz)*.4));c=mix(vec3(.035,.044,.06),c,1.-smoothstep(-.19,-.025,rd.y));c*=.83+.17*exp(-length(f.xz)*.13);
 float r=.62,A=dot(rd.xz,rd.xz),B=dot(ro.xz,rd.xz),C=dot(ro.xz,ro.xz)-r*r,disc=B*B-A*C;
 float z=disc>=0.?(-B-sqrt(max(disc,0.)))/max(A,.0001):-1.;vec3 hit=ro+rd*z;
 if(z>0.&&z<floorT&&hit.y>=0.&&hit.y<=1.56){vec3 n=normalize(vec3(hit.x,0.,hit.z)),rr=reflect(rd,n);float k=-hit.y/min(-.0001,rr.y);c=rr.y<0.?printFloor((hit+rr*k).xz,t):vec3(.11,.15,.20);c*=.88;c+=vec3(.16,.20,.24)*pow(1.-sat(dot(-rd,n)),3.);c+=vec3(.58,.64,.69)*exp(-pow(abs(n.x+.45)*18.,2.))*.38;}
 float top=(1.56-ro.y)/min(-.0001,rd.y);vec3 h=ro+rd*top;if(top>0.&&top<floorT&&length(h.xz)<r&&(z<0.||top<z||hit.y>1.56)){c=vec3(.22,.27,.30)+.25*exp(-abs(h.x+.12)*12.)+.14*exp(-abs(length(h.xz)-r+.013)*90.);}
 color=vec4(clamp(c,0.,1.),1.);
}
