void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);vec3 ro=vec3(0,0,-3.4),rd=normalize(vec3(p,1.8));vec3 c=vec3(.004,.014,.035)+.012*exp(-dot(p,p));float trans=1.;
 int count=uQuality>.5?40:28;float ds=3.84/float(count);
 for(int i=0;i<40;i++){if(i>=count)break;vec3 q=ro+rd*(1.4+ds*(float(i)+.5));q.x-=.36*sin(q.z*.8)+.12*sin(uTime*.8+q.z);q.y-=.26*sin(uTime*.7+q.z*1.6);vec3 cell=floor(q*2.8),f=fract(q*2.8)-.5;float seed=h3(cell);f-=.12*vec3(sin(seed*31.),cos(seed*43.),sin(seed*17.));float radius=(.10+.19*seed)*(.70+.30*cos(uTime*1.5+seed*6.28));float len=length(f);float shell=exp(-abs(len-radius)*34.);float env=exp(-dot(q.xy,q.xy)*2.0);float a=1.-exp(-shell*env*ds*4.8);float light=.35+.65*sat(dot(f/max(len,.001),normalize(vec3(-.6,.7,-.4))));vec3 tint=mix(vec3(.025,.20,.31),vec3(.47,1.12,1.45),seed);c+=trans*a*tint*(.55+light);trans*=1.-a;}
 color=vec4(tone(c),1.);
}
