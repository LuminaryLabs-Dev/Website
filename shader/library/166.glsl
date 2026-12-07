// Sierpinski Atrium — vaulted architecture built around three recursive carpet screens.
float sdRoundBoxC(vec3 p,vec3 b,float r){vec3 q=abs(p)-b;return length(max(q,0.))+min(max(q.x,max(q.y,q.z)),0.)-r;}
float atriumField(vec3 p){
    float d=p.y+1.08;
    // Slender side piers and their capitals form a restrained colonnade.
    if(p.z<2.1&&p.z>-2.9){
        vec3 pier=vec3(abs(p.x)-1.96,p.y-.42,mod(p.z+2.25,1.45)-.725);
        d=min(d,sdRoundBoxC(pier,vec3(.075,1.38,.085),.035));
        vec3 capital=vec3(abs(p.x)-1.96,p.y-1.82,mod(p.z+2.25,1.45)-.725);
        d=min(d,sdRoundBoxC(capital,vec3(.13,.07,.14),.03));
        vec3 base=vec3(abs(p.x)-1.96,p.y-.99,mod(p.z+2.25,1.45)-.725);
        d=min(d,sdRoundBoxC(base,vec3(.13,.07,.14),.03));
    }
    // Two true upper semicircular ribs vault the rear of the atrium.
    for(int a=0;a<2;a++){
        float az=-1.72-float(a)*.82;
        if(p.y>1.82){
            float arch=length(vec2(length(vec2(p.x,p.y-1.82))-1.96,p.z-az))-.058;
            d=min(d,arch);
        }
    }
    return d;
}
vec3 atriumNormal(vec3 p){
    vec2 e=vec2(.0018,-.0018);
    return normalize(e.xyy*atriumField(p+e.xyy)+e.yyx*atriumField(p+e.yyx)+e.yxy*atriumField(p+e.yxy)+e.xxx*atriumField(p+e.xxx));
}
vec3 atriumMaterial(vec3 p,vec3 n,vec3 v,float phase){
    vec3 base;float metal,rough;
    if(p.y< -1.055){
        vec2 tile=abs(fract(p.xz*1.18)-.5);float seam=1.-smoothstep(.014,.032,min(tile.x,tile.y));
        float caustic=.5+.5*sin(p.x*1.05+phase)*sin(p.z*.72-phase);
        base=mix(vec3(.012,.025,.04),vec3(.045,.09,.12),.2+.12*caustic);
        base=mix(base,vec3(.006,.015,.025),seam*.78);metal=.48;rough=.19;
        float inlay=exp(-pow(abs(p.x)-1.72,2.)*34.);
        base+=vec3(.025,.12,.16)*inlay*.24;
    }else{
        float band=1.-smoothstep(.012,.032,abs(fract(p.y*1.45)-.5));
        float vault=smoothstep(1.68,1.95,p.y);
        base=mix(vec3(.035,.075,.105)+vec3(.07,.13,.16)*band,vec3(.105,.105,.09),vault*.42);
        base+=vec3(.055,.025,.009)*band*.28;metal=.76;rough=.2;
    }
    float lightScale=p.y< -1.055?.42:.62;
    vec3 c=studio(base,metal,rough,n,v)*lightScale;
    float foot=exp(-abs(p.y+1.005)*110.);
    c+=vec3(.018,.11,.15)*foot;
    float warmTrim=(p.y>1.7?1.:.25)*(1.-smoothstep(.018,.05,abs(fract(p.y*1.45)-.5)));
    c+=vec3(.045,.022,.008)*warmTrim*.42;
    return c;
}
float sierpinskiCarpet(vec2 uv,out float level,out float rim){
    vec2 p=uv*.5+.5;float cover=1.;level=0.;rim=0.;
    int levels=uQuality<.5?3:4;
    for(int i=0;i<4;i++){
        if(i>=levels)break;
        vec2 cell=fract(p*3.);
        float d=max(abs(cell.x-.5),abs(cell.y-.5))-1./6.;
        float aa=max(fwidth(d)*1.12,.00045);
        float hole=1.-smoothstep(-aa,aa,d);
        float edge=1.-smoothstep(aa*1.1,aa*3.2,abs(d));
        rim=max(rim,edge*cover);
        if(cover>.04&&hole>.5)level=float(i);
        cover*=1.-hole;p=cell;
    }
    return cover;
}
vec3 panelMaterial(vec2 q,float panel,float level,float rim,vec3 rd,float phase){
    vec3 n=vec3(0.,0.,1.),v=-rd;
    float strata=.5+.5*cos(level*1.65+panel*.92);
    vec3 base=mix(vec3(.035,.14,.21),vec3(.19,.48,.59),.22+.38*strata);
    base*=.94+.06*cos(q.y*6.+panel*.5);
    vec3 c=studio(base,.5,.22,n,v)*.72;
    float border=1.-smoothstep(.018,.047,1.-max(abs(q.x),abs(q.y)));
    vec3 titanium=studio(vec3(.105,.19,.24),.84,.18,n,v)*.56;
    c=mix(c,titanium,border);
    float pulse=.5+.5*sin(phase*2.+panel*.9);
    c+=vec3(.055,.26,.34)*rim*(.28+.18*pulse);
    float sweep=exp(-pow(q.x-.56*sin(phase+panel*.78),2.)*95.);
    c+=vec3(.025,.12,.17)*sweep*.22;
    float edgeLight=exp(-abs(1.-max(abs(q.x),abs(q.y))-.06)*90.);
    c+=vec3(.018,.1,.14)*edgeLight*(.3+.2*pulse);
    return c;
}
void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=uvp(pixel);float aspect=uResolution.x/max(1.,uResolution.y);
    float phase=6.28318530718*uTime/max(uDuration,1.);
    float orbit=.145*sin(phase);
    float portrait=1.-min(aspect,1.);
    vec3 ro=vec3(mix(1.08,.82,portrait),1.48,8.15+portrait*1.0);ro.xz=rot(orbit)*ro.xz;
    vec3 target=vec3(0.,.42,-.35);
    vec3 fw=normalize(target-ro),rt=normalize(cross(fw,vec3(0.,1.,0.))),up=cross(rt,fw);
    float focal=4.12+1.16*(1.-min(aspect,1.));
    vec3 rd=normalize(fw*focal+rt*p.x+up*p.y);
    vec3 bg=vec3(.003,.009,.022)+vec3(.012,.035,.065)*pow(max(rd.y,0.),1.35);
    float skylight=pow(max(dot(rd,normalize(vec3(-.28,.72,-.62))),0.),34.);
    bg+=vec3(.09,.23,.34)*skylight;
    float best=1e4;vec3 result=bg;
    // The same three Sierpinski planes now separate in perspective instead of stacking flat-on.
    for(int i=0;i<3;i++){
        float k=float(i),z=.92-k*.96;
        float t=(z-ro.z)/min(-.00001,rd.z);
        if(rd.z>=-.00001||t<=0.||t>=best)continue;
        vec3 h=ro+rd*t;
        float spread=.34*(1.-.45*portrait);
        vec2 local=h.xy-vec2((k-1.)*spread,.42+(k-1.)*.045);
        local=rot((k-1.)*.09*(1.-.35*portrait))*local;
        vec2 q=local/(1.16+.025*k);
        if(max(abs(q.x),abs(q.y))>1.045)continue;
        float level=0.,rim=0.;float carpet=sierpinskiCarpet(q,level,rim);
        float border=1.-smoothstep(.018,.047,1.-max(abs(q.x),abs(q.y)));
        float coverage=max(carpet*(1.-border),border);
        if(coverage<.012)continue;
        vec3 panel=panelMaterial(q,k,level,rim,rd,phase);
        float transmission=exp(-dot(q,q)*1.45)*(.035+.018*sin(phase+k));
        panel+=vec3(.018,.075,.11)*transmission;
        result=mix(result,panel,coverage);best=t;
    }
    float travel=0.;int maxSteps=uQuality<.5?36:48;
    for(int j=0;j<72;j++){
        if(j>=maxSteps||travel>=best||travel>26.)break;
        vec3 pos=ro+rd*travel;float d=atriumField(pos);
        if(d<.0022){vec3 n=atriumNormal(pos);vec3 c=atriumMaterial(pos,n,-rd,phase);float fog=1.-exp(-travel*.035);result=mix(c,bg,fog);best=travel;break;}
        travel+=max(d*.8,.009);
    }
    float vignette=1.-.085*smoothstep(.55,2.25,length(p));
    result*=vignette;
    color=vec4(tone(max(result,0.)),1.);
}
