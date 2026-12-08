// Stellar Nursery: a living cloud of molecular gas, dark dust and young accreting stars.
float snHash(vec3 p){vec3 f=fract(p*.1031);f+=dot(f,f.yzx+33.33);return fract((f.x+f.y)*f.z);}
float snNoise(vec3 p){vec3 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(mix(snHash(i),snHash(i+vec3(1,0,0)),f.x),mix(snHash(i+vec3(0,1,0)),snHash(i+vec3(1,1,0)),f.x),f.y),mix(mix(snHash(i+vec3(0,0,1)),snHash(i+vec3(1,0,1)),f.x),mix(snHash(i+vec3(0,1,1)),snHash(i+1.),f.x),f.y),f.z);}
vec3 snA(){return vec3(.32,.29,.02);}
vec3 snB(){return vec3(-.46,-.28,.26);}
vec3 snC(){return vec3(.10,-.12,.72);}
float density(vec3 p){
    vec3 q=p;q.xy=rot(-.49)*q.xy;
    float t=uTime*.85;
    q.y-=.31*sin(q.x*1.52+.4+t*.31)+.14*q.z+.065*sin(q.z*2.7-t*.24);
    q.x+=.085*sin(q.z*1.9+t*.19)+.025*sin(q.y*4.2-t*.13);
    vec3 a=q*vec3(.66,1.07,.95);
    float env=max(0.,1.-dot(a,a)*.355);env=env*env;
    env*=1.-smoothstep(6.2,7.29,dot(p,p));
    if(env<.001)return 0.;
    vec3 z=q*vec3(2.72,3.82,3.18)+vec3(.42*sin(t),.30*cos(t*.69),.34*sin(t*.81));
    float coarse=snNoise(z);
    vec3 w=q*vec3(5.45,7.45,6.35)+vec3(2.8,-2.1,4.1)+vec3(.25*sin(t*.81),.21*cos(t*.63),.23*sin(t*.58));
    float medium=snNoise(w+vec3(coarse*1.18,-coarse*.82,coarse*.93));
    vec2 fp=vec2(q.x+q.z*.43,q.y-q.z*.31)*vec2(12.5,15.8)+vec2(t*.8,-t*.55);
    float fine=noise2(fp);
    float field=.52*coarse+.31*medium+.17*fine;
    float clumps=smoothstep(.33,.77,field);
    float folds=pow(max(0.,1.-abs(2.*medium-1.)),5.8);
    float filamentA=exp(-abs(q.y+.22*sin(q.x*2.45+q.z*1.4+t*.26)+.16*(coarse-.5))*11.8);
    float filamentB=exp(-abs(q.y-.16*sin(q.x*4.25-q.z*1.8-t*.21)+.10*(medium-.5))*21.);
    float filamentC=exp(-abs(q.z-.11*sin(q.x*3.1+q.y*2.7+t*.17)+.10*(fine-.5))*16.);
    float filaments=max(filamentA,max(filamentB*.84,filamentC*.64));
    float pillarCoord=(q.y-.28+.27*sin(q.x*2.72+q.z*1.2+t*.24)+.24*(coarse-.5))*3.35;
    float pillar=exp(-pillarCoord*pillarCoord);
    float dustLane=exp(-abs(q.y+.13*sin(q.x*2.0+q.z*1.55+t*.13)-.07*(medium-.5))*24.)*smoothstep(.27,.58,coarse);
    vec3 da=p-snA(),db=p-snB(),dc=p-snC();
    float cavity=1.-.68*exp(-dot(da,da)*14.)-.48*exp(-dot(db,db)*15.)-.23*exp(-dot(dc,dc)*11.);
    float structure=.035+1.08*clumps+1.10*folds*pillar+1.85*filaments+1.55*filamentB*clumps+1.05*dustLane;
    return env*structure*(.56+.84*pillar)*max(.10,cavity);
}
vec3 emission(vec3 p,float d){
    vec3 a=p-snA(),b=p-snB(),c=p-snC();
    float l1=1./(.14+6.6*dot(a,a)),l2=1./(.22+7.1*dot(b,b)),l3=1./(.34+8.2*dot(c,c));
    float warm=sat(.52+.36*p.y+.15*p.x+.04*sin(uTime*.30+p.z));
    float violet=sat(.58-.28*p.y+.13*p.z);
    vec3 gas=mix(vec3(.025,.045,.46),vec3(.48,.055,.56),violet);
    gas=mix(gas,vec3(1.52,.27,.042),smoothstep(.08,.72,warm)*.84);
    float shell=exp(-abs(d-.82)*1.65);
    float luminous=smoothstep(.10,.48,d)*(1.-smoothstep(2.2,4.2,d));
    float dust=exp(-d*.46)/(1.+d*d*.16);
    float rim=3.9*d/((1.+d)*(1.+d));
    vec3 hot=vec3(2.0,.78,.24)*l1*.62+vec3(.20,.50,1.95)*l2*.49+vec3(.52,.22,1.35)*l3*.25;
    return dust*(gas*(.08+1.02*luminous+.42*shell+.72*l1+.48*l2+.16*l3)+hot*rim);
}
vec3 snStar(vec2 q,float scale,float seed){
    vec2 p=q*scale+seed,i=floor(p),f=fract(p)-.5;
    float k=h2(i+seed);float twinkle=.76+.24*sin(uTime*1.7+6.28318*h2(i+seed+23.));
    vec2 jitter=vec2(h2(i+1.7),h2(i+5.1))-.5;f-=jitter*.50;
    float rr2=dot(f,f),sz=mix(58.,178.,h2(i+9.1));
    vec3 tint=mix(vec3(.48,.66,1.),vec3(1.,.78,.50),h2(i+2.8));
    return step(.990,k)*exp(-r2*r)sz)*tint*mix(.18,1.35,h2(i+6.))*twinkle;
}
vec3 snPoint(vec3 ro,vec3 rd,vec3 p,vec3 tint,float pixel,float pulse){
    vec3 a=p-ro;float t=max(0.,dot(a,rd));vec3 d=a-rd*t;float r=length(d);
    float s=max(.006,pixel*t*.90);float core=exp(-r*r/(s*s));float halo=exp(-r*20.);
    float spikes=exp(-abs(d.x)/(s*.46))*exp(-abs(d.y)/(s*5.))+exp(-abs(d.y)/(s*.46))*exp(-abs(d.x)/(s*5.));
    return tint*(15.5*core+1.35*halo+.06*spikes)*pulse;
}
vec3 snDisk(vec3 ro,vec3 rd,vec3 center,vec3 tint,float radius,float angle,float pulse){
    vec3 a=center-ro;float t=max(0.,dot(a,rd));vec3 d=a-rd*t;
    vec2 p=rot(angle)*d.xy;float az=atan(p.y*.34,p.x+.0001);
    float r=length(vec2(p.x,p.y*.34));
    float edge=radius*(1.+.065*sin(az*2.+uTime*.32)+.028*sin(az*5.-uTime*.42));
    float width=max(.0045,radius*.18);
    float ring=exp(-pow((r-edge)/width,2.));
    float inner=exp(-pow((r-radius*.48)/max(.003,radius*.14),2.));
    float turn=(az+3.14159265)/6.2831853;
    float armA=exp(-abs(r-radius*(.39+.22*turn+.035*sin(az*2.-uTime*.36)))/width);
    float armB=exp(-abs(r-radius*(.72-.17*turn+.028*cos(az*3.+uTime*.29)))/(width*1.15));
    float arc=.48+.52*sin(az*2.2+uTime*.40+radius*75.);
    float halo=exp(-r/(radius*2.8));
    return tint*(1.05*ring*arc+.62*inner*(.65+.35*cos(az*2.-uTime*.30))+.72*armA+.48*armB+.10*halo)*pulse;
}
void mainImage(out vec4 color,in vec2 px){
    vec2 q=uvp(px);float time=uTime;
    vec3 ro=vec3(.025*sin(time*.04),.018*cos(time*.034),-3.35),rd=normalize(vec3(q,2.04));
    float veil=fb(q*5.4+vec2(time*.012,-time*.016));
    vec3 bg=vec3(.0005,.0008,.0027)+snStar(q,48.,3.)+snStar(q,96.,19.)*.48+snStar(q,158.,37.)*.20;
    bg+=vec3(.005,.0018,.012)*smoothstep(.55,.84,veil)*exp(-q.y*q.y*1.35);
    float b=dot(ro,rd),h=b*b-dot(ro,ro)+7.29;vec3 c=vec3(0.);float tr=1.;
    float pa=0.,pb=0.,pc=0.;
    if(h>0.){
        float r=sqrt(h),lo=max(0.,-b-r),hi=-b+r;
        int steps=int(mix(28.,42.,uQuality));float ds=(hi-lo)/float(steps);
        float ta=dot(snA()-ro,rd),tb=dot(snB()-ro,rd),tc=dot(snC()-ro,rd);
        for(int i=0;i<42;i++){
            if(i>=steps||tr<.008)break;
            float t=lo+(float(i)+.5)*ds;vec3 p=ro+rd*t;
            float d=density(p);float a=1.-exp(-d*ds*1.06);
            if(ta>=t-.5*ds&&ta<t+.5*ds)pa=tr*exp(-d*max(0.,ta-t+.5*ds));
            if(tb>=t-.5*ds&&tb<t+.5*ds)pb=tr*exp(-d*max(0.,tb-t+.5*ds));
            if(tc>=t-.5*ds&&tc<t+.5*ds)pc=tr*exp(-d*max(0.,tc-t+.5*ds));
            float phase=.89+.11*pow(max(0.,dot(rd,normalize(vec3(.22,.45,.87)))),2.);
            c+=tr*a*emission(p,d)*phase;tr*=1.-a;
        }
        float pix=2./max(1.,min(uResolution.x,uResolution.y));
        float pulseA=.94+.12*sin(time*2.0),pulseB=.93+.11*sin(time*1.7+1.7),pulseC=.88+.10*sin(time*2.3+2.4);
        c+=pa*(snDisk(ro,rd,snA(),vec3(1.,.50,.23),.095,time*.34,pulseA)+snPoint(ro,rd,snA(),vec3(1.,.84,.58),pix,pulseA));
        c+=pb*(snDisk(ro,rd,snB(),vec3(.38,.60,1.),.082,-time*.29,pulseB)+snPoint(ro,rd,snB(),vec3(.68,.82,1.),pix,pulseB))*.84;
        c+=pc*snPoint(ro,rd,snC(),vec3(.78,.56,1.),pix,pulseC)*.58;
    }
    color=vec4(tone(c+tr*bg),1.);
}
