// Original BPM-driven torsional standing-wave sculpture; oblique projected rods and endpoint traces.
float tm(float d,float aa){return 1.-smoothstep(0.,aa,d);}
float thetaAt(float k,float t){return 1.65*sin(PI*k/16.)*cos(2.*PI*t*.25)+.65*sin(2.*PI*k/16.)*cos(2.*PI*t*.375);}
vec2 tipAt(float k,float t,float signum){float a=thetaAt(k,t),x=(k-8.)*.098;return vec2(x+signum*.20*sin(a),signum*.43*cos(a)+.10*x);}
void mainImage(out vec4 color,in vec2 pixel){
 float zoom=mix(1.,.83,smoothstep(1.,1.7,uResolution.x/uResolution.y));vec2 p=uvp(pixel)*zoom;float aa=2.*zoom/min(uResolution.x,uResolution.y),t=uTime*uBpm/60.;vec3 c=vec3(.017,.026,.045)+vec3(.045,.065,.085)*exp(-dot(p,p)*.8);
 vec2 gr=abs(fract((p+.05)*10.)-.5);c+=vec3(.014,.025,.035)*tm(min(gr.x,gr.y)-.018,aa*10.)*exp(-dot(p,p)*1.4);
 c=mix(c,vec3(.13,.20,.24),tm(abs(p.y-.10*p.x)-.005,aa)*tm(abs(p.x)-.88,aa));
 if(abs(p.x)<1.08&&abs(p.y)<.65){for(int i=0;i<16;i++){float k=float(i);if(abs(p.x-(k-7.5)*.098)>.32)continue;for(int j=0;j<2;j++){float s=float(j)*2.-1.;vec2 a=tipAt(k,t,s),b=tipAt(k+1.,t,s);float d=seg(p,a,b);c+=vec3(.025,.16,.20)*exp(-d*d*1800.);c=mix(c,vec3(.18,.55,.65),tm(d-.004,aa));}}
 for(int i=0;i<17;i++){float k=float(i);if(abs(p.x-(k-8.)*.098)>.27)continue;float theta=thetaAt(k,t);vec2 a=tipAt(k,t,-1.),b=tipAt(k,t,1.);float d=seg(p,a,b),z=.5+.5*sin(theta);float s=tm(d-.014,aa);vec3 metal=mix(vec3(.26,.11,.022),vec3(.98,.76,.32),z);metal*=.47+.53*sqrt(sat(1.-pow(d/.014,2.)));c=mix(c,metal,s);for(int j=0;j<2;j++){vec2 q=(p-(j==0?a:b))/.024;float rr=length(q),nz=sqrt(max(0.,1.-rr*rr));float depth=j==0?z:1.-z;vec3 cap=mix(vec3(.11,.31,.37),vec3(.55,.86,.89),depth)*(.42+.58*nz);cap+=vec3(.62)*exp(-dot(q+vec2(.31,-.31),q+vec2(.31,-.31))*17.);c=mix(c,cap,tm((rr-1.)*.024,aa));}}}
 for(int i=0;i<2;i++){float s=float(i)*2.-1.;vec2 q=p-vec2(.86*s,.086*s);float box=max(abs(q.x)-.045,abs(q.y)-.14);c=mix(c,vec3(.23,.15,.055)+vec3(.32,.22,.09)*exp(-abs(q.x+.018)*80.),tm(box,aa));}
 color=vec4(clamp(c,0.,1.),1.);
}
