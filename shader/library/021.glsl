// Stellar Nursery: sculpted dusty emission and extinction, with embedded young stars.
float snHash(vec3 p){vec3 f=fract(p*.1031);f+=dot(f,f.yzx+33.33);return fract((f.x+f.y)*f.z);}
float snNoise(vec3 p){vec3 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(mix(snHash(i),snHash(i+vec3(1,0,0)),f.x),mix(snHash(i+vec3(0,1,0)),snHash(i+vec3(1,1,0)),f.x),f.y),mix(mix(snHash(i+vec3(0,0,1)),snHash(i+vec3(1,0,1)),f.x),mix(snHash(i+vec3(0,1,1)),snHash(i+1.),f.x),f.y),f.z);}
vec3 snA(){return vec3(.32,.29,.02);}
vec3 snB(){return vec3(-.46,-.28,.26);}
// Anisotropic turbulent gas; high-density ridges extinguish rather than glow.
float density(vec3 p){
    vec3 q=p; q.xy=rot(-.49)*q.xy;
    q.y-=.30*sin(q.x*1.6+.4)+.13*q.z;
    vec3 a=q*vec3(.65,1.08,.94);
    float env=max(0.,1.-dot(a,a)*.36); env*=env;
    env*=1.-smoothstep(5.9,7.29,dot(p,p));
    if(env<.001)return 0.;
    float t=uTime*.045;
    vec3 z=q*vec3(2.7,3.8,3.1)+vec3(.48*sin(t),.30*sin(t*.71),.36*sin(t*.83));
    float coarse=snNoise(z), medium=snNoise(z*2.13+8.7);
    float fine=snNoise(z*4.37+19.3);
    float n=.49*coarse+.32*medium+.19*fine;
    float bend=q.y+.16*sin(q.x*3.1+q.z*1.4)+.48*(medium-.5);
    float ridge=exp(-abs(bend)*6.5);
    float pillarCoord=(q.y-.34+.31*sin(q.x*2.8+q.z)+.36*(coarse-.5))*3.2;
    float pillar=exp(-pillarCoord*pillarCoord);
    float knot=smoothstep(.34,.69,n);
    float filament=pow(max(0.,1.-abs(2.*medium-1.)),5.);
    vec3 da=p-snA(),db=p-snB();
    float cavity=1.-.82*exp(-dot(da,da)*11.)-.55*exp(-dot(db,db)*12.);
    return env*(.10+1.65*knot+1.3*filament*pillar+3.4*ridge*knot)*(.65+.7*pillar)*max(.13,cavity);
}
vec3 emission(vec3 p,float d){
    vec3 a=p-snA(),b=p-snB();float l1=1./(.18+7.*dot(a,a)),l2=1./(.3+7.*dot(b,b));
    float warmth=sat(.45+.32*p.y+.12*p.x);
    vec3 gas=mix(vec3(.095,.024,.66),vec3(1.50,.29,.048),warmth);
    // Dust-rich regions absorb more and radiate less; thin gas near stars is luminous.
    float dust=1./(1.+d*d*1.25);
    float rim=4.*d/((1.+d)*(1.+d));
    return dust*(gas*(.20+1.28*l1+.66*l2)+vec3(1.75,.80,.28)*l1*.62*rim+vec3(.18,.38,1.6)*l2*.49*rim);
}
vec3 snStar(vec2 q,float scale,float seed){
    vec2 p=q*scale+seed,i=floor(p),f=fract(p)-.5;
    float k=h2(i+seed);vec2 jitter=vec2(h2(i+1.7),h2(i+5.1))-.5;f-=jitter*.50;
    float r2=dot(f,f),sz=mix(40.,145.,h2(i+9.1));
    return step(.986,k)*exp(-r2*sz)*mix(vec3(.42,.58,1.),vec3(1.,.71,.42),h2(i+2.8))*mix(.16,1.8,h2(i+6.));
}
vec3 snPoint(vec3 ro,vec3 rd,vec3 p,vec3 tint,float pixel){vec3 a=p-ro;float t=dot(a,rd);float r=length(a-rd*t);float s=max(.008,pixel*t*.85);float core=exp(-r*r/(s*s));float halo=exp(-r*31.);return tint*(8.*core+.70*halo);}
void mainImage(out vec4 color,in vec2 px){
    vec2 q=uvp(px);vec3 ro=vec3(0.,0.,-3.35),rd=normalize(vec3(q,2.04));
    vec3 bg=vec3(.0007,.0011,.0032)+snStar(q,48.,3.)+snStar(q,96.,19.)*.55;
    float b=dot(ro,rd),h=b*b-dot(ro,ro)+7.29;vec3 c=vec3(0.);float tr=1.;
    if(h>0.){float r=sqrt(h),lo=max(0.,-b-r),hi=-b+r;int steps=int(mix(30.,54.,uQuality));float ds=(hi-lo)/float(steps);
        float ta=dot(snA()-ro,rd),tb=dot(snB()-ro,rd);float pa=0.,pb=0.;
        for(int i=0;i<54;i++){if(i>=steps||tr<.009)break;float t=lo+(float(i)+.5)*ds;vec3 p=ro+rd*t;
            float d=density(p);float a=1.-exp(-d*ds);
            if(ta>=t-.5*ds&&ta<t+.5*ds)pa=tr*exp(-d*max(0.,ta-t+.5*ds));
            if(tb>=t-.5*ds&&tb<t+.5*ds)pb=tr*exp(-d*max(0.,tb-t+.5*ds));c+=tr*a*emission(p,d);tr*=1.-a;}
        float pix=2./max(1.,min(uResolution.x,uResolution.y));
        c+=pa*snPoint(ro,rd,snA(),vec3(1.,.72,.39),pix)+pb*snPoint(ro,rd,snB(),vec3(.51,.65,1.),pix)*.67;
    }
    color=vec4(tone(c+tr*bg),1.);
}
