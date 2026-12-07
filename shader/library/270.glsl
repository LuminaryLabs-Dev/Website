// Dichroic Beam Splitter: illustrated wavelength-selective transmission and reflection.
float dbBeam(vec2 p,vec2 a,vec2 b,float t){float d=seg(p,a,b);float v=dot(p-a,normalize(b-a));return exp(-d*d*2400.)*(.75+.25*cos(v*23.-t*3.))+exp(-d*d*170.)*.10;}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float t=uTime*.55;vec3 c=vec3(.006,.013,.023)+vec3(.018,.032,.045)*exp(-dot(p,p)*.4);vec2 q=rot(-.785398)*p;float plate=max(abs(q.x)-.59,abs(q.y)-.047);float grid=min(abs(fract(p.x*8.+.5)-.5),abs(fract(p.y*8.+.5)-.5));c+=vec3(.008,.017,.023)*(1.-smoothstep(.015,.04,grid));
 vec2 hit=vec2(0.);c+=vec3(.62,.76,.94)*dbBeam(p,vec2(-1.85,0),hit,t);for(int i=0;i<9;i++){float j=float(i)/8.;vec3 spectral=clamp(vec3(1.5-abs(j*4.-3.),1.5-abs(j*4.-2.),1.5-abs(j*4.-1.)),0.,1.);float transmission=smoothstep(.38,.66,j+.12*sin(t*.65));vec2 endT=vec2(2.2,(j-.5)*.65);vec2 endR=vec2((j-.5)*.65,2.2);c+=spectral*dbBeam(p,hit,endT,t)*transmission*.65;c+=spectral*dbBeam(p,hit,endR,t)*(1.-transmission)*.65;}
 float slab=1.-smoothstep(-.003,.006,plate);vec3 glass=mix(vec3(.07,.36,.42),vec3(.8,.19,.45),.5+.5*sin(q.x*8.+t));c=mix(c,glass+c*.3,slab*.65);c+=vec3(.10,.38,.48)*exp(-abs(plate)*150.);c+=vec3(.8,.9,1.)*exp(-dot(p,p)*130.);c*=.78+.22*exp(-dot(p,p)*.22);color=vec4(tone(c),1.);
}
