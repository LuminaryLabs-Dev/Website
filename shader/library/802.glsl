// A finite Airy wavepacket bends across a dark optical bench.
float awSeries(float x){
 float a=.35502805,b=-.25881940,c=0.,s=a+b*x,p=x*x*x;
 for(int i=3;i<25;i++){float n=float(i),d=a/(n*(n-1.));s+=d*p;p*=x;a=b;b=c;c=d;}return s;
}
float awAi(float x){
 if(x>2.5){float z=2./3.*pow(x,1.5);float asym=.2820948*exp(-z)/pow(x,.25)*(1.-5./(72.*z));if(x<3.2)return mix(awSeries(x),asym,smoothstep(2.5,3.2,x));return asym;}
 if(x< -3.){float a=-x,z=2./3.*pow(a,1.5);float asym=.5641896/pow(a,.25)*(sin(z+PI*.25)-5./(72.*z)*cos(z+PI*.25));if(x> -4.)return mix(awSeries(x),asym,smoothstep(3.,4.,a));return asym;}
 return awSeries(x);
}
float awBeam(float y,float z,float width){float x=y/width-z*z*.25;float a=awAi(x);return a*a*exp(clamp(.20*x-.036*z*z,-14.,2.));}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=(2.*pixel-uResolution)/uResolution;float z=(p.x+1.)*2.15;float y=p.y-.16;float drift=.07*sin(.42*uTime);
 vec3 c=vec3(.002,.006,.016)+vec3(.006,.014,.029)*exp(-dot(p,p));
 float gate=smoothstep(-.99,-.82,p.x)*(1.-smoothstep(.85,1.,p.x));
 float b=awBeam(y-drift,z,.145),g=awBeam(y-drift-.018,z*.96,.14),r=awBeam(y-drift+.32,z*.84,.095);
 c+=gate*(vec3(.025,.55,2.3)*b*3.5+vec3(.035,.85,.62)*g*1.8+vec3(1.55,.42,.045)*r*1.5);
 float grid=min(abs(fract(p.x*5.+.5)-.5),abs(fract(p.y*5.+.5)-.5));c+=.006*(1.-smoothstep(.003,.012,grid));
 float phase=z*13.+y*z*3.-uTime*.8;float fringe=.93+.07*cos(phase);c*=fringe;
 float ray=.036*z*z; c+=gate*vec3(.01,.025,.05)*exp(-((y-ray)/.22)*((y-ray)/.22));
 color=vec4(tone(c),1.);
}
