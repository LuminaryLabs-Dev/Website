// Catenary Vault — Pass 03: closed spandrels, analytic rib relief, continuous travel and final composition.
const float VAULT_A=2.50;
const float VAULT_SPAN=2.85;
const float VAULT_CROWN=3.68;
const float VAULT_FLOOR=-1.05;
const float VAULT_BAY=3.20;
const float RIB_DEPTH=0.17;
const float RIB_WIDTH=0.19;

float vaultY(float x){float u=clamp(x/VAULT_A,-1.24,1.24);return VAULT_CROWN-VAULT_A*(cosh(u)-1.0);}
float vaultSlope(float x){return -sinh(clamp(x/VAULT_A,-1.24,1.24));}
float vaultArc(float x){return VAULT_A*sinh(clamp(x/VAULT_A,-1.24,1.24));}

float hitVault(vec3 ro,vec3 rd,out vec3 hit){
    hit=vec3(0.0);
    if(rd.y<=0.002)return 1e5;
    float t=max(0.02,(vaultY(ro.x)-ro.y)/rd.y);
    for(int i=0;i<5;i++){
        vec3 q=ro+rd*t;
        float x=clamp(q.x,-VAULT_SPAN,VAULT_SPAN);
        float f=q.y-vaultY(x);
        float d=rd.y-vaultSlope(x)*rd.x;
        t=max(0.001,t-f/(abs(d)<0.06?(d<0.0?-0.06:0.06):d));
    }
    hit=ro+rd*t;
    return (t>0.02&&abs(hit.x)<=VAULT_SPAN)?t:1e5;
}

vec3 stoneBRDF(vec3 base,vec3 n,vec3 v,float rough){
    vec3 c=base*vec3(0.19,0.16,0.13);
    c+=brdf(base,0.0,rough,n,v,normalize(vec3(-0.34,-0.82,-0.42)),vec3(3.8,2.8,1.75));
    c+=brdf(base,0.0,min(0.96,rough+0.08),n,v,normalize(vec3(0.72,-0.42,0.50)),vec3(0.78,0.94,1.15));
    return c;
}

