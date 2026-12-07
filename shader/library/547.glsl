// Original deterministic stroboscopic droplet train, not live audio or fluid simulation.
float dropMask(vec2 q,float aa){return 1.-smoothstep(1.-aa,1.+aa,dot(q,q));}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float aa=2./min(uResolution.x,uResolution.y);float b=uTime*uBpm/60.;vec3 c=vec3(.009,.018,.031)+.042*exp(-dot(p,p)*1.1);float guide=1.-smoothstep(.003,.009,abs(fract((p.y+.02)*6.)-.5));c+=.025*guide*exp(-abs(p.x)*2.);
 for(int j=0;j<3;j++){
 float k=float(j);float x=(k-1.)*.56;vec3 hue=mix(vec3(.10,.64,.96),vec3(.99,.52,.19),k*.5);float phase=b*(1.+k*.25);
 float jet=1.-smoothstep(.009,.018,abs(p.x-x-.018*sin(p.y*14.+phase)));c+=hue*.12*jet*step(.58,p.y)*step(p.y,.78);
 for(int i=0;i<6;i++){float f=fract((float(i)+.42)/6.+phase*.21);vec2 pos=vec2(x+.060*sin(6.*f+k)*f,.64-1.33*(.32*f+.68*f*f));vec2 scale=vec2(.053+.016*f,.072-.006*f);vec2 q=(p-pos)/scale;float r=dot(q,q);float mask=dropMask(q,aa*14.)*smoothstep(0.,.055,f)*(1.-smoothstep(.94,1.,f));float z=sqrt(max(0.,1.-r));vec3 n=normalize(vec3(q,z+1e-5));float light=pow(max(0.,dot(n,normalize(vec3(-.6,.5,1.)))),14.);float rim=pow(1.-z,2.);float internal=exp(-pow(abs(q.x-.16)*4.,2.)-pow(abs(q.y+.33)*7.,2.));float flash=.83+.17*cos(6.283185*phase);vec3 drop=hue*(.10+.48*z+1.15*rim+.75*internal)+vec3(light*1.18);c+=hue*.035*exp(-r*1.9)*smoothstep(0.,.055,f)*(1.-smoothstep(.94,1.,f));c=mix(c,drop*flash,mask);}
 vec2 n=p-vec2(x,.79);float nozzle=max(abs(n.x)-.115,abs(n.y)-.065);vec3 metal=vec3(.10,.17,.22)+.40*exp(-pow(abs(n.x*12.+.6),2.));c=mix(c,metal,1.-smoothstep(-aa,aa,nozzle));float aperture=max(abs(n.x)-.045,abs(n.y+.062)-.018);c=mix(c,vec3(.01,.02,.03),1.-smoothstep(-aa,aa,aperture));}
 float base=max(abs(p.x)-.77,abs(p.y+.84)-.027);c=mix(c,vec3(.09,.15,.18)+.10*exp(-p.x*p.x*4.),1.-smoothstep(-aa,aa,base));for(int j=0;j<3;j++){float x=(float(j)-1.)*.56;float rx=length((p-vec2(x,-.82))/vec2(.13,.019));c+=vec3(.08,.17,.22)*exp(-abs(rx-1.)*5.)*(.45+.55*beat(uBpm,1.+float(j)*.25));} color=vec4(clamp(c,0.,1.),1.);
}
