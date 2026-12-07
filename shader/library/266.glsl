// Wavelet Observatory: analytic Gaussian-windowed chirp packets on a stylized time-frequency display.
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float t=uTime*.22;vec2 q=vec2(pixel.x/uResolution.x,pixel.y/uResolution.y);float x=q.x*12.-6.;float y=q.y;float field=0.;
 for(int i=0;i<7;i++){float j=float(i),center=-5.+j*1.65+.28*sin(t+j);float dx=x-center;float freq=.18+.67*fract(j*.381966+.18)+.055*sin(t+j*.7);float ridge=freq+(.045+.022*cos(j))*dx+.012*dx*dx*cos(j);float dy=(y-ridge)/(.042+.016*fract(j*.73));field+=exp(-dx*dx*.9-dy*dy)*(.4+.6*pow(.5+.5*cos(dx*9.+t*3.+j),2.));}
 vec3 c=vec3(.008,.014,.035);float g=min(abs(fract(q.x*12.+.5)-.5),abs(fract(q.y*8.+.5)-.5));c+=vec3(.009,.018,.032)*(1.-smoothstep(.01,.035,g));
 c+=mix(vec3(.018,.24,.72),vec3(2.4,.85,.13),sat(field))*field*2.4;float trace=0.;for(int i=0;i<7;i++){float j=float(i),dx=x-(-5.+j*1.65+.28*sin(t+j));trace+=exp(-dx*dx*.9)*cos(dx*(5.+j)+t*2.+j);}
 float line=abs(y-.09-trace*.035);c+=vec3(.35,.72,.8)*exp(-line*max(160.,uResolution.y*.85));float cursor=abs(q.x-fract(t*.16));c+=vec3(.25,.48,.52)*exp(-cursor*500.)*.5;c*=.72+.28*exp(-dot(p,p)*.3);color=vec4(tone(c),1.);
}
