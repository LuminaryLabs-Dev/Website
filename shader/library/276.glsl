// Bessel beam: angular-spectrum quadrature, illustrative scalar optics.
#define REV 3
float beam(vec2 q,float k){float s=0.;for(int j=0;j<48;j++){float a=6.2831853*(float(j)+.5)/48.;s+=cos(k*length(q)*cos(a));}return s/48.;}
void mainImage(out vec4 color,in vec2 pixel){vec2 p=uvp(pixel);float t=uTime*.45;vec2 q=p-vec2(.18*sin(t),.12*cos(t));float k=27.+4.*sin(t*.7);float b=beam(q,k),b2=beam(q,k*1.13);float r=length(q);float v=b*b*exp(-r*r*1.6);vec3 c=vec3(.012,.02,.043)+vec3(.035,1.2,1.65)*pow(v,.50)+vec3(1.3,.25,.035)*pow(b2*b2*exp(-r*r*2.),.8)*(.5+.5*sin(t));
#if REV >= 2
c+=vec3(.06,.16,.22)*exp(-abs(r-.82)*110.);float grid=min(abs(fract(p.x*8.+.5)-.5),abs(fract(p.y*8.+.5)-.5));c+=vec3(.025,.045,.065)*(1.-smoothstep(.008,.025,grid))*exp(-r*r*1.5);
#endif
#if REV >= 3
c+=vec3(.18,.35,.4)*exp(-r*r*70.);c*=.55+.45*exp(-dot(p,p)*.45);
#endif
color=vec4(tone(c),1.);}
