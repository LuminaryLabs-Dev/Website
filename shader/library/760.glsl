float gs(float a,float m,float n){float v=pow(abs(cos(m*a*.25)),1.3)+pow(abs(sin(m*a*.25)),1.3);return pow(max(v,.0001),-1./n);}
void mainImage(out vec4 color,in vec2 px){
 vec2 p=uvp(px);float r=length(p),a=atan(p.y,p.x+1.e-7);vec3 c=vec3(.004,.013,.019)*(1.+.4*fb(p*8.));float aa=2./min(uResolution.x,uResolution.y);
 for(int i=0;i<7;i++){float k=6.-float(i),ang=a+uTime*.07*(1.+k*.15);float rad=(.16+.113*k)*gs(ang,6.+2.*mod(k,3.),.65+.12*k);float d=r-rad;float fill=1.-smoothstep(-aa,aa,d);vec3 hue=mix(vec3(.025,.42,.37),vec3(.80,.25,.045),k/6.);
 float shadow=exp(-abs(d-.022)*45.);c*=1.-.33*shadow;float shade=.26+.46*sat(.5+.5*cos(a*3.+k*.8))+.28*sat(r/rad);float veins=.92+.08*cos(ang*(12.+2.*k));c=mix(c,hue*shade*veins,fill);float lip=1.-smoothstep(.004,.004+aa,abs(d));c+=mix(hue,vec3(.9,.65,.32),.3)*lip*.9;}
 c+=vec3(.24,.10,.025)*exp(-r*r*90.);color=vec4(tone(c),1.);
}
