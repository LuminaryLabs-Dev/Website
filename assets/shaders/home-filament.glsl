// The studio mark, viewed through a thin blown-glass envelope.
uniform float uVfxTime, uHover, uPointerSpeed, uBurstSeed, uLoadingCover;
uniform vec2 uBulbTilt;
uniform vec3 uBulbOffset;

const vec3 gold = vec3(1.0, 0.58, 0.095);
const vec3 straw = vec3(1.0, 0.90, 0.52);
const vec3 hot = vec3(1.0, 0.32, 0.024);
float sq(float x) { return x*x; }
float band(float d, float width) { return exp(-sq(d / width)); }
mat2 rot(float a) {
    float c=cos(a), s=sin(a);
    return mat2(c,s,-s,c);
}

// Squared radius and its half derivative, for the hit and its surface normal.
// The lower Hermite shoulder meets the sphere tangentially at the equator seam.
vec2 profile(float y) {
    if (y >= 0.0) return vec2(sq(0.79)-sq(y-0.42), 0.42-y);
    float t = clamp(1.0+y/0.52,0.0,1.0);
    float r = 0.336+t*t*(0.67355-0.34045*t);
    return vec2(r*r,r*t*(1.3471-1.02135*t)/0.52);
}

float segment2(vec2 p, vec2 a, vec2 b) {
    vec2 ab=b-a;
    vec2 d=p-a-ab*clamp(dot(p-a,ab)/max(dot(ab,ab),0.000001),0.0,1.0);
    return dot(d,d);
}

// Four leads, two opposing loops and the low horizontal bridge of the logo.
float wireDistance(vec2 p) {
    p.x=abs(p.x);
    vec2 a=vec2(0.080,-0.56), b=vec2(0.030,-0.56);
    vec2 c=vec2(0.235,0.205);
    float d=sq(p.y-0.193-0.012*sq(min(p.x,0.235)/0.235))+sq(max(p.x-0.235,0.0));
    for(int i=1;i<=10;i++) {
        float t=float(i)*0.10;
        vec2 outer=vec2(0.08+0.155*t*t*t, mix(-0.56,0.205,t));
        vec2 inner=vec2(0.03+0.073*t*t*t, mix(-0.56,0.23,t));
        d=min(d,min(segment2(p,a,outer),segment2(p,b,inner)));
        a=outer; b=inner;
    }
    // More samples at the tight bend than along the long, nearly straight leads.
    if(p.y>0.0 && p.x<0.62) {
        for(int i=1;i<=22;i++) {
            float t=float(i)/22.0, s=1.0-t;
            vec2 loop=s*s*s*vec2(0.235,0.205)+3.0*s*t*(s*vec2(0.58,0.27)+t*vec2(0.245,0.68))
                     +t*t*t*vec2(0.103,0.23);
            d=min(d,segment2(p,c,loop));
            c=loop;
        }
    }
    return sqrt(d);
}

float sparkle(vec2 q, float radius) {
    vec2 d=abs(q)/radius;
    float r=length(d);
    return 0.2*exp(-r*2.0)+exp(-r*4.0)+exp(-18.0*sqrt(d.x*d.y)-r*1.55);
}

float arcNoise(float x) {
    return fract(sin(x*12.9898)*4375.8545)-0.5;
}

// Jagged strikes grow from each junction, splitting near the glass.
float discharge(vec2 p, float t, float aa) {
    float side=sign(p.x);
    float u=(abs(p.x)-0.235)/0.54;
    if(u<0.0 || u>1.0) return 0.0;
    float clock=t-0.055*side;
    float pulse=sin(clamp(clock*3.75,0.0,1.0)*3.14159)
               +0.7*sin(clamp((clock-0.32)*4.6,0.0,1.0)*3.14159);
    float seed=floor(clock*18.0)+mod(uBurstSeed,125.0)+67.0*side;
    float h=0.0;
    for(int i=0; i<4; i++) {
        float k=exp2(float(i));
        float n=u*5.0*k+seed;
        h+=mix(arcNoise(floor(n)),arcNoise(floor(n)+1.0),fract(n))/k;
    }
    float path=p.y-0.205-u*(0.22+0.16*side+0.195*sin(3.2*seed))-0.17*sin(3.14159*u)*h;
    float d=min(abs(path),abs(path+0.63*max(0.0,u-0.49)+0.028*sin(u*52.0)));
    return max(0.0,pulse)*(1.0-smoothstep(0.84,1.0,u))*(1.6*band(d,max(aa,0.004))+0.33*band(d,0.027));
}

