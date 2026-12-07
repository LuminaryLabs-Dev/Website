// Blue secretions follow individual swimmers drifting through a dark current.
float osG(float d,float r){return exp(-d*d/(r*r));}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float t=uTime;
 float mist=fb(p*2.2+vec2(.025*t,0.));float v=exp(-1.3*dot(p-vec2(-.45,.35),p-vec2(-.45,.35)));
 vec3 c=vec3(.001,.004,.012)+vec3(.007,.041,.060)*v*(.4+.8*mist);
 for(int layer=0;layer<3;layer++){
  float z=float(layer),s=2.1+z*2.6;vec2 q=rot(.25)*p*s+vec2(.16*t/(1.+z),-.07*t)+z*13.;vec2 cell=floor(q),f=fract(q)-.5;
  float h=h2(cell+7.2),k=h2(cell+32.3),r=h2(cell-12.1);vec2 base=vec2(h,k)*.30-.15;
  float phase=t*(.7+.5*k)+h*6.28318;vec2 dir=vec2(cos(.4+phase*.16),sin(.4+phase*.16));vec2 ortho=vec2(-dir.y,dir.x);
  vec2 d=f-base-.08*dir;float x=dot(d,dir),y=dot(d,ortho);float len=.20+.08*r;
  float u=sat(-x/len);float bend=.055*sin(u*3.14+phase*.65)*u;float near=abs(y-bend);float win=(1.-smoothstep(-.008,.012,x))*smoothstep(-len-.02,-len+.025,x);
  float pulse=.2+.8*pow(.5+.5*cos(phase-u*8.),3.);float dots=.32+.68*pow(.5+.5*cos(u*22.-phase),5.);
  float w=.015+.024*u;float trail=osG(near,w)*win*exp(-u*2.)*pulse*dots;
  float core=osG(length(d),.015);float halo=osG(length(d),.060)*.11;
  float mask=step(.32,r)*(.32+.68*smoothstep(.15,.65,mist));
  c+=mask*(vec3(.02,.42,1.2)*trail*2.2+vec3(.3,1.5,1.9)*core+vec3(.015,.21,.42)*halo)*(.66/(1.+z*.85));
 }
 // A handful of nearby swimmers leave larger curved trains of glowing beads.
 for(int i=0;i<4;i++){
  float k=float(i);vec2 center=vec2(-.58+.37*k,-.39+.29*k)+vec2(.16*sin(t*.24+k*2.4),.10*cos(t*.31+k*1.8));
  float a=.30+.46*sin(t*.29+k*1.9);vec2 dr=vec2(cos(a),sin(a));vec2 v=p-center;float x=dot(v,dr),y=dot(v,vec2(-dr.y,dr.x));float ln=.24+.07*mod(k,2.);
  float u=sat(-x/ln);float bend=.11*u*u*sin(t*.46+k);float near=abs(y-bend);float win=(1.-smoothstep(-.008,.012,x))*smoothstep(-ln-.035,-ln+.015,x);
  float flash=.25+.75*pow(.5+.5*cos(t*1.8-u*8.+k*2.),2.);float beads=.24+.76*pow(.5+.5*cos(u*29.-t*1.8),4.);
  float tail=osG(near,.011+.018*u)*win*exp(-u*1.5)*beads*flash;float glow=osG(near,.040+.025*u)*win*exp(-u*2.)*.12;
  float head=osG(length(v),.012);float halo=osG(length(v),.060)*.15;
  c+=vec3(.025,.48,1.5)*tail*2.3+vec3(.02,.38,.65)*glow+vec3(.65,2.0,2.2)*head+vec3(.035,.35,.68)*halo;
 }
 color=vec4(tone(c),1.);
}
