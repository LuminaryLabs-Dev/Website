// Fractal Herbarium — three-scale branching botanical illustration.
float fhLine(vec2 p,vec2 a,vec2 b,float w,float aa){return 1.-smoothstep(w,w+aa,seg(p,a,b));}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float aa=2./min(uResolution.x,uResolution.y);float t=uTime*.2;vec2 q=rot(.11*sin(t))*p;q.x-=.14*q.y*q.y-.045;
 vec3 c=vec3(.015,.027,.026)+vec3(.05,.09,.062)*exp(-dot(p,p)*1.3);c+=.012*noise2(pixel*.35);float border=exp(-abs(max(abs(p.x)*.75,abs(p.y))-.92)*180.);c+=vec3(.13,.105,.04)*border;
 float stem=fhLine(q,vec2(0,-.84),vec2(0,.84),.007,aa),frond=0.,leaf=0.,vein=0.;
 for(int i=0;i<14;i++){float k=float(i)/13.;float y=-.68+1.38*k;float w=.52*sin(PI*(.13+.83*k));if(abs(q.y-y)>.27)continue;
 for(int j=0;j<2;j++){float s=j==0?-1.:1.;vec2 a=vec2(0,y),b=vec2(s*w,y+.15*(1.-k));frond=max(frond,fhLine(q,a,b,.004,aa));
 for(int n=1;n<=8;n++){float u=float(n)/9.;vec2 o=mix(a,b,u);float len=(.14*(1.-u)+.019)*(1.-.53*k);if(length(q-o)>len*1.6+.02)continue;for(int m=0;m<2;m++){float side=m==0?-1.:1.;vec2 e=o+vec2(s*len*.65,side*len);float l=seg(q,o,e);vec2 axis=e-o;float v0=clamp(dot(q-o,axis)/max(dot(axis,axis),1e-6),0.,1.);float width=len*(.05+.14*sin(PI*v0));leaf=max(leaf,1.-smoothstep(width,width+aa,l));vein=max(vein,fhLine(q,o,e,.0017,aa));for(int b0=1;b0<=3;b0++){float v=float(b0)/4.;vec2 z=mix(o,e,v);vec2 zz=z+vec2(s*len*.22,side*len*.12)*(1.-v);leaf=max(leaf,fhLine(q,z,zz,.002,aa));vec2 zz2=z+vec2(-s*len*.16,side*len*.10)*(1.-v);leaf=max(leaf,fhLine(q,z,zz2,.0015,aa));}}}}}
 c=mix(c,vec3(.18,.47,.20),leaf);c=mix(c,vec3(.67,.82,.32),vein*.75);c=mix(c,vec3(.62,.76,.30),frond);c=mix(c,vec3(.78,.65,.31),stem);color=vec4(clamp(c,0.,1.),1.);
}