vec3 glass(vec2 p, vec3 n, float inset, float aa, vec2 tilt, float t, float power) {
    vec3 ray=vec3(0.0,0.0,-1.0);
    vec3 reflected=reflect(ray,n);
    reflected.xz=rot(tilt.y*0.66)*reflected.xz;
    reflected.yz=rot(tilt.x)*reflected.yz;
    float f=1.0-n.z;
    vec3 body=mix(vec3(0.002,0.046,0.020),vec3(0.002,0.36,0.046),smoothstep(0.0,0.67,f));
    body+=vec3(0.002,0.22,0.019)*band(p.x+0.48,0.26)*band(p.y,0.42);
    body*=1.0-0.78*smoothstep(0.37,0.81,f);

    // Transmission through the front wall shifts the lamp inside the shell.
    vec3 through=refract(ray,n,0.671);
    vec2 wire=p+0.037*through.xy;
    wire.x=(wire.x-0.065*tilt.y)/cos(tilt.y);
    wire.y=(wire.y+tilt.x*(0.065-wire.x*sin(tilt.y)))/cos(tilt.x);
    float center=length(wire-vec2(0.04,0.24));
    float d=wireDistance(wire);
    float glow=0.48+power;
    body+=hot*glow*(0.65*band(center,0.42)+0.26*band(d,0.19));
    body+=gold*glow*0.5*band(d,0.053);
    body=mix(body,vec3(0.33,0.072,0.004)+hot*power,1.0-smoothstep(0.014,0.022+aa,d));
    body+=hot*(0.65+1.5*power)*band(d,0.015);
    body+=straw*(0.86+1.6*power)*band(d,0.0055+0.55*aa);
    if (t>0.0 && t<0.61) body+=vec3(0.83,0.90,1.0)*discharge(wire,t,aa);

    // Strip lights and return reflections travel around the curved shoulder.
    vec2 r=reflected.xy;
    float sideLight=band(length((r-vec2(0.01,0.04))*vec2(0.96,1.0))-0.90,0.049);
    float strength=smoothstep(-0.68,0.65,r.x+0.4*r.y);
    body+=mix(vec3(0.21,0.65,0.10),gold,strength)*sideLight*(0.09+0.78*sq(r.x))*smoothstep(-0.2,0.55,reflected.z);
    body+=gold*band(r.x-0.90,0.047)*band(r.y+0.17,0.58)*smoothstep(-0.35,0.3,reflected.z)*0.77;
    body+=straw*band(r.x-0.64,0.048)*band(r.y-0.62,0.27)*0.78;
    vec2 key=rot(0.80)*(r-vec2(-0.65,0.62));
    float softbox=length(key/vec2(0.089,0.250));
    float second=length((r-vec2(-0.25,0.91))/vec2(0.13,0.056));
    float spot=min(softbox,second);
    body+=vec3(1.0,0.985,0.77)*(0.88*(1.0-smoothstep(0.82,1.05,spot))+0.20*band(spot,1.7))
           *smoothstep(0.04,0.34,reflected.z);
    body+=gold*0.29*band(length(wire-vec2(0.012,0.20))-0.44,0.008)*smoothstep(0.40,0.71,wire.y);
    // Gilded outer rim, a dark separation and a second narrow internal reflection.
    body+=gold*(0.88+0.35*reflected.y)*band(inset-0.013,0.012+aa);
    body+=straw*band(inset-0.008,0.004+aa);
    body+=mix(vec3(0.23,0.74,0.10),gold,strength)*band(inset-0.046,0.005+aa)*0.87;
    body+=gold*0.46*band(inset-0.082,0.028)*sq(strength);
    body+=straw*sparkle(p-vec2(0.26-0.18*tilt.y,0.64+0.24*tilt.x),0.12)*(0.84+power);
    return body;
}

