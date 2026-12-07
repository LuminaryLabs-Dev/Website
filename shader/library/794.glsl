// Original procedural suspended straw mobile, perspective-projected octahedra.
vec3 hmSpin(vec3 p,float a){p.xz=rot(a)*p.xz;p.yz=rot(.22)*p.yz;return p;}
vec2 hmProject(vec3 p){return p.xy/(1.+.24*p.z);}
float hmLine(vec2 p,vec3 a,vec3 b,float w,float aa){return 1.-smoothstep(w,w+aa,seg(p,hmProject(a),hmProject(b)));}
void mainImage(out vec4 color,in vec2 px){
 vec2 p=uvp(px);float aa=2./min(uResolution.x,uResolution.y);float t=uTime*.17;vec3 c=mix(vec3(.018,.035,.044),vec3(.23,.29,.27),exp(-dot(p,p)*1.7));
 c+=.018*noise2(p*18.);vec3 gold=vec3(.92,.66,.32); float canopy=abs(p.y-.80+.045*cos(p.x*4.)); c=mix(c,vec3(.55,.35,.14),.6*(1.-smoothstep(.006,.006+aa,canopy))*(1.-smoothstep(.63,.65,abs(p.x))));
 for(int j=0;j<4;j++){
  float k=float(j);float a=t*(1.+.1*k)+k*1.256637;vec3 o=j==0?vec3(0.,.2,0.):vec3((k-2.)*.57+.035*sin(a),-.39+.045*cos(a),.13*sin(a));float s=j==0?.40:.215;
  vec3 top=o+hmSpin(vec3(0,s*1.25,0),a),bot=o+hmSpin(vec3(0,-s*1.25,0),a);
  float line=0.,rim=0.;for(int i=0;i<4;i++){float b=float(i)*PI*.5;vec3 v=o+hmSpin(vec3(cos(b)*s,0,sin(b)*s),a);vec3 n=o+hmSpin(vec3(cos(b+PI*.5)*s,0,sin(b+PI*.5)*s),a);line=max(line,max(hmLine(p,top,v,.006,aa),max(hmLine(p,bot,v,.006,aa),hmLine(p,v,n,.006,aa))));rim=max(rim,hmLine(p,top,v,.0015,aa));}
  c=mix(c,vec3(.06,.09,.075),.55*(1.-smoothstep(.12,.38,length(p-hmProject(o)-vec2(.05,-.03)))));c=mix(c,gold*(.69+.22*cos(a)),line);c+=rim*.26;vec2 q=hmProject(top);float thread=1.-smoothstep(.001,.001+aa,seg(p,q,vec2(q.x,.80-.045*cos(q.x*4.))));c=mix(c,gold*.45,thread*.55);
 }
 color=vec4(clamp(c,0.,1.),1.);
}
