float handField(vec2 p){
 float d=length((p-vec2(.0,-.30))/vec2(.29,.34))-1.;d*=.27;
 d=min(d,seg(p,vec2(-.21,-.22),vec2(-.45,.08))-.095);
 d=min(d,seg(p,vec2(-.21,-.05),vec2(-.26,.46))-.075);
 d=min(d,seg(p,vec2(-.07,-.01),vec2(-.07,.65))-.078);
 d=min(d,seg(p,vec2(.075,-.025),vec2(.11,.55))-.072);
 d=min(d,seg(p,vec2(.21,-.10),vec2(.28,.36))-.065);
 d=min(d,seg(p,vec2(.015,-.50),vec2(.015,-.75))-.16);
 return d;
}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float pitch=.035;vec2 q=p/pitch;
 vec3 c=vec3(.018,.022,.03);float best=-1.;float pressure=.77+.23*sin(uTime*.55);
 for(int j=-7;j<=1;j++){
  vec2 cell=vec2(floor(q.x+.5),floor(q.y+.5)+float(j));vec2 world=cell*pitch;
  float height=(1.-smoothstep(-.025,.045,handField((world+vec2(0.,.035))*1.12)))*pressure;
  vec2 center=cell+vec2(.0,height*5.0);vec2 r=q-center;float rad=length(r);float shaft=seg(q,cell,center);if(shaft<.20 && height>.15 && height-.05>best){c=mix(vec3(.055,.065,.075),vec3(.37,.24,.12),height)*(.7+.3*cos(shaft*7.));best=height-.05;}
  if(rad<.45 && height>best){best=height;vec3 n=vec3(r/.45,sqrt(max(0.,1.-dot(r,r)/(.45*.45))));float light=.22+.75*max(0.,dot(n,normalize(vec3(-.5,.7,1.))));float spec=pow(max(0.,dot(n,normalize(vec3(-.3,.35,1.)))),16.);vec3 base=mix(vec3(.14,.23,.33),vec3(.82,.52,.21),height);c=base*light+spec*.42;float graze=exp(-pow((world.y-.25*sin(uTime*.35))*2.4,2.));c+=base*.15*graze;}
 }
 float border=max(abs(p.x)-.85,abs(p.y)-.93);float lip=smoothstep(-.014,.008,border)*(1.-smoothstep(.025,.055,border));vec3 frame=vec3(.032,.039,.05)+vec3(.034,.037,.041)*exp(-dot(p,p)*.7);c=mix(c,frame,smoothstep(-.01,.012,border));c+=lip*vec3(.15,.19,.22);c*=1.-.12*min(2.,dot(p,p));color=vec4(c,1.);
}
