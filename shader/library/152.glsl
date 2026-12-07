// Drowned Colonnade: a drowned marble arcade beneath drifting shafts of waterlight.
float colHit(vec3 ro,vec3 rd,vec2 center,float radius,float y0,float y1,out vec3 normal,out vec3 point){
    vec2 o=ro.xz-center;float a=dot(rd.xz,rd.xz),b=dot(o,rd.xz);
    float h=b*b-a*(dot(o,o)-radius*radius);normal=vec3(0.0);point=vec3(0.0);
    if(h<0.0||a<0.0001)return 1e4;
    float s=sqrt(max(h,0.0));float t=(-b-s)/a;if(t<=0.0)t=(-b+s)/a;
    float y=ro.y+t*rd.y;if(t<=0.0||y<y0||y>y1)return 1e4;
    point=ro+rd*t;normal=normalize(vec3(point.x-center.x,0.0,point.z-center.y));return t;
}
float endHit(vec3 ro,vec3 rd,vec2 center,out vec3 normal,out vec3 point,out float part){
    vec2 o=ro.xz-center;float a=dot(rd.xz,rd.xz),b=dot(o,rd.xz);
    float h=b*b-a*(dot(o,o)-0.36*0.36);normal=vec3(0.0);point=vec3(0.0);part=0.0;
    if(h<0.0||a<0.0001)return 1e4;
    float s=sqrt(max(h,0.0));float t0=(-b-s)/a,t1=(-b+s)/a;float best=1e4;
    float y0=ro.y+t0*rd.y;
    if(t0>0.0&&(y0<0.30||y0>3.53)){best=t0;part=y0<0.30?1.0:3.0;}
    float y1=ro.y+t1*rd.y;
    if(t1>0.0&&(y1<0.30||y1>3.53)&&t1<best){best=t1;part=y1<0.30?1.0:3.0;}
    if(best<1e4){point=ro+rd*best;normal=normalize(vec3(point.x-center.x,0.0,point.z-center.y));}
    return best;
}
float waterCaustic(vec2 q,float time){
    vec2 warp=vec2(sin(q.y*0.74+time*0.16),sin(q.x*0.68-time*0.13));
    vec2 v=q*1.34+warp*0.32;
    float a=sin(v.x*1.72+time*0.29+sin(v.y*1.13-time*0.17));
    float b=sin(v.y*1.51-time*0.24+sin(v.x*1.26+time*0.15));
    float net=pow(max(0.0,1.0-abs(a+b)*0.5),9.0);
    float fine=pow(max(0.0,1.0-abs(sin(v.x*2.65+v.y*2.0+time*0.18)*sin(v.y*2.4-v.x*1.8-time*0.14))),12.0);
    return net*0.82+fine*0.32;
}
vec3 marble(vec3 p,vec3 n,float y){
    float a=atan(n.z,n.x);
    float vein=noise2(vec2(a*2.3+y*0.62,p.y*1.65+p.x*0.13));
    float mottling=0.5+0.5*sin(p.x*3.1+p.z*2.4+y*2.7);
    float algae=smoothstep(0.62,0.90,0.5+0.5*sin(p.x*0.9+p.z*1.3+y*0.22));
    vec3 base=mix(vec3(0.60,0.62,0.52),vec3(0.84,0.80,0.66),vein*0.62+0.20);
    base=mix(base,vec3(0.23,0.40,0.34),algae*0.30);
    base*=0.93+0.12*mottling;
    float wetBand=smoothstep(0.18,0.52,1.0-abs(y-0.42)*0.12);
    return base*(1.0-0.06*wetBand);
}
void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=uvp(pixel);float time=uTime;
    vec3 ro=vec3(0.065*sin(time*0.12),1.38,0.055*cos(time*0.075));
    vec3 rd=normalize(vec3(p.x*0.90+0.009*sin(time*0.10),p.y-0.132+0.007*sin(time*0.085),1.74));
    vec3 view=-rd,lightDir=normalize(vec3(-0.34,0.56,-0.75));
    float drift=sin(p.y*1.32+time*0.105)*0.11;
    float rayA=exp(-pow((p.x-(0.36+drift))*5.2,2.0));
    float rayB=exp(-pow((p.x-(-0.58-drift*0.72))*4.6,2.0));
    float rayC=exp(-pow((p.x-(0.02+drift*0.34))*7.2,2.0));
    float rays=(rayA*0.62+rayB*0.43+rayC*0.26)*smoothstep(-0.28,0.92,p.y);
    float rayTexture=0.72+0.28*sin(p.x*2.1+p.y*1.7+time*0.05);
    vec3 deep=vec3(0.003,0.023,0.040),water=vec3(0.014,0.145,0.17);
    vec3 bg=mix(deep,water,smoothstep(-0.62,0.82,p.y));
    bg+=vec3(0.095,0.25,0.22)*rays*rayTexture;
    float distantGlow=exp(-dot(p-vec2(0.0,0.34),p-vec2(0.0,0.34))*3.6);
    bg+=vec3(0.025,0.10,0.087)*distantGlow;
    float best=1e4;vec3 hit=vec3(0.0),normal=vec3(0.0,1.0,0.0),surface=bg;
    if(rd.y< -0.0001){
        float t=-ro.y/rd.y;vec3 q=ro+rd*t;
        if(t>0.0&&t<best){
            best=t;hit=q;normal=vec3(0.0,1.0,0.0);
            vec2 tile=q.xz*0.82,cell=fract(tile)-0.5,id=floor(tile);
            float edge=min(0.5-abs(cell.x),0.5-abs(cell.y));
            float grout=1.0-smoothstep(0.009,0.031,edge);
            float bevel=1.0-smoothstep(0.021,0.083,edge);
            float grain=0.5+0.5*sin(q.x*0.71+sin(q.z*0.57)*1.4+q.z*0.21+id.x*0.17);
            float caustic=waterCaustic(q.xz,time);
            vec3 tileStone=mix(vec3(0.075,0.17,0.16),vec3(0.19,0.32,0.27),grain*0.68+0.16);
            tileStone=mix(tileStone,vec3(0.012,0.052,0.059),grout*0.92);
            tileStone=mix(tileStone,tileStone*0.68,bevel*0.18);
            float wetSpec=pow(max(dot(reflect(-lightDir,normal),view),0.0),36.0);
            tileStone+=vec3(0.14,0.35,0.28)*caustic*0.78;
            tileStone+=vec3(0.055,0.15,0.13)*pow(caustic,2.1);
            tileStone+=vec3(0.075,0.18,0.15)*wetSpec;
            if(uQuality>0.5){float micro=noise2(q.xz*13.0);tileStone*=0.96+0.08*micro;}
            surface=tileStone;
        }
    }
    for(int i=0;i<8;i++){
        float z=2.15+float(i)*2.62;
        for(int j=0;j<2;j++){
            vec2 center=vec2(j==0?-1.78:1.78,z);vec3 n,q;
            float part=0.0;float t=endHit(ro,rd,center,n,q,part);vec3 nn=n,qq=q;
            float tt=colHit(ro,rd,center,0.235,0.30,3.53,n,q);if(tt<t){t=tt;part=2.0;nn=n;qq=q;}
            if(t<best){
                best=t;hit=qq;normal=nn;
                float y=qq.y,angle=atan(nn.z,nn.x);
                float rib=0.5+0.5*cos(angle*20.0+0.12*sin(y*2.0));
                float flute=smoothstep(0.16,0.79,rib);
                float grain=0.5+0.5*cos(angle*7.0+y*1.8);
                vec3 base=marble(qq,nn,y);
                if(part==1.0)base*=0.82+0.08*grain;
                if(part==2.0)base*=mix(0.72,1.08,flute);
                if(part==3.0){float collar=1.0-smoothstep(0.012,0.042,abs(y-3.88));base*=0.90+0.10*cos(angle*12.0)+collar*0.10;}
                float diffuse=0.76+0.24*max(dot(nn,lightDir),0.0);
                float rim=pow(1.0-max(dot(nn,view),0.0),3.4);
                float caustic=waterCaustic(qq.xz+vec2(qq.y*0.42,qq.y*0.18),time);
                float spec=pow(max(dot(reflect(-lightDir,nn),view),0.0),30.0);
                surface=base*diffuse+vec3(0.07,0.17,0.14)*rim;
                surface+=vec3(0.13,0.29,0.21)*caustic*0.22+vec3(0.25,0.31,0.21)*spec*0.42;
                surface+=vec3(0.025,0.065,0.052)*grain*0.14;
            }
        }
    }
    float fog=exp(-best*0.064);
    vec3 c=mix(bg,surface,fog);
    c+=vec3(0.045,0.15,0.13)*rays*(0.20+0.80*clamp(best/23.0,0.0,1.0));
    vec2 grid=floor(p*vec2(58.0,34.0));float seed=h2(grid);
    vec2 local=fract(p*vec2(58.0,34.0))-0.5;
    vec2 offset=vec2(seed-0.5,fract(seed*19.17)-0.5)*0.62;
    local-=offset;local.y+=sin(time*0.16+seed*6.283)*0.055;
    float mote=exp(-dot(local,local)*170.0)*step(0.992,seed);
    c+=vec3(0.36,0.57,0.45)*mote*(0.32+0.68*fog);
    float vignette=1.0-0.13*smoothstep(0.62,1.58,length(p*vec2(0.66,0.91)));
    c*=vignette;
    color=vec4(pow(max(c,0.0),vec3(0.94)),1.0);
}
