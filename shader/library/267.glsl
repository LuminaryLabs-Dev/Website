// Seed Pod Helix: analytic shaded spheres arranged on a twisting botanical stem.
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float t=uTime*.28;vec3 c=mix(vec3(.013,.035,.028),vec3(.10,.19,.12),exp(-dot(p,p)*1.1));float best=-10.;
 for(int i=0;i<24;i++){float j=float(i),y=-.81+j*.071;float a=j*.83+t;float taper=sin(PI*(j+.5)/24.);vec3 center=vec3(.43*taper*cos(a),y,.42*taper*sin(a));float radius=.115+.085*taper;vec2 d=rot(.32*cos(a))*(p-center.xy)/radius;d.x*=1.18;d.y*=.81;float r2=dot(d,d);if(r2<1.){float z=sqrt(max(0.,1.-r2));float depth=center.z+z*radius;if(depth>best){best=depth;vec2 xy=rot(-.32*cos(a))*(d*vec2(1.18,.81));vec3 n=normalize(vec3(xy,z));float groove=.5+.5*cos(8.*atan(d.y,d.x+1e-6)+4.*z);float skin=noise2(d*22.+j);vec3 base=mix(vec3(.075,.20,.065),vec3(.63,.30,.075),.25+.48*groove+.2*taper);c=studio(base*(.82+.18*skin),.02,.72,n,vec3(0,0,1));c*=.82+.18*groove;}}}
 float stalk=abs(p.x-.025*sin(p.y*5.+t));c*=best<-.5?1.-.30*exp(-pow(abs(p.x+.13)*4.,2.)-p.y*p.y):1.;float mask=(1.-smoothstep(.013,.025,stalk))*smoothstep(-.99,-.87,p.y)*(1.-smoothstep(.78,.94,p.y));if(best<-.5)c=mix(c,vec3(.28,.39,.12),mask);color=vec4(tone(c),1.);
}
