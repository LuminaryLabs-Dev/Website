// Coriolis Chart — stylized rotating pressure-field atlas, not a weather model.
void mainImage(out vec4 color,in vec2 px){
 vec2 p=uvp(px);float t=uTime*.17;vec3 c=vec3(.026,.067,.092);float aa=2./min(uResolution.x,uResolution.y);
 vec2 q=p-vec2(.25*sin(t),.17*cos(t));float r=length(q),a=r<.00001?0.:atan(q.y,q.x);
 float f=r+smoothstep(.04,.25,r)*(.085*sin(4.*a-r*8.+t)+.06*sin(7.*a+r*3.-t));float land=fb(p*2.2+vec2(3,7));
 c=mix(c,vec3(.12,.23,.22),smoothstep(.48,.57,land));c+=vec3(.19,.28,.22)*exp(-abs(land-.52)*85.);
 float grid=min(abs(fract(p.x*5.+.5)-.5),abs(fract(p.y*5.+.5)-.5));c+=vec3(.045,.085,.10)*(1.-smoothstep(aa*1.5,aa*3.,grid));
 float contour=abs(fract(f*6.+.5)-.5);vec3 ink=mix(vec3(.18,.84,.79),vec3(.98,.56,.20),exp(-r*r*2.));c+=ink*(1.-smoothstep(.018,.045,contour))*.85*smoothstep(.07,.19,r);
 float trace=abs(sin(5.*a+10.*log(max(.055,r))-t*2.));float fade=smoothstep(.08,.22,r)*exp(-r*r*.65);c+=vec3(.70,.87,.89)*(1.-smoothstep(.025,.1,trace))*fade*(.2+.55*pow(.5+.5*cos(r*18.-t*4.),5.));
 c+=vec3(.95,.57,.22)*exp(-r*16.);c+=vec3(.75,.55,.25)*exp(-abs(r-.10)*85.)*.55;c*=.83+.17*exp(-dot(p,p)*.5);color=vec4(clamp(c,0.,1.),1.);
}
