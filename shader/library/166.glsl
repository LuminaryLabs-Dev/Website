// Sierpinski Atrium — recursive glass screens suspended inside a monumental vaulted hall.
float sdRoundBoxC(vec3 p,vec3 b,float r){vec3 q=abs(p)-b;return length(max(q,0.))+min(max(q.x,max(q.y,q.z)),0.)-r;}
float sdCapsuleC(vec3 p,vec3 a,vec3 b,float r){vec3 ba=b-a,pa=p-a;float h=clamp(dot(pa,ba)/max(dot(ba,ba),.00001),0.,1.);return length(pa-ba*h)-r;}
vec2 atriumMap(vec3 p){
    float d=p.y+1.12;float material=1.;
    float back=sdRoundBoxC(p-vec3(0.,1.12,-5.15),vec3(2.92,2.28,.12),.08);
    if(back<d){d=back;material=4.;}
    float colBound=sdBox(p-vec3(0.,.46,-.75),vec3(2.68,1.8,4.1));
    if(colBound<d){
        vec3 q=vec3(abs(p.x)-2.48,p.y-.52,mod(p.z+4.45+.74,1.48)-.74);
        float pier=sdRoundBoxC(q,vec3(.12,1.55,.13),.045);
        float base=sdRoundBoxC(q-vec3(0.,-.96,0.),vec3(.185,.095,.185),.035);
        float cap=sdRoundBoxC(q-vec3(0.,.98,0.),vec3(.195,.10,.195),.035);
        float columns=max(min(pier,min(base,cap)),colBound);
        if(columns<d){d=columns;material=2.;}
    }
    // Repeated stone-and-bronze ribs establish a barrel vault above the screens.
    float archBound=sdBox(p-vec3(0.,2.31,-1.33),vec3(2.4,1.25,3.6));
    if(archBound<d&&p.y>1.22){
        float zMod=mod(p.z-2.12+.69,1.38)-.69;
        float arch=max(length(vec2(length(vec2(p.x,p.y-1.16))-2.22,zMod))-.082,archBound);
        if(arch<d){d=arch;material=3.;}
    }
    float railBound=sdBox(p-vec3(0.,2.45,-.975),vec3(2.35,.1,3.75));
    if(railBound<d){
        for(int s=0;s<2;s++){
            float x=s==0?-2.26:2.26;
            float rail=sdCapsuleC(p,vec3(x,2.45,-4.6),vec3(x,2.45,2.65),.075);
            if(rail<d){d=rail;material=3.;}
        }
    }
    return vec2(d,material);
}
vec3 atriumNormal(vec3 p){
    vec2 e=vec2(.0018,-.0018);
    return normalize(e.xyy*atriumMap(p+e.xyy).x+e.yyx*atriumMap(p+e.yyx).x+e.yxy*atriumMap(p+e.yxy).x+e.xxx*atriumMap(p+e.xxx).x);
}
float atriumAO(vec3 p,vec3 n){
    float occ=0.,weight=1.;
    for(int i=1;i<=2;i++){if(uQuality<.5&&i>1)break;float h=.035*float(i);float d=atriumMap(p+n*h).x;occ+=max(0.,h-d)*weight;weight*=.68;}
    return clamp(1.-occ*2.4,0.,1.);
}
float atriumShadow(vec3 ro,vec3 rd){
    float res=1.,t=.055;
    for(int i=0;i<4;i++){if(uQuality<.5&&i>1)break;
        float h=atriumMap(ro+rd*t).x;
        if(h<.012)return .22;
        res=min(res,9.*h/max(t,.04));
        t+=clamp(h,.045,.42);
        if(t>8.)break;
    }
    return clamp(res,.22,1.);
}
vec3 atriumMaterial(vec3 p,vec3 n,vec3 v,float material,float phase){
    if(material<1.5){
        vec2 tile=abs(fract(p.xz*.78)-.5);
        float seam=1.-smoothstep(.01,.032,min(tile.x,tile.y));
        float radius=length(p.xz-vec2(0.,-1.15));
        float ring=1.-smoothstep(.009,.026,abs(fract(radius*.72)-.5));
        float caustic=.5+.5*sin(p.x*1.12+phase)*sin(p.z*.86-2.*phase);
        float grain=fb(p.xz*.82);
        vec3 base=mix(vec3(.009,.019,.029),vec3(.047,.083,.095),.28+.18*grain);
        base=mix(base,vec3(.004,.009,.015),seam*.78);
        base+=vec3(.065,.035,.012)*ring*.22;
        vec3 c=studio(base,.48,.145,n,v)*.76;
        vec3 reflection=sky(reflect(-v,n));
        c+=reflection*vec3(.18,.28,.3)*.19;
        c+=vec3(.025,.13,.16)*(ring*.16+caustic*.035);
        return c;
    }
    if(material<2.5){
        float flute=.5+.5*cos(atan(p.z,p.x)*30.);
        float band=1.-smoothstep(.015,.04,abs(fract(p.y*1.1)-.5));
        float grain=fb3(p*1.65);
        vec3 stone=mix(vec3(.12,.13,.12),vec3(.29,.25,.19),.24*flute+.18*grain);
        stone+=vec3(.055,.027,.009)*band*.22;
        vec3 c=studio(stone,.12,.3,n,v)*.98;
        c+=vec3(.025,.095,.105)*pow(max(dot(n,normalize(vec3(-.42,.82,.32))),0.),5.)*.14;
        return c;
    }
    if(material<3.5){
        float brushed=.5+.5*sin(p.z*34.+fb(vec2(p.x,p.y)*4.)*2.);
        vec3 alloy=mix(vec3(.12,.14,.13),vec3(.42,.29,.13),.42+.12*brushed);
        vec3 c=studio(alloy,.86,.16,n,v)*.96;
        float glint=pow(max(dot(reflect(-v,n),normalize(vec3(-.45,.8,.35))),0.),24.);
        c+=vec3(.12,.19,.17)*glint*.18;
        return c;
    }
    float grain=fb3(p*1.35);
    float vertical=1.-smoothstep(.01,.05,abs(fract(p.y*.62)-.5));
    vec3 base=mix(vec3(.018,.033,.045),vec3(.09,.12,.13),grain*.34);
    base+=vec3(.035,.018,.008)*vertical*.16;
    return studio(base,.24,.34,n,v)*.78;
}
float sierpinskiCarpet(vec2 uv,out float level,out float rim){
    vec2 p=uv*.5+.5;float cover=1.;level=4.;rim=0.;
    int levels=uQuality<.5?3:4;
    for(int i=0;i<4;i++){
        if(i>=levels)break;
        vec2 cell=fract(p*3.);
        float d=max(abs(cell.x-.5),abs(cell.y-.5))-1./6.;
        float aa=max(fwidth(d)*1.15,.00055);
        float hole=1.-smoothstep(-aa,aa,d);
        float edge=1.-smoothstep(aa*1.15,aa*3.6,abs(d));
        rim=max(rim,edge*cover);
        if(cover>.035){level=float(i+1);if(hole>.5)level=float(i);}
        cover*=1.-hole;p=cell;
    }
    return cover;
}
vec3 panelMaterial(vec2 q,float panel,float level,float rim,vec3 rd,float phase){
    vec3 n=vec3(0.,0.,1.),v=-rd;
    float strata=.5+.5*cos(level*2.05+panel*1.25);
    float grain=fb(q*5.5+vec2(panel*2.,sin(phase)*.08));
    vec3 base=mix(vec3(.012,.055,.078),vec3(.17,.39,.4),.22+.5*strata);
    base=mix(base,vec3(.52,.39,.22),smoothstep(1.7,2.8,level)*.2);
    base*=.9+.1*grain;
    vec3 tint=panel<.5?vec3(.84,1.02,1.12):(panel<1.5?vec3(.92,1.08,1.08):vec3(1.12,.91,.72));
    base*=tint;
    float edge=max(abs(q.x),abs(q.y));
    float frame=smoothstep(.918,.95,edge)*(1.-smoothstep(.979,1.004,edge));
    float innerBevel=1.-smoothstep(.004,.023,abs(edge-.923));
    float outerBevel=1.-smoothstep(.004,.025,abs(edge-.973));
    vec3 glass=studio(base,.24,.085,n,v)*1.12;
    float fres=pow(1.-sat(abs(dot(n,v))),3.);
    glass+=vec3(.035,.2,.22)*fres*.72;
    vec3 metal=studio(vec3(.22,.16,.085),.93,.12,n,v)*.96;
    vec3 c=mix(glass,metal,frame);
    c+=vec3(.075,.22,.18)*(innerBevel*.2+outerBevel*.24);
    float pulse=.5+.5*sin(phase+panel*2.094);
    float filament=exp(-pow(q.x-.52*sin(phase+panel*2.094),2.)*48.);
    float depthLine=exp(-pow(abs(q.y)-.78,2.)*230.);
    c+=vec3(.055,.34,.34)*rim*(.34+.42*pulse);
    c+=vec3(.025,.14,.16)*filament*(.22+.16*pulse);
    c+=vec3(.035,.13,.11)*depthLine*.18;
    float centralGlow=exp(-dot(q,q)*3.4);
    c+=vec3(.012,.075,.085)*centralGlow*.16;
    return c;
}
void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=uvp(pixel);float aspect=uResolution.x/max(1.,uResolution.y);
    float portrait=1.-min(aspect,1.);
    float phase=6.28318530718*uTime/max(uDuration,1.);
    vec3 ro=vec3(.0,1.62,9.9+portrait*.9);
    ro.xz=rot(.12*sin(phase))*ro.xz;
    vec3 target=vec3(0.,1.38,-.78);
    vec3 fw=normalize(target-ro),rt=normalize(cross(fw,vec3(0.,1.,0.))),up=cross(rt,fw);
    float focal=3.02+.28*portrait;
    vec3 rd=normalize(fw*focal+rt*p.x+up*p.y);
    vec3 bg=vec3(.003,.009,.016)+vec3(.012,.035,.045)*pow(max(rd.y,0.),1.25);
    float skylight=pow(max(dot(rd,normalize(vec3(-.32,.84,-.42))),0.),24.);
    float shaft=pow(max(dot(rd,normalize(vec3(.18,.94,-.28))),0.),11.)*(.58+.42*sin(phase));
    float oculus=pow(max(dot(rd,normalize(vec3(0.,.1,-1.))),0.),54.);
    bg+=vec3(.14,.29,.31)*skylight+vec3(.045,.13,.14)*shaft+vec3(.025,.095,.105)*oculus;
    float best=1e4;vec3 result=bg;
    // Three offset recursive screens remain the focal point of the vaulted atrium.
    for(int i=0;i<3;i++){
        float k=float(i);
        float yaw=(k-1.)*.43+.052*sin(phase+k*2.094);
        vec3 right=vec3(cos(yaw),0.,-sin(yaw));
        vec3 normal=vec3(sin(yaw),0.,cos(yaw));
        vec3 center=vec3((k-1.)*1.02+.075*sin(phase+k*2.094),1.16+.022*cos(phase+k*2.094),.72-abs(k-1.)*.58);
        float denom=dot(rd,normal);
        if(abs(denom)<.001)continue;
        float t=dot(center-ro,normal)/denom;
        if(t<=0.||t>=best)continue;
        vec3 h=ro+rd*t;
        vec2 local=vec2(dot(h-center,right),h.y-center.y);
        vec2 q=local/(1.28+.015*k);
        float edge=max(abs(q.x),abs(q.y));
        if(edge>1.025)continue;
        float level=0.,rim=0.;float carpet=sierpinskiCarpet(q,level,rim);
        float frame=smoothstep(.925,.958,edge)*(1.-smoothstep(.982,1.006,edge));
        float coverage=max(carpet,frame);
        if(coverage<.012)continue;
        vec3 panel=panelMaterial(q,k,level,rim,rd,phase);
        float backlight=exp(-dot(q,q)*1.8)*(.025+.012*sin(phase+k));
        panel+=vec3(.035,.105,.12)*backlight;
        result=mix(result,panel,coverage);best=t;
    }
    float travel=0.;int maxSteps=uQuality<.5?20:28;
    for(int j=0;j<80;j++){
        if(j>=maxSteps||travel>=best||travel>29.)break;
        vec3 pos=ro+rd*travel;vec2 hit=atriumMap(pos);float d=hit.x;
        if(d<.0024){
            vec3 n=hit.y<1.5?vec3(0.,1.,0.):atriumNormal(pos);
            float ao=hit.y<1.5?1.:atriumAO(pos,n);
            vec3 lightDir=normalize(vec3(-.42,.82,.34));float shadow=atriumShadow(pos+n*.012,lightDir);vec3 c=atriumMaterial(pos,n,-rd,hit.y,phase)*ao*(.66+.34*shadow);
            float fog=1.-exp(-travel*.026);
            result=mix(c,bg,fog);best=travel;break;
        }
        travel+=max(d*.9,.012);
    }
    float vignette=1.-.055*smoothstep(.72,2.45,length(p));
    result*=vignette;
    color=vec4(tone(max(result,0.)),1.);
}
