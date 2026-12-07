vec3 rotateX(vec3 p,float a){float c=cos(a),s=sin(a);return vec3(p.x,c*p.y-s*p.z,s*p.y+c*p.z);}
vec3 rotateY(vec3 p,float a){float c=cos(a),s=sin(a);return vec3(c*p.x+s*p.z,p.y,-s*p.x+c*p.z);}

int pascalMod3(int n,int k,out int twos){
    int value=1;
    twos=0;
    for(int digit=0;digit<4;digit++){
        int a=n%3;
        int b=k%3;
        if(b>a)return 0;
        if(a==2&&b==1){value=(value*2)%3;twos++;}
        n/=3;
        k/=3;
    }
    return value;
}

float prismHex(vec2 p){
    p=abs(p);
    return max(p.y,p.x*.8660254+p.y*.5)-.445;
}

float triangleDistance(vec2 p){
    float bottom=-.846667-p.y;
    float left=-(p.x-.5*p.y+.41)*.8944272;
    float right=-(.41-.5*p.y-p.x)*.8944272;
    return max(bottom,max(left,right));
}

void mainImage(out vec4 color,in vec2 pixel){
    vec2 screen=uvp(pixel);
    float yaw=.31+.075*sin(uTime*.18);
    float pitch=.035+.035*sin(uTime*.14);
    vec3 ro=rotateX(rotateY(vec3(0.,0.,3.2),-yaw),-pitch);
    vec3 rd=normalize(rotateX(rotateY(normalize(vec3(screen.x,screen.y,-3.0)),-yaw),-pitch));

    float bestT=1.e6;
    int surface=0;
    vec3 hit=vec3(0.);
    vec3 normal=vec3(0.,0.,1.);

    if(rd.z<-.0001){
        float tf=(.24-ro.z)/rd.z;
        vec3 hf=ro+rd*tf;
        if(tf>0.&&triangleDistance(hf.xy)<=0.){bestT=tf;surface=1;hit=hf;normal=vec3(0.,0.,1.);}
    }
    float denL=rd.x-.5*rd.y;
    if(abs(denL)>.0001){
        float tl=-(ro.x-.5*ro.y+.41)/denL;
        vec3 hl=ro+rd*tl;
        if(tl>0.&&tl<bestT&&hl.y>=-.846667&&hl.y<=.82&&abs(hl.z)<=.24){bestT=tl;surface=2;hit=hl;normal=normalize(vec3(-1.,.5,0.));}
    }
    float denR=rd.x+.5*rd.y;
    if(abs(denR)>.0001){
        float tr=-(ro.x+.5*ro.y-.41)/denR;
        vec3 hr=ro+rd*tr;
        if(tr>0.&&tr<bestT&&hr.y>=-.846667&&hr.y<=.82&&abs(hr.z)<=.24){bestT=tr;surface=3;hit=hr;normal=normalize(vec3(1.,.5,0.));}
    }
    if(abs(rd.y)>.0001){
        float tb=(-.846667-ro.y)/rd.y;
        vec3 hb=ro+rd*tb;
        if(tb>0.&&tb<bestT&&abs(hb.x)<=.833333&&abs(hb.z)<=.24){bestT=tb;surface=4;hit=hb;normal=vec3(0.,-1.,0.);}
    }

    float haze=noise2(screen*8.0+vec2(0.,uTime*.012));
    float radial=exp(-dot(screen*vec2(.82,1.),screen*vec2(.82,1.))*1.45);
    vec3 c=vec3(.0035,.0065,.018)+vec3(.012,.026,.071)*radial;
    c+=vec3(.009,.018,.043)*haze*haze*haze;

    if(surface==1){
        vec2 q=hit.xy;
        float rowCoord=(.82-q.y)*48.;
        int row=int(floor(rowCoord));
        float colCoord=q.x*48.+.5*(float(row)+1.);
        int col=int(floor(colCoord));
        vec2 cell=fract(vec2(colCoord,rowCoord))-.5;
        float d=prismHex(cell);
        float aa=max(.012,fwidth(d)*1.05);
        float face=1.-smoothstep(-aa,aa,d);
        bool inside=row>=0&&row<81&&col>=0&&col<=row;
        int twos=0;
        int residue=0;
        if(inside)residue=pascalMod3(row,col,twos);

        float depth=.82-q.y;
        float height=80./48.;
        float edgeRange=step(0.,depth)*(1.-step(height,depth));
        float leftDist=abs(q.x+.5*depth);
        float rightDist=abs(q.x-.5*depth);
        float baseDist=abs(depth-height);
        float outline=exp(-min(leftDist,min(rightDist,baseDist))*115.);
        vec3 front=vec3(.004,.008,.024)+vec3(.012,.025,.064)*exp(-dot(q,q)*1.25);
        front+=vec3(.012,.025,.06)*step(0.,depth)*(1.-step(height,depth))*step(abs(q.x),depth*.5);

        if(inside){
            float rowWave=.5+.5*cos(float(row)*.132-uTime*.66);
            float crossWave=.5+.5*cos(float(col)*.082+float(row)*.047-uTime*.29);
            float sweepCenter=40.+34.*sin(uTime*.17);
            float sweep=1.-smoothstep(2.5,9.0,abs(float(row)-sweepCenter));
            float energy=.75+.14*rowWave+.08*crossWave+.20*sweep;
            if(residue==0){
                float ghost=1.-smoothstep(.10,.22,abs(d));
                front+=vec3(.014,.027,.054)*face*.78;
                front+=vec3(.022,.045,.083)*ghost*.075;
            }else{
                vec3 cold=vec3(.055,.47,.98);
                vec3 warm=vec3(1.0,.39,.11);
                vec3 base=residue==1?cold:warm;
                float ternarySignature=float(twos)*.22+float(row%3)*.035+float(col%3)*.018;
                vec3 spectrum=pal(ternarySignature+uTime*.018);
                base=mix(base,spectrum,.09);
                vec2 bevelNormal=normalize(vec2(dFdx(d),dFdy(d))+vec2(.00001));
                float key=max(dot(bevelNormal,normalize(vec2(-.72,.69))),0.);
                key*=key;key*=key;key*=key;
                float rim=exp(-abs(d+.052)*34.);
                float faceLight=.72+.28*(.5+.5*dot(normalize(cell+vec2(.001)),normalize(vec2(-.68,.74))));
                float facet=1.-.045*abs(cell.x*2.);
                float shimmer=.94+.06*cos(float(col)*.17-uTime*.31);
                float sparkle=max(0.,sin(float(row)*.73+float(col)*.29-uTime*.72));
                sparkle=sparkle*sparkle*sparkle*sparkle*.11;
                vec3 tile=base*(faceLight*facet);
                tile+=vec3(.38,.72,1.0)*(rim*.27+key*.34);
                tile+=spectrum*(.045+sparkle);
                front+=tile*face*energy*shimmer;
                front+=base*rim*.13*energy;
            }
        }
        vec3 viewDir=normalize(ro-hit);
        vec3 lightDir=normalize(vec3(-.55,.78,1.0));
        float fresnel=pow(1.-max(dot(normal,viewDir),0.),4.);
        float spec=pow(max(dot(normal,normalize(lightDir+viewDir)),0.),20.);
        front+=vec3(.08,.34,.70)*fresnel*.18;
        front+=vec3(.62,.84,1.0)*spec*.18;
        front+=pal(.1+uTime*.012)*outline*.075;
        c=front;
    }else if(surface>1){
        vec3 viewDir=normalize(ro-hit);
        vec3 lightDir=normalize(vec3(-.55,.78,1.0));
        float diffuse=max(dot(normal,lightDir),0.);
        float fresnel=pow(1.-max(dot(normal,viewDir),0.),3.);
        vec3 halfDir=normalize(lightDir+viewDir);
        float spec=pow(max(dot(normal,halfDir),0.),24.);
        float along=clamp((hit.y+.846667)/1.666667,0.,1.);
        float spectral=.5+.5*sin(along*8.5-uTime*.34+float(surface)*.7);
        vec3 spectrum=pal(.08+along*.62+uTime*.024);
        vec3 glass=mix(vec3(.012,.035,.105),spectrum,.58);
        float band=max(0.,cos(along*14.0-uTime*.42));
        band=band*band*band*band;
        float frontLip=exp(-abs(hit.z-.24)*42.);
        float backLip=exp(-abs(hit.z+.24)*42.);
        c=glass*(.18+.42*diffuse);
        c+=spectrum*(.22+.34*fresnel);
        c+=vec3(.68,.86,1.0)*spec*.90;
        c+=spectrum*band*.18;
        c+=vec3(.12,.62,1.0)*frontLip*.24;
        c+=vec3(1.0,.39,.15)*backLip*.16;
        c+=pal(.12+spectral*.24)*(.06+.12*fresnel);
    }

    float halo=exp(-abs(screen.y+.96)*3.2)*exp(-screen.x*screen.x*1.5);
    c+=vec3(.018,.035,.075)*halo;
    color=vec4(clamp(c,0.,1.),1.);
}