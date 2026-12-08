vec3 rotateX(vec3 p,float a){float c=cos(a),s=sin(a);return vec3(p.x,c*p.y-s*p.z,s*p.y+c*p.z);}
vec3 rotateY(vec3 p,float a){float c=cos(a),s=sin(a);return vec3(c*p.x+s*p.z,p.y,-s*p.x+c*p.z);}

int pascalMod3(int n,int k,out int twos,out float digitPhase){
    int value=1;
    twos=0;
    digitPhase=0.;
    float place=1./9.;
    for(int digit=0;digit<4;digit++){
        int a=n%3;
        int b=k%3;
        if(b>a)return 0;
        if(a==2&&b==1){value=(value*2)%3;twos++;}
        digitPhase+=float(a*3+b)*place;
        place*=1./9.;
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
    float yaw=.49+.12*sin(uTime*.30);
    float pitch=.085+.050*sin(uTime*.24);
    vec3 ro=rotateX(rotateY(vec3(0.,0.,3.2),-yaw),-pitch);
    vec3 rd=normalize(rotateX(rotateY(normalize(vec3(screen.x,screen.y,-3.0)),-yaw),-pitch));

    float bestT=1.e6;
    int surface=0;
    vec3 hit=vec3(0.);
    vec3 normal=vec3(0.,0.,1.);

    if(rd.z<-.0001){
        float tf=(.30-ro.z)/rd.z;
        vec3 hf=ro+rd*tf;
        if(tf>0.&&triangleDistance(hf.xy)<=0.){bestT=tf;surface=1;hit=hf;normal=vec3(0.,0.,1.);}
    }
    float denL=rd.x-.5*rd.y;
    if(abs(denL)>.0001){
        float tl=-(ro.x-.5*ro.y+.41)/denL;
        vec3 hl=ro+rd*tl;
        if(tl>0.&&tl<bestT&&hl.y>=-.846667&&hl.y<=.82&&abs(hl.z)<=.30){bestT=tl;surface=2;hit=hl;normal=normalize(vec3(-1.,.5,0.));}
    }
    float denR=rd.x+.5*rd.y;
    if(abs(denR)>.0001){
        float tr=-(ro.x+.5*ro.y-.41)/denR;
        vec3 hr=ro+rd*tr;
        if(tr>0.&&tr<bestT&&hr.y>=-.846667&&hr.y<=.82&&abs(hr.z)<=.30){bestT=tr;surface=3;hit=hr;normal=normalize(vec3(1.,.5,0.));}
    }
    if(abs(rd.y)>.0001){
        float tb=(-.846667-ro.y)/rd.y;
        vec3 hb=ro+rd*tb;
        if(tb>0.&&tb<bestT&&abs(hb.x)<=.833333&&abs(hb.z)<=.30){bestT=tb;surface=4;hit=hb;normal=vec3(0.,-1.,0.);}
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
        float digitPhase=0.;
        int residue=0;
        if(inside)residue=pascalMod3(row,col,twos,digitPhase);

        float depth=.82-q.y;
        float height=80./48.;
        float leftDist=abs(q.x+.5*depth);
        float rightDist=abs(q.x-.5*depth);
        float baseDist=abs(depth-height);
        float outline=exp(-min(leftDist,min(rightDist,baseDist))*145.);
        float silhouette=exp(-abs(triangleDistance(q))*92.);
        vec3 front=vec3(.004,.008,.024)+vec3(.012,.025,.064)*exp(-dot(q,q)*1.25);
        front+=vec3(.012,.025,.06)*step(0.,depth)*(1.-step(height,depth))*step(abs(q.x),depth*.5);
        front+=vec3(.055,.19,.34)*silhouette*.10;
        front+=pal(.16+uTime*.014)*silhouette*.045;

        if(inside){
            float rowWave=.5+.5*cos(float(row)*.132-uTime*.88);
            float crossWave=.5+.5*cos(float(col)*.082+float(row)*.047-uTime*.46);
            float sweepCenter=40.+34.*sin(uTime*.42);
            float sweep=1.-smoothstep(2.5,9.0,abs(float(row)-sweepCenter));
            float digitPulse=.5+.5*cos(6.28318*(digitPhase*2.0+uTime*.035));
            float energy=.66+.12*rowWave+.08*crossWave+.34*sweep+.08*digitPulse;
            float rowFrac=fract(rowCoord);
            float rowEdge=min(rowFrac,1.-rowFrac);
            float rowLine=1.-smoothstep(.010,.055,rowEdge);
            float rowTier=(row%27==0)?1.0:((row%9==0)?.58:((row%3==0)?.28:0.));
            front+=vec3(.06,.15,.26)*rowLine*rowTier*.16;
            if(residue==0){
                float ghost=1.-smoothstep(.085,.19,abs(d));
                front+=vec3(.012,.026,.062)*face*.82;
                front+=vec3(.035,.11,.22)*ghost*.13;
            }else{
                vec3 cold=vec3(.055,.47,.98);
                vec3 warm=vec3(1.0,.39,.11);
                vec3 base=residue==1?cold:warm;
                float ternarySignature=digitPhase*.72+float(twos)*.13+float(row%3)*.018;
                vec3 spectrum=pal(ternarySignature+uTime*.035);
                base=mix(base,spectrum,.10+.035*digitPhase);
                vec2 bevelNormal=normalize(vec2(dFdx(d),dFdy(d))+vec2(.00001));
                float key=max(dot(bevelNormal,normalize(vec2(-.72,.69))),0.);
                key*=key;key*=key;key*=key;
                float rim=exp(-abs(d+.043)*43.);
                float grain=.95+.05*noise2(cell*19.0+vec2(float(row),float(col))*.13);
                float node=exp(-dot(cell,cell)*145.);
                float codeFacet=.95+.05*cos(digitPhase*18.84956+float(twos)*.7);
                float faceLight=.69+.31*(.5+.5*dot(normalize(cell+vec2(.001)),normalize(vec2(-.68,.74))));
                float facet=1.-.055*abs(cell.x*2.)-.025*abs(cell.y*2.);
                float shimmer=.95+.05*cos(float(col)*.17-uTime*.44);
                float sparkle=pow(max(0.,sin(float(row)*.73+float(col)*.29-uTime*.88)),10.);
                sparkle=sparkle*sparkle*sparkle*sparkle*.11;
                vec3 tile=base*(faceLight*facet*codeFacet);
                tile+=spectrum*node*.085;
                tile+=vec3(.62,.84,1.0)*(rim*.34+key*.48);
                tile+=spectrum*(.055+sparkle*.18);
                front+=tile*face*energy*shimmer*grain;
                front+=base*rim*.18*energy;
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
        float spectral=.5+.5*sin(along*8.5-uTime*.55+float(surface)*.7);
        vec3 spectrum=pal(.08+along*.48+uTime*.035+float(surface)*.055);
        vec3 glass=mix(vec3(.012,.035,.105),spectrum,.58);
        float band=pow(max(0.,cos(along*14.0-uTime*.50)),8.);
        float caustic=pow(max(0.,sin(along*19.0-uTime*.58)),12.);
        float frontLip=exp(-abs(hit.z-.30)*48.);
        float backLip=exp(-abs(hit.z+.30)*48.);
        c=glass*(.16+.40*diffuse);
        c+=spectrum*(.27+.42*fresnel);
        c+=vec3(.78,.91,1.0)*spec*1.05;
        c+=spectrum*band*.24;
        c+=vec3(.12,.34,.68)*caustic*.12;
        float glint=pow(max(0.,sin(along*8.0-uTime*.62+float(surface)*.4)),14.);
        c+=vec3(.55,.82,1.0)*glint*.12;
        c+=vec3(.12,.62,1.0)*frontLip*.24;
        c+=vec3(1.0,.39,.15)*backLip*.16;
        c+=pal(.12+spectral*.24)*(.08+.15*fresnel);
        c+=vec3(.035,.12,.24)*pow(fresnel,2.0)*.18;
    }

    float halo=exp(-abs(screen.y+.96)*3.2)*exp(-screen.x*screen.x*1.5);
    float stars=star(screen*vec2(31.0,19.0));
    float orbitRadius=length(screen*vec2(.82,1.0));
    float orbit=exp(-abs(fract(orbitRadius*3.2-uTime*.020)-.5)*74.)*exp(-orbitRadius*1.6);
    c+=vec3(.12,.24,.42)*stars*.24;
    c+=vec3(.025,.07,.14)*orbit*.22;
    c+=vec3(.018,.035,.075)*halo;
    color=vec4(clamp(c,0.,1.),1.);
}