// Knife-Edge Fresnel — numerical Cornu-integral approximation of edge diffraction.
vec2 edgeFresnel(float x){float h=x/32.;vec2 v=vec2(0);for(int i=0;i<32;i++){float s=(float(i)+.5)*h;float a=1.57079632679*s*s;v+=vec2(cos(a),sin(a))*h;}return v;}
void mainImage(out vec4 color,in vec2 px){
 vec2 p=uvp(px);float t=uTime*.3;float x=p.x+.22*sin(t)-.23*p.y;float u=clamp(x*(3.8+.6*cos(t)),-4.,4.);vec3 c=vec3(0);for(int i=0;i<3;i++){float k=float(i);vec2 v=edgeFresnel(clamp(u*(.88+k*.12),-4.,4.));float I=.5*dot(v+.5,v+.5);c[i]=I;}
 vec3 ink=pow(max(c,vec3(0)),vec3(1.5))*vec3(1.05,.88,.65);float slit=exp(-abs(x)*170.);ink+=vec3(.18,.37,.55)*slit;float grid=min(abs(fract(p.x*4.+.5)-.5),abs(fract(p.y*4.+.5)-.5));ink+=vec3(.03,.075,.09)*exp(-grid*95.);ink*=.74+.26*exp(-p.y*p.y*.65);if(p.y<-.48){float v=clamp((p.x+.22*sin(t)+.15)*(3.8+.6*cos(t)),-4.,4.);vec2 z=edgeFresnel(v);float intensity=.5*dot(z+.5,z+.5);float plot=abs(p.y-(-.89+.29*intensity));ink=mix(vec3(.013,.025,.034),vec3(.05,.10,.13),exp(-grid*90.));ink+=vec3(.22,.78,.83)*exp(-plot*125.);ink+=vec3(.20,.35,.40)*exp(-abs(p.y+.48)*160.);}color=vec4(tone(ink),1.);
}