void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=uvp(pixel);
    float travel=uTime*0.42;
    float phase=travel*0.55;
    float lightBreath=0.97+0.03*sin(phase+0.45);
    vec3 ro=vec3(0.025*sin(phase),1.465+0.012*sin(phase*1.7),travel);
    vec3 rd=normalize(vec3(p.x*0.78,p.y*0.82,1.58));
    vec3 viewDir=-rd;
    vec3 result=vec3(0.016,0.024,0.034)+vec3(0.028,0.038,0.05)*max(rd.y,0.0);
    float nearest=1e5;
    int surface=0;
    vec3 q=vec3(0.0);

    vec3 roofHit;
    float roofT=hitVault(ro,rd,roofHit);
    if(roofT<nearest){nearest=roofT;surface=1;q=roofHit;}

    if(rd.y<-0.002){
        float t=(VAULT_FLOOR-ro.y)/rd.y;
        if(t>0.02&&t<nearest){nearest=t;surface=2;q=ro+rd*t;}
    }
    if(abs(rd.x)>0.002){
        float side=rd.x>0.0?1.0:-1.0;
        float t=(side*VAULT_SPAN-ro.x)/rd.x;
        vec3 wall=ro+rd*t;
        if(t>0.02&&wall.y>VAULT_FLOOR&&wall.y<VAULT_CROWN+0.22&&t<nearest){nearest=t;surface=3;q=wall;}
    }
    float endT=(34.0-ro.z)/rd.z;
    if(endT>0.02&&endT<nearest){nearest=endT;surface=4;q=ro+rd*endT;}

    if(surface==1){
        float slope=vaultSlope(q.x);
        float ribSigned=mod(q.z+VAULT_BAY*0.5,VAULT_BAY)-VAULT_BAY*0.5;
        float ribD=abs(ribSigned);
        float ribNormal=RIB_DEPTH*exp(-0.5*pow(ribSigned/RIB_WIDTH,2.0))*ribSigned/(RIB_WIDTH*RIB_WIDTH);
        vec3 n=normalize(vec3(slope,-1.0,ribNormal));
        float arc=vaultArc(q.x);
        float rib=1.0-smoothstep(0.145,0.235,ribD);
        float ribLip=exp(-abs(ribD-0.19)*34.0);
        float blockD=abs(mod(arc+0.27,0.54)-0.27);
        float joint=1.0-smoothstep(0.010,0.034,blockD);
        float jointLip=exp(-abs(blockD-0.035)*90.0);
        float grain=fb3(vec3(q.x*2.3,q.y*2.0,q.z*0.72));
        float fleck=noise3(vec3(q.x*13.0,q.y*12.0,q.z*9.0));
        vec3 base=mix(vec3(0.29,0.205,0.145),vec3(0.63,0.445,0.29),0.34+0.46*grain);
        base*=0.97+0.06*(fleck-0.5);
        base*=1.0-0.54*joint;
        base+=vec3(0.16,0.095,0.046)*jointLip;
        base=mix(base,vec3(0.69,0.48,0.31)*(0.9+0.12*grain),rib*0.72);
        base+=vec3(0.12,0.075,0.037)*ribLip*(1.0-rib*0.35);
        float coffer=1.0-smoothstep(0.02,0.06,abs(fract((q.z+VAULT_BAY*0.5)/VAULT_BAY)-0.5));
        base*=1.0-0.08*coffer*(1.0-rib);
        float ao=1.0-0.13*exp(-abs(q.x/VAULT_SPAN)*8.0);
        vec3 lit=stoneBRDF(base*ao,n,viewDir,0.82);
        lit+=vec3(0.22,0.105,0.038)*rib*max(0.0,dot(n,normalize(vec3(-0.15,-0.82,-0.4))));
        float fog=1.0-exp(-nearest*0.024);
        result=mix(lit,vec3(0.045,0.060,0.072),fog);
    }else if(surface==2){
        vec2 tile=q.xz*vec2(1.05,0.66);
        vec2 edge=abs(fract(tile)-0.5);
        float grout=1.0-smoothstep(0.014,0.041,min(edge.x,edge.y));
        vec2 cell=floor(tile);
        float variation=noise2(cell);
        float grain=fb3(vec3(q.x*1.45,0.0,q.z*1.1));
        vec3 base=mix(vec3(0.075,0.105,0.116),vec3(0.22,0.225,0.205),0.32+0.50*variation);
        base*=0.88+0.22*grain;
        base*=1.0-0.58*grout;
        float runner=1.0-smoothstep(0.62,0.98,abs(q.x));
        float inlay=1.0-smoothstep(0.012,0.028,abs(abs(q.x)-0.82));
        base=mix(base,vec3(0.16,0.115,0.075),runner*0.25);
        base+=vec3(0.19,0.115,0.055)*inlay*0.42;
        vec3 n=vec3(0.0,1.0,0.0);
        vec3 lit=stoneBRDF(base,n,viewDir,0.30);
        float lampZ=abs(mod(q.z+VAULT_BAY,2.0*VAULT_BAY)-VAULT_BAY);
        float pools=exp(-lampZ*0.72)*exp(-abs(q.x)*0.38);
        lit+=vec3(0.25,0.12,0.036)*pools*lightBreath;
        float fog=1.0-exp(-nearest*0.017);
        result=mix(lit,vec3(0.045,0.060,0.072),fog);
    }else if(surface==3){
        float side=q.x>0.0?1.0:-1.0;
        float spring=vaultY(side*VAULT_SPAN);
        vec2 panel=vec2(q.y*1.0,q.z*0.55);
        vec2 edge=abs(fract(panel)-0.5);
        float seam=1.0-smoothstep(0.012,0.033,min(edge.x,edge.y));
        float pierD=abs(mod(q.z+VAULT_BAY*0.5,VAULT_BAY)-VAULT_BAY*0.5);
        float pier=1.0-smoothstep(0.12,0.24,pierD);
        float grain=fb3(vec3(q.x*1.2,q.y*2.0,q.z*0.72));
        vec3 base=mix(vec3(0.24,0.165,0.115),vec3(0.52,0.36,0.23),0.36+0.46*grain);
        base*=1.0-0.32*seam;
        base=mix(base,vec3(0.62,0.43,0.28),pier*0.56);
        float upper=smoothstep(spring+0.05,spring+0.52,q.y);
        float cornice=exp(-abs(q.y-spring)*18.0);
        base=mix(base,vec3(0.29,0.235,0.18),upper*0.52);
        base+=vec3(0.16,0.105,0.052)*cornice;
        float lampZ=mod(q.z+VAULT_BAY,2.0*VAULT_BAY)-VAULT_BAY;
        float lampD=length(vec2((q.y-1.48)*1.2,lampZ));
        float plate=1.0-smoothstep(0.12,0.19,length(vec2((q.y-1.48)*1.4,lampZ)));
        float flame=1.0-smoothstep(0.035,0.085,length(vec2((q.y-1.58)*1.3,lampZ)));
        float halo=exp(-lampD*3.6);
        base=mix(base,vec3(0.16,0.105,0.055),plate*0.75);
        vec3 n=vec3(-side,0.0,0.0);
        vec3 l=normalize(vec3(-side*0.82,0.38,-0.35));
        vec3 lit=stoneBRDF(base,n,viewDir,0.84);
        lit+=vec3(1.0,0.46,0.14)*flame*(1.9*lightBreath)+vec3(0.68,0.26,0.065)*halo*(0.62*lightBreath);
        lit+=vec3(0.08,0.045,0.018)*max(dot(n,l),0.0);
        float fog=1.0-exp(-nearest*0.022);
        result=mix(lit,vec3(0.045,0.060,0.072),fog);
    }else if(surface==4){
        float x=abs(q.x);
        float archTop=2.15-0.72*(cosh(min(x*1.45,1.5))-1.0);
        float opening=step(x,0.90)*step(VAULT_FLOOR+0.05,q.y)*step(q.y,archTop);
        float glass=exp(-length(vec2(q.x*1.08,(q.y-0.92)*0.80))*2.7);
        float tracery=1.0-smoothstep(0.008,0.022,abs(fract(atan(q.y-0.92,q.x)*5.0/6.28318)-0.5));
        vec3 wall=mix(vec3(0.075,0.082,0.085),vec3(0.19,0.13,0.085),noise2(q.xy*3.0)*0.28);
        vec3 portal=mix(vec3(0.10,0.20,0.25),vec3(0.94,0.57,0.25),glass*0.78);
        portal+=vec3(0.08,0.10,0.10)*tracery;
        result=mix(wall,portal,opening);
        result+=vec3(0.38,0.20,0.08)*exp(-length(q.xy-vec2(0.0,1.4))*2.0);
    }

    float vignette=1.0-0.13*smoothstep(0.75,1.62,length(p*vec2(0.82,1.0)));
    result*=vignette;
    result=tone(result);
    color=vec4(clamp(result,0.0,1.0),1.0);
}
