// Suspended Meniscus: axisymmetric hanging-drop profile and optical approximation.
float dmStripe(vec2 p){return .5+.5*cos(21.*p.x+3.*sin(p.y*4.));}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float t=uTime*.7;float aa=2./min(uResolution.x,uResolution.y);
 vec3 bg=mix(vec3(.015,.033,.045),vec3(.17,.29,.30),exp(-dot(p,p)*.9));
 bg+=vec3(.12,.09,.055)*pow(dmStripe(p),14.)*.13;
 float y=(p.y+.67)/1.19;float v=clamp(y,0.,1.);float w=.60*sqrt(max(0.,sin(PI*v)))*(1.-.63*v)+.065*v;
 float x=p.x-.045*sin(t)*(1.-v);float d=max(abs(x)-w,max(-y,y-1.));
 float mask=1.-smoothstep(-aa,aa,d);float nx=clamp(x/max(w,.001),-1.,1.);float nz=sqrt(max(0.,1.-nx*nx));
 vec3 n=normalize(vec3(nx,-.42*cos(PI*v),nz));vec2 rp=p-n.xy*.32;vec3 glass=mix(vec3(.025,.17,.20),vec3(.44,.84,.86),dmStripe(rp)*.56);
 float fr=pow(1.-max(n.z,0.),3.);glass=mix(glass,vec3(.8,.95,.88),fr*.78);
 glass+=vec3(.65,.78,.75)*pow(max(dot(n,normalize(vec3(-.5,.4,1.))),0.),48.);
 vec3 c=mix(bg,glass,mask);float tip=max(abs(p.x)-.105,abs(p.y-.65)-.16); float metal=.45+.55*pow(.5+.5*cos(p.x*26.),4.); metal*=.86+.14*cos(p.y*100.); c=mix(c,vec3(.58,.43,.22)*metal,1.-smoothstep(-aa,aa,tip)); c+=vec3(.10,.14,.12)*exp(-dot(p-vec2(-.45,.3),p-vec2(-.45,.3))*4.)*(1.-mask);
 color=vec4(c,1.);
}
