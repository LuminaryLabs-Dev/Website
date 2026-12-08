// Drowned Colonnade: a monumental marble arcade beneath shifting waterlight.
float colHit(vec3 ro,vec3 rd,vec2 center,float radius,float y0,float y1,out vec3 normal,out vec3 point){
    vec2 o=ro.xz-center;float a=dot(rd.xz,rd.xz),b=dot(o,rd.xz);
    float c=dot(o,o)-radius*radius,h=b*b-a*c;normal=vec3(0.0);point=vec3(0.0);
    if(h<0.0||a<0.00001)return 1e4;
    float s=sqrt(max(h,0.0)),t0=(-b-s)/a,t1=(-b+s)/a;
    float t=t0>0.0001?t0:t1;if(t<=0.0001)return 1e4;
    float y=ro.y+t*rd.y;if(y<y0||y>y1)return 1e4;
    point=ro+rd*t;normal=normalize(vec3(point.x-center.x,0.0,point.z-center.y));return t;
}
float diskHit(vec3 ro,vec3 rd,vec2 center,float radius,float height,out vec3 normal,out vec3 point){
    normal=vec3(0.0);point=vec3(0.0);
    if(abs(rd.y)<0.00001)return 1e4;
    float t=(height-ro.y)/rd.y;if(t<=0.0001)return 1e4;
    point=ro+rd*t;vec2 d=point.xz-center;
    if(dot(d,d)>radius*radius)return 1e4;
    normal=vec3(0.0,rd.y>0.0?-1.0:1.0,0.0);return t;
}
float boxHit(vec3 ro,vec3 rd,vec3 center,vec3 halfSize,out vec3 normal,out vec3 point){
    normal=vec3(0.0);point=vec3(0.0);
    if(abs(rd.x)<0.00001&&abs(ro.x-center.x)>halfSize.x)return 1e4;
    if(abs(rd.y)<0.00001&&abs(ro.y-center.y)>halfSize.y)return 1e4;
    if(abs(rd.z)<0.00001&&abs(ro.z-center.z)>halfSize.z)return 1e4;
    vec3 safe=vec3(abs(rd.x)<0.00001?(rd.x<0.0?-0.00001:0.00001):rd.x,
                   abs(rd.y)<0.00001?(rd.y<0.0?-0.00001:0.00001):rd.y,
                   abs(rd.z)<0.00001?(rd.z<0.0?-0.00001:0.00001):rd.z);
    vec3 inv=1.0/safe,a=(center-halfSize-ro)*inv,b=(center+halfSize-ro)*inv;
    vec3 lo=min(a,b),hi=max(a,b);
    float nearT=max(max(lo.x,lo.y),lo.z),farT=min(min(hi.x,hi.y),hi.z);
    if(farT<max(nearT,0.0))return 1e4;
    float t=nearT>0.0001?nearT:farT;if(t<=0.0001)return 1e4;
    point=ro+rd*t;vec3 local=(point-center)/halfSize,ab=abs(local);
    if(ab.x>=ab.y&&ab.x>=ab.z)normal=vec3(sign(local.x),0.0,0.0);
    else if(ab.y>=ab.z)normal=vec3(0.0,sign(local.y),0.0);
    else normal=vec3(0.0,0.0,sign(local.z));
    return t;
}
float waterCaustic(vec2 q,float time){
    vec2 warp=vec2(sin(q.y*0.36+time*0.75),sin(q.x*0.33-time*0.62))*0.28;
    vec2 v=q*0.88+warp;
    float a=sin(v.x*1.62+time*0.86+sin(v.y*1.16-time*0.66)*0.72);
    float b=sin(v.y*1.78-time*0.78+sin(v.x*1.22+time*0.60)*0.64);
    float lattice=pow(max(0.0,1.0-abs(a+b)*0.5),9.0);
    float filaments=pow(max(0.0,1.0-abs(sin(v.x*2.18+v.y*1.62+time*0.30)*sin(v.y*1.96-v.x*1.38-time*0.28))),12.0);
    return clamp(lattice*0.78+filaments*0.24,0.0,1.0);
}
vec3 marble(vec3 p,vec3 n,float kind){
    float angle=atan(n.z,n.x);
    float veinField=noise2(vec2(angle*3.25+p.y*0.88+sin(p.z*0.25)*0.36,p.y*1.62+p.x*0.13));
    float vein=1.0-smoothstep(0.028,0.105,abs(veinField-0.51));
    float grain=noise2(p.xz*1.18+vec2(p.y*0.16,p.y*0.10));
    float algae=smoothstep(0.64,0.87,noise2(p.xz*0.62+vec2(p.y*0.11,-p.y*0.07)));
    float sediment=0.5+0.5*sin(p.x*1.7+p.z*1.1+p.y*2.2);
    vec3 base=mix(vec3(0.38,0.40,0.34),vec3(0.76,0.72,0.60),0.24+veinField*0.68);
    base=mix(base,vec3(0.10,0.24,0.21),algae*0.48);
    base+=vec3(0.18,0.17,0.12)*vein*0.30;
    base*=0.90+0.15*grain;
    base*=0.97+0.03*sediment;
    if(kind>2.5)base*=0.92+0.08*cos(angle*13.0+p.y*2.7);
    if(uQuality>0.5)base*=0.98+0.04*noise2(p.xz*9.0+p.y*0.7);
    return base;
}
float shafts(vec2 p,float time){
    float sway=0.16*sin(p.y*1.22+time*0.30);
    float a=exp(-pow((p.x-(0.25+sway))*3.25,2.0));
    float b=exp(-pow((p.x-(-0.46-sway*0.76))*3.55,2.0));
    float c=exp(-pow((p.x-(0.015+sway*0.30))*5.25,2.0));
    float veil=smoothstep(-0.42,0.96,p.y);
    float ripple=0.62+0.38*(0.5+0.5*sin(p.y*5.0+sin(p.x*3.8+time*0.46)));
    float broad=exp(-pow((p.x-(0.02+0.07*sin(time*0.48)))*1.25,2.0))*0.20;
    return (a*0.72+b*0.54+c*0.40+broad)*veil*ripple;
}
void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=uvp(pixel);float aspect=uResolution.x/uResolution.y;p.y*=min(1.0,aspect);
    float time=uTime;
    vec3 ro=vec3(0.055*sin(time*0.30),1.47,0.05*cos(time*0.17));
    float yaw=0.020*sin(time*0.19),pitch=0.012*sin(time*0.22+0.6);
    vec3 rd=normalize(vec3(p.x*1.08+0.004*sin(time*0.48),p.y*1.42-0.075+0.004*sin(time*0.15),2.45));
    rd.xz=rot(yaw)*rd.xz;rd.xy=rot(pitch)*rd.xy;
    vec3 view=-rd,lightDir=normalize(vec3(-0.38,0.80,-0.46));
    float ray=shafts(p,time);
    vec3 deep=vec3(0.0015,0.010,0.021),water=vec3(0.008,0.075,0.092);
    vec3 bg=mix(deep,water,smoothstep(-0.72,0.88,p.y));
    bg+=vec3(0.22,0.42,0.34)*ray;
    float distantGlow=exp(-dot(p-vec2(0.0,0.38),p-vec2(0.0,0.38))*3.2);
    bg+=vec3(0.018,0.072,0.066)*distantGlow;
    float sunGlow=exp(-dot((p-vec2(0.02,1.02))*vec2(1.25,1.0),(p-vec2(0.02,1.02))*vec2(1.25,1.0))*2.6);
    bg+=vec3(0.035,0.105,0.082)*sunGlow;
    float refracted=pow(max(0.0,sin(p.x*3.1+sin(p.y*2.2+time*0.55))*sin(p.y*1.8-p.x*1.35-time*0.48)),6.0);
    bg+=vec3(0.012,0.048,0.040)*refracted*smoothstep(0.0,0.85,p.y);

    float best=1e4,material=0.0;vec3 hit=vec3(0.0),normal=vec3(0.0,1.0,0.0),surface=bg;
    if(rd.y< -0.0001){
        float t=-ro.y/rd.y;vec3 q=ro+rd*t;
        if(t>0.0&&t<best){
            best=t;hit=q;normal=vec3(0.0,1.0,0.0);material=1.0;
            vec2 tile=q.xz*0.70,cell=fract(tile)-0.5;
            float edge=min(0.5-abs(cell.x),0.5-abs(cell.y));
            float grout=1.0-smoothstep(0.005,0.017,edge);
            float bevel=1.0-smoothstep(0.016,0.060,edge);
            float grain=noise2(q.xz*0.46+vec2(q.z*0.055,q.x*0.04));
            float caustic=waterCaustic(q.xz*0.70,time);
            vec3 tileStone=mix(vec3(0.022,0.060,0.068),vec3(0.10,0.19,0.17),grain*0.68+0.12);
            tileStone=mix(tileStone,vec3(0.003,0.016,0.023),grout*0.88);
            tileStone=mix(tileStone,tileStone*0.80,bevel*0.16);
            tileStone+=vec3(0.12,0.28,0.23)*caustic*0.76;
            float wetSpec=pow(max(dot(reflect(-lightDir,normal),view),0.0),38.0);
            tileStone+=vec3(0.045,0.12,0.105)*wetSpec;
            if(uQuality>0.5)tileStone*=0.98+0.05*noise2(q.xz*8.0);
            surface=tileStone;
        }
    }

    for(int i=0;i<8;i++){
        float z=4.90+float(i)*3.15;
        float frontT=(z-0.48-ro.z)/max(rd.z,0.15);
        if(frontT<best){
            float zT=(z-ro.z)/max(rd.z,0.15);
            float xAtZ=ro.x+rd.x*zT,yAtZ=ro.y+rd.y*zT;
            float xMargin=0.42+0.38*abs(rd.x/rd.z);
            if(yAtZ>-0.30&&yAtZ<4.35){
                for(int j=0;j<2;j++){
                    float side=j==0?-1.42:1.42;
                    if(abs(xAtZ-side)<xMargin){
                        vec2 center=vec2(side,z);vec3 n,q;
                        float t=colHit(ro,rd,center,0.185,0.36,3.42,n,q);
                        if(t<best){best=t;hit=q;normal=n;material=2.0;}
                        t=colHit(ro,rd,center,0.265,0.19,0.45,n,q);
                        if(t<best){best=t;hit=q;normal=n;material=3.0;}
                        t=colHit(ro,rd,center,0.295,3.34,3.79,n,q);
                        if(t<best){best=t;hit=q;normal=n;material=3.0;}
                        t=diskHit(ro,rd,center,0.292,3.79,n,q);
                        if(t<best){best=t;hit=q;normal=n;material=3.0;}
                        t=diskHit(ro,rd,center,0.262,0.45,n,q);
                        if(t<best){best=t;hit=q;normal=n;material=3.0;}
                    }
                }
            }
        }
    }
    for(int j=0;j<2;j++){
        float side=j==0?-1.42:1.42;vec3 n,q;
        float t=boxHit(ro,rd,vec3(side,3.83,17.0),vec3(0.135,0.038,12.9),n,q);
        if(t<best){best=t;hit=q;normal=n;material=4.0;}
    }
    if(rd.z>0.0001){
        float t=(31.6-ro.z)/rd.z;vec3 q=ro+rd*t;
        if(t>0.0&&t<best&&abs(q.x)<1.56&&q.y>0.0&&q.y<4.08){
            best=t;hit=q;normal=vec3(0.0,0.0,-1.0);material=5.0;
        }
    }

    if(material>1.5){
        float angle=atan(normal.z,normal.x),y=hit.y;
        vec3 base=marble(hit,normal,material);
        if(material==5.0){
            float archTop=3.38+0.54*sqrt(max(0.0,1.0-pow(hit.x/1.34,2.0)));
            float edge=min(1.34-abs(hit.x),min(hit.y-0.18,archTop-hit.y));
            float frame=1.0-smoothstep(0.10,0.19,edge);
            if(frame>0.01){
                base=vec3(0.44,0.43,0.35)+vec3(0.10,0.11,0.08)*noise2(hit.xy*1.4);
                base*=0.88+0.12*noise2(vec2(hit.x*4.0,hit.y*1.6));
                surface=base*(0.72+0.28*max(dot(normal,lightDir),0.0))+vec3(0.04,0.11,0.09)*frame;
            }else{
                float glow=exp(-dot(vec2(hit.x,hit.y-2.0),vec2(hit.x,hit.y-2.0))*1.8);
                surface=vec3(0.002,0.014,0.025)+vec3(0.035,0.16,0.15)*glow;
            }
        }
        if(material==2.0){
            float rib=0.5+0.5*cos(angle*24.0+0.075*sin(y*2.3));
            float flute=smoothstep(0.18,0.84,rib);
            float worn=smoothstep(0.0,0.55,noise2(vec2(angle*1.8+y*0.32,y*0.62)));
            base*=mix(0.70,1.09,flute)*(0.94+0.06*worn);
        }
        if(material==3.0){
            float rings=0.5+0.5*cos(angle*14.0+y*3.2);
            float collar=1.0-smoothstep(0.015,0.052,abs(y-3.66));
            base*=0.88+0.10*rings+0.06*collar;
        }
        if(material==4.0){
            float seam=1.0-smoothstep(0.008,0.035,abs(hit.y-3.87));
            base*=0.92+0.06*cos(angle*8.0)+0.06*seam;
        }
        float diffuse=0.68+0.32*max(dot(normal,lightDir),0.0);
        float ndv=max(dot(normal,view),0.0);
        float fres=pow(1.0-ndv,4.0);
        float caustic=waterCaustic(hit.xz+vec2(hit.y*0.28,hit.y*0.14),time);
        float spec=pow(max(dot(reflect(-lightDir,normal),view),0.0),32.0);
        if(material!=5.0){
            surface=base*diffuse+vec3(0.045,0.11,0.105)*fres;
            surface+=vec3(0.085,0.20,0.17)*caustic*0.19+vec3(0.18,0.25,0.21)*spec*0.31;
        }
    }

    float hitMask=1.0-step(9990.0,best);
    vec3 transmittance=exp(-max(best,0.0)*vec3(0.078,0.039,0.024));
    vec3 scatter=vec3(0.010,0.072,0.080)*(1.0-transmittance)*(0.40+0.60*ray);
    vec3 underwater=surface*transmittance+scatter;
    vec3 c=mix(bg,underwater,hitMask);
    c+=vec3(0.012,0.042,0.040)*ray*(0.22+0.78*clamp(best/27.0,0.0,1.0))*hitMask;

    vec2 grid=floor(p*vec2(48.0,29.0));float seed=h2(grid);
    vec2 local=fract(p*vec2(48.0,29.0))-0.5;
    vec2 offset=vec2(seed-0.5,fract(seed*19.17)-0.5)*0.62;
    local-=offset;local.y+=sin(time*0.40+seed*6.283)*0.12;
    vec2 bubbleOffset=vec2(0.10,0.22*sin(time*0.38+seed*5.0));
    float mote=exp(-dot(local,local)*165.0)*step(0.9925,seed);
    float bubble=exp(-dot(local+bubbleOffset,local+bubbleOffset)*250.0)*step(0.994,fract(seed*13.7));
    c+=vec3(0.22,0.45,0.40)*mote*(0.30+0.70*hitMask)+vec3(0.25,0.55,0.50)*bubble;
    float vignette=1.0-0.095*smoothstep(0.78,1.68,length(p*vec2(0.68,0.90)));
    c*=vignette;
    color=vec4(tone(c*0.72),1.0);
}