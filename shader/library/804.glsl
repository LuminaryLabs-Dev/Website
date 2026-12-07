// Warm linen thread links the folded signatures of an exposed book spine.
float csDist(vec2 p){
 float d=10.;
 for(int j=-1;j<=1;j++){
  float k=float(j),y=k*.25;vec2 a=vec2(-.075,y-.105),b=vec2(.073,y),c=vec2(-.075,y+.105);
  d=min(d,min(seg(p,a,b),seg(p,b,c)));d=min(d,seg(p,c,vec2(-.075,y+.145)));
 }return d;
}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);p=rot(.10)*p; p*=max(1.,1.30*uResolution.y/uResolution.x*.70);float x=p.x,y=p.y;float aa=2./min(uResolution.x,uResolution.y);
 float border=max(abs(x)-1.16,abs(y)-.77);float object=1.-smoothstep(-aa,aa,border);float shadow=exp(-max(0.,border)*22.);
 vec3 bg=vec3(.015,.023,.027)*(.8+.3*noise2(p*12.));bg*=1.-.38*shadow;
 float leather=1.-smoothstep(.61,.64,abs(y));leather=1.-leather;
 float sig=fract((y+.625)*4.);float crease=exp(-pow(abs(sig-.03)*14.,2.));float roundness=sin(PI*sig);float grain=fb(p*48.);float leaves=sin(PI*sig)*(.5+.5*cos(sig*PI*30.+noise2(vec2(x*25.,floor(y*4.)))*1.3));
 vec3 paper=vec3(.55,.36,.19)*(.58+.52*roundness)*(.84+.28*grain);paper*=1.-.45*crease;paper*=.89+.11*leaves;
 vec3 cover=vec3(.085,.035,.016)*(.68+.70*grain)*(1.+.6*exp(-pow(abs(abs(y)-.70)*35.,2.)));
 vec3 base=mix(paper,cover,leather);
 float d=10.;float hole=10.;
 for(int i=-1;i<=1;i++){float cx=float(i)*.67;vec2 q=vec2(x-cx,y);d=min(d,csDist(vec2(q.x,(fract(q.y*4.+.5)-.5)*.25)));hole=min(hole,length(vec2(q.x+.075,(fract(q.y*4.+.5)-.5)*.25-.105)));}
 base*=mix(.4,1.,smoothstep(.012,.032,hole));
 base*=1.-.28*exp(-pow(d/.047,2.))*(1.-leather);
 float m=(1.-smoothstep(.019-aa,.019+aa,d))*(1.-leather);float bump=sqrt(max(0.,1.-pow(d/.020,2.)));float lit=.5+.5*sin(x*5.+uTime*.48);
 vec3 thread=vec3(.97,.66,.30)*(.42+1.02*bump)*(.79+.21*cos(y*210.+x*120.));
 vec3 c=mix(base*(.69+.62*lit),thread,m);c*=.82+.18*exp(-dot(p,p));
 color=vec4(tone(mix(bg,c,object)),1.);
}
