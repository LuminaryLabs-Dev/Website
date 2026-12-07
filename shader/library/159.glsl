float shY33(vec3 n){return n.z*(3.*n.x*n.x-n.z*n.z);}
float shHarmonic(vec3 n){return shY33(n)*(1.0+1.25*n.y*n.y);}
float shSmoothAbs(float x){return sqrt(x*x+.000064)-.008;}
float shBreath(float time){return 1.+.016*sin(time*.62)+.004*sin(time*1.24+.7);}
float shField(vec3 p,float breath){float r=length(p);vec3 n=p/max(r,.0001);return r-(.22+.70*shSmoothAbs(shHarmonic(n))*breath);}
vec3 shNormal(vec3 p,float breath){float r2=max(dot(p,p),.0001),r=sqrt(r2);vec3 n=p/max(r,.0001);float h=shY33(n),g=1.0+1.25*n.y*n.y;float P=p.z*(3.*p.x*p.x-p.z*p.z);vec3 gradP=vec3(6.*p.x*p.z,0.,3.*(p.x*p.x-p.z*p.z));vec3 gradY=gradP/(r2*r)-3.*P*p/(r2*r2*r);vec3 gradG=2.5*n.y*(vec3(0.,1.,0.)-n.y*n)/max(r,.0001);float H=h*g;vec3 gradH=g*gradY+h*gradG;return normalize(n-.70*breath*(H/sqrt(H*H+.000064))*gradH);}
vec3 shBackdrop(vec2 p){float r=length(p),a=atan(p.y,p.x),pulse=uTime*.28;vec3 c=vec3(.0015,.0035,.010)+vec3(.006,.017,.030)*exp(-r*r*.72);float di=(r-(.855+.006*sin(pulse)))/.006,do_= (r-(.955+.004*cos(pulse*.73)))/.009;float inner=exp(-di*di),outer=exp(-do_*do_);float sector=abs(fract(a*36./(2.*PI)+.5)-.5);float ticks=(1.-smoothstep(.02,.052,sector))*(.62+.38*cos(pulse+a*3.));c+=inner*vec3(.016,.10,.14)+outer*vec3(.045,.03,.018);c+=outer*ticks*vec3(.035,.062,.078);return c;}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);vec3 ro=vec3(0.,0.,3.),rd=normalize(vec3(p*.34,-1.));
 float tilt=.68+.028*sin(uTime*.24),precession=.026*sin(uTime*.31);ro.yz=rot(tilt)*ro.yz;rd.yz=rot(tilt)*rd.yz;ro.xz=rot(uTime*.17)*ro.xz;rd.xz=rot(uTime*.17)*rd.xz;ro.xy=rot(precession)*ro.xy;rd.xy=rot(precession)*rd.xy;
 float breath=shBreath(uTime);float nearT=sphereHit(ro,rd,1.12),farT=-2.*dot(ro,rd)-nearT,t=0.;bool hit=false;
 if(nearT>0.){float steps=mix(52.,68.,step(.5,uQuality)),prevT=nearT;for(int i=1;i<=68;i++){if(float(i)>steps)break;float sampleT=mix(nearT,farT,float(i)/steps);if(shField(ro+rd*sampleT,breath)<0.){float a=prevT,b=sampleT;for(int j=0;j<10;j++){float m=.5*(a+b);if(shField(ro+rd*m,breath)>0.)a=m;else b=m;}t=.5*(a+b);hit=true;break;}prevT=sampleT;}}
 vec3 c;
 if(hit){vec3 q=ro+rd*t,n=shNormal(q,breath);float h=shHarmonic(normalize(q)),ah=abs(h);float polarity=smoothstep(-.035,.035,h);vec3 base=mix(vec3(.008,.29,.52),vec3(.96,.145,.022),polarity);float phi=atan(q.z,q.x);float phase=ah*13.+.12*sin(3.*phi+uTime*.16);float aa=max(.0025,fwidth(phase)*.92);float contour=1.-smoothstep(aa,aa*2.,abs(fract(phase)-.5));float meridian=1.-smoothstep(.03,.12,abs(sin(phi*12.)));float nodal=1.-smoothstep(.008,.05,ah);float film=.5+.5*cos(9.*dot(n,normalize(vec3(.4,.7,.6)))+3.*h+uTime*.22);vec3 iridescence=mix(vec3(.015,.42,.62),vec3(.44,.13,.72),film);base=mix(base,iridescence,.085*(1.-ah));base=mix(base,vec3(.29,.82,.79),contour*.14);base=mix(base,vec3(.018,.075,.12),meridian*.03);base*=.97+.03*cos(10.*ah+uTime*.10);c=studio(base,.32,.205,n,-rd);float rim=pow(1.-sat(dot(n,-rd)),4.);c+=base*.06*rim+vec3(.018,.18,.25)*nodal*.24+vec3(.04,.13,.16)*contour*.045;}
 else c=shBackdrop(p);
 color=vec4(tone(c),1.);
}