// Lathed screw base. The thread angle changes with the surface azimuth.
vec3 socket(vec2 p, float aa, vec2 tilt, float power, vec3 bg) {
    float face=sqrt(max(0.0,0.352*0.352-p.x*p.x));
    float y=(-p.y-tilt.x*face)/cos(tilt.x);
    float yaw=tilt.y;
    float angle=asin(clamp(p.x/0.352,-1.0,1.0));
    float phase=58.0*(y-0.716)+angle-yaw;
    float thread=smoothstep(0.69,0.73,y)*(1.0-smoothstep(1.026,1.06,y));
    float depth=cos(phase)*thread;
    float width=0.353-0.014*thread+0.014*depth+0.024*band(y-0.56,0.031);
    float end=smoothstep(1.018,1.19,y);
    width-=end*0.218+0.042*smoothstep(1.16,1.218,y);
    float x=clamp(p.x/width,-1.0,1.0);
    float z=sqrt(max(0.0,1.0-x*x));
    float rim=y-0.04*z;
    float a=x+0.055*depth+0.085*yaw;
    float shine=band(a-0.58,0.38)+0.7*band(a+0.80,0.15)+0.27*band(a+0.29,0.078);
    float key=band(a-0.62,0.14)+0.6*band(a+0.80,0.06);
    float groove=mix(1.0,0.56+0.44*depth,thread);
    float strip=band(sin(phase)+0.45,0.32)*thread*smoothstep(-0.4,0.52,depth);
    vec3 brass=(vec3(0.22,0.094,0.012)+gold*shine)*groove;
    brass+=straw*(key*groove*0.95+strip*(0.44+shine*0.62));
    brass*=0.98+0.025*sin(470.0*p.y+3.1*x);
    brass*=1.0-0.86*band(rim-0.548,0.013);
    brass+=gold*(0.9+power*0.5)*band(rim-0.518,0.012)+straw*band(rim-0.572,0.007);
    brass+=gold*(band(y-0.689,0.008)+band(y-1.045,0.009));
    vec3 contact=vec3(0.04,0.024,0.014)+gold*(0.30*shine+0.82*band(y-1.179,0.012));
    brass=mix(brass,contact,smoothstep(1.048,1.065,y));
    brass+=gold*(0.63+0.45*shine)*band(width-abs(p.x)-0.011,0.007+aa);
    float edge=min(min(width-abs(p.x),rim-0.502),1.204-y-0.027*x*x);
    return mix(bg,brass,smoothstep(-aa,aa,edge));
}

void mainImage(out vec4 color, in vec2 coord) {
    float t=uLoadingCover>0.5 ? -1.0 : uVfxTime;
    float age=max(0.0,t);
    float power=0.24*uHover+0.085*uPointerSpeed+0.045*(1.0+sin(2.1*iTime));
    power+=smoothstep(0.015,0.17,age)*(0.66+0.28*band(age-0.24,0.08)+0.38*band(age-0.74,0.24));
    float zoom=1.0+0.033*exp(-age*8.0)*sin(age*25.0)+0.11*smoothstep(0.8,2.1,age);
    float scale=min(iResolution.y/3.58,iResolution.x/2.18)*zoom;
    float aa=0.84/scale;
    vec2 uv=(coord-0.5*iResolution.xy)/scale;
    vec2 tilt=uBulbTilt;
    vec2 p=rot(-tilt.y*0.28)*(uv-uBulbOffset.xy);
    vec2 center=p-vec2(0.0,0.25);
    float dist=length(center);
    vec3 bg=vec3(0.004,0.012,0.016)+vec3(0.012,0.065,0.046)*exp(-dot(center,center)*0.87);
    bg+=gold*(0.08+power*0.23)*band(dist-0.62,0.53);
    bg+=gold*0.068*band(p.y+1.26,0.075)*band(p.x,0.43);
    float star=0.0;
    if(abs(p.x)<1.25) {
        star=sparkle(p-vec2(-0.59,1.085),0.096)+sparkle(p-vec2(0.73,0.956),0.116)
            +sparkle(p-vec2(0.695,-0.205),0.104)+sparkle(p-vec2(-0.56,-0.48),0.064);
    }
    bg+=straw*star*(1.0+0.33*sin(3.4*iTime)+power);
    vec3 result=bg;
    if(abs(p.x)<0.82 && p.y> -0.61 && p.y<1.24) {
        vec2 shape=profile(p.y);
        float hit=shape.x-p.x*p.x;
        float inset=hit/max(0.001,2.0*length(vec2(p.x,shape.y)));
        if(inset> -aa) {
            vec3 normal=normalize(vec3(p.x,-shape.y,sqrt(max(0.0,hit))));
            result=mix(bg,glass(p,normal,inset,aa,tilt,t,power),smoothstep(-aa,aa,inset));
        }
    }
    if(abs(p.x)<0.41 && p.y < -0.43 && p.y> -1.29) result=socket(p,aa,tilt,power,result);
    result+=hot*0.095*power*band(dist,0.87);
    if(t>1.65) {
        float wash=smoothstep(1.65,2.54,t);
        float falloff=exp(-dist*(1.0-wash)*2.35);
        result=mix(result,vec3(1.0,0.985,0.93),wash*falloff);
    }
    if(uLoadingCover>0.5) result=mix(result,vec3(5.0,10.0,10.0)/255.0,smoothstep(1.33,1.77,length(uv)));
    color=vec4(result,1.0);
}
