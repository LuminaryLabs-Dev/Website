// Rudin-Shapiro binary-phase diffraction: P'=P+z^n Q, Q'=P-z^n Q.
vec2 rsMul(vec2 a,vec2 b){return vec2(a.x*b.x-a.y*b.y,a.x*b.y+a.y*b.x);}
float rsPower(float angle){vec2 p=vec2(1.,0.),q=p;float f=angle;for(int i=0;i<5;i++){vec2 z=vec2(cos(f),sin(f));vec2 v=rsMul(q,z);q=p-v;p=p+v;f*=2.;}return dot(p,p)/32.;}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);vec2 v=rot(.14*sin(uTime*.14))*p;float a=PI*.67;float r=length(v);
 vec3 i=vec3(rsPower(v.x*a*.91)*rsPower(v.y*a*.91),rsPower(v.x*a)*rsPower(v.y*a),rsPower(v.x*a*1.15)*rsPower(v.y*a*1.15));
 float aperture=exp(-r*r*1.45)*(1.-smoothstep(.88,.99,r));vec3 c=vec3(.003,.008,.015)+pow(max(i*.50,0.),vec3(1.45))*vec3(1.5,1.9,2.7)*aperture;
 c+=vec3(.055,.13,.18)*exp(-abs(r-.84)*190.)+vec3(.08,.16,.20)*exp(-abs(r-.89)*300.);
 float ang=atan(v.y,v.x+1e-7);float ticks=pow(.5+.5*cos(ang*36.),16.)*exp(-abs(r-.94)*130.);c+=vec3(.075,.13,.15)*ticks;
 float cross=min(abs(v.x),abs(v.y));c+=vec3(.025,.05,.06)*exp(-cross*200.)*smoothstep(.75,.90,r)*(1.-smoothstep(.90,1.,r));
 color=vec4(tone(c),1.);
}
