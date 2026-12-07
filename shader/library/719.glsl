// Lamé apertures: nested superellipses with time-varying exponent and angular offsets.
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float t=uTime*.34;float r=length(p);vec3 c=mix(vec3(.012,.018,.039),vec3(.045,.035,.060),exp(-r*r));float aa=2./min(uResolution.x,uResolution.y);
 for(int i=11;i>=0;i--){float k=float(i);vec2 q=rot(.12*k+.14*sin(t+k*.25))*p;float n=2.1+2.8*(.5+.5*sin(t*.6+k*.19));float d=pow(pow(abs(q.x),n)+pow(abs(q.y),n),1./n);float radius=.065+k*.059;float edge=d-radius;float fill=1.-smoothstep(-aa,aa,edge);float line=1.-smoothstep(.001,.001+aa,abs(edge));vec3 ink=mix(vec3(.97,.32,.10),vec3(.12,.67,.88),k/11.);float ang=atan(q.y,q.x+.000001);float light=.55+.45*cos(ang-1.8);float bevel=exp(-abs(edge+.015)*90.);float shade=exp(-abs(edge+.045)*70.);vec3 band=ink*(.14+.32*light+.17*bevel)-ink*.06*shade+vec3(.024,.016,.030);c=mix(c,band,fill);c=mix(c,ink*(.42+.58*light),line);}
 float a=atan(p.y,p.x+.000001);float rim=1.-smoothstep(.001,.001+aa,abs(r-.88));float tick=(1.-smoothstep(.07,.13,abs(sin(a*24.))))*(1.-smoothstep(.012,.020,abs(r-.90)));c+=vec3(.09,.15,.21)*(rim*.45+tick);c*=.78+.22*exp(-r*r);color=vec4(clamp(c,0.,1.),1.);
}
