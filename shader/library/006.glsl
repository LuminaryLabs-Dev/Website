float anisoLambda(vec3 w,vec3 n,vec3 t,vec3 b,float ax,float ay){float nw=max(.001,dot(n,w));float tx=dot(t,w)*ax,by=dot(b,w)*ay;return .5*(sqrt(1.+(tx*tx+by*by)/(nw*nw))-1.);}
vec3 anisoLight(vec3 base,float metal,float rough,float anisotropy,vec3 n,vec3 v,vec3 l,vec3 radiance,vec3 t,vec3 b){
 vec3 h=normalize(v+l+vec3(.00001));float nl=sat(dot(n,l)),nv=max(.001,sat(dot(n,v))),nh=sat(dot(n,h)),vh=sat(dot(v,h));
 float alpha=max(.045,rough);alpha*=alpha;float aspect=sqrt(max(.14,1.-.86*anisotropy));float ax=max(.024,alpha/aspect),ay=max(.024,alpha*aspect);
 float q=pow(dot(t,h)/ax,2.)+pow(dot(b,h)/ay,2.)+nh*nh;float D=1./max(.001,PI*ax*ay*q*q);
 float G=1./(1.+anisoLambda(v,n,t,b,ax,ay)+anisoLambda(l,n,t,b,ax,ay));vec3 F=fresnel(vh,mix(vec3(.04),base,metal));
 return ((1.-F)*(1.-metal)*base/PI+D*G*F/max(.004,4.*nv*nl))*nl*radiance;
}
vec3 material(vec3 p,vec3 n,vec3 v){
 float theta=atan(p.z,p.x),ay=abs(p.y),rot=uTime*.25,cr=cos(rot),sr=sin(rot);
 vec3 lt=normalize(vec3(-p.z,0.,p.x)+vec3(.0001,0.,0.));vec3 tangent=normalize(vec3(cr*lt.x+sr*lt.z,lt.y,-sr*lt.x+cr*lt.z));vec3 bitangent=normalize(cross(n,tangent));
 // Multi-scale turning: broad lathe cuts, finer finishing passes and directional grain.
 float phase=148.*p.y+4.7*sin(theta*4.+.95*sin(p.y*8.))+1.15*sin(theta*10.-p.y*19.);
 float turn=.5+.5*sin(phase);float ridge=smoothstep(.30,.48,abs(turn-.5));
 float finePhase=286.*p.y+3.1*sin(theta*7.+p.y*3.5);float fine=sin(finePhase);
 float grain=fb(vec2(theta*3.2,p.y*12.));float scratch=noise2(vec2(theta*42.,p.y*128.));float brush=.5+.5*sin(theta*310.+sin(p.y*38.)*3.2);
 // Precision collars, a narrow inspection seam and shallow engraved index marks.
 float collar=exp(-pow((ay-.345)/.021,2.));float collarEdge=exp(-pow((ay-.345)/.005,2.));float equator=exp(-pow(p.y/.018,2.));
 float sector=fract((theta+PI)*36./(2.*PI));float tick=1.-smoothstep(.055,.13,min(sector,1.-sector));float indexMark=tick*collar;
 float oxideBand=exp(-pow((ay-(.465+.012*sin(theta*2.)))/.03,2.));float oxideInner=exp(-pow((ay-.118)/.02,2.));
 vec3 titanium=mix(vec3(.32,.42,.52),vec3(.82,.89,.95),.56+.25*ridge);
 vec3 temper=mix(vec3(.18,.42,.62),vec3(.72,.48,.29),.5+.5*sin(theta*2.6+ay*13.));
 vec3 base=mix(titanium,temper,sat(oxideBand*.52+oxideInner*.26));
 base=mix(base,vec3(.105,.17,.24),indexMark*.48+equator*.15);
 base=mix(base,vec3(.88,.93,.98),collarEdge*.34);
 base*=.985+.045*(grain-.5)+.022*(scratch-.5)+.014*(brush-.5);
 float rough=clamp(.115+.09*(1.-ridge)+.05*grain+.024*scratch+.014*abs(fine),.075,.32);
 float metal=.982,anisotropy=.78;
 float slope=cos(phase)*.026+cos(finePhase)*.005+sin(theta*5.+p.y*16.)*.004;
 n=normalize(n+bitangent*slope+tangent*(cos(theta*3.+p.y*8.)*.004));
 vec3 c=anisoLight(base,metal,rough,anisotropy,n,v,normalize(vec3(-.62,.78,1.)),vec3(6.2,5.9,5.4),tangent,bitangent);
 c+=anisoLight(base,metal,rough,anisotropy,n,v,normalize(vec3(.18,-.82,-.48)),vec3(3.3,1.7,1.05),tangent,bitangent);
 float sweep=uTime*.145;vec3 inspection=normalize(vec3(.82*cos(sweep),.32+.10*sin(sweep*1.35),.82*sin(sweep)));
 c+=anisoLight(base,metal,rough*.92,anisotropy,n,v,inspection,vec3(3.1,3.8,5.5),tangent,bitangent);
 vec3 r=reflect(-v,n);float upper=exp(-pow((r.y-.42)/.24,2.));float lower=exp(-pow((r.y+.56)/.3,2.));float side=exp(-pow(r.x/.22,2.));
 vec3 env=vec3(.075,.095,.125)+upper*vec3(.72,.83,.98)+lower*vec3(.40,.23,.15)+side*vec3(.12,.24,.36);
 c+=fresnel(sat(dot(n,v)),mix(vec3(.04),base,metal))*env*(1.-rough*.46);
 float rim=pow(1.-sat(dot(n,v)),4.);c+=vec3(.14,.28,.42)*rim*(.10+.045*sin(uTime*.17+theta*2.));
 return c;
}
void mainImage(out vec4 color,in vec2 px){vec3 n=normalize(vNormal),v=normalize(vec3(0,0,3.5)-vPosition);color=vec4(tone(material(vObject,n,v)),1.);}
