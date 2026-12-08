// Fractal Metamorphosis — a living Mandelbulb with continuously evolving mineral strata.
float gMorphPower;
float gMorphBlend;
float gMorphJacobian;
float morphPower(){return 5.+2.*sin(uTime*.21);}
float morphSmoother(float x){x=clamp(x,0.,1.);return x*x*x*(x*(x*6.-15.)+10.);}
vec3 morphMap(vec3 z,float r,float radial){
    float polar=acos(clamp(z.z/r,-1.,1.))*gMorphPower;
    float xy=length(z.xy);
    float az=xy>1e-7?atan(z.y,z.x):0.;
    float low=floor(gMorphPower);
    vec2 a=vec2(cos(low*az),sin(low*az));
    vec2 dir=xy>1e-7?z.xy/xy:vec2(1,0);
    vec2 b=vec2(a.x*dir.x-a.y*dir.y,a.y*dir.x+a.x*dir.y);
    vec2 ph=mix(a,b,gMorphBlend);
    float pole=morphSmoother((xy/r)/.16);
    float endSign=cos(low*PI);float axial=z.z>=0.?1.:mix(endSign,-endSign,gMorphBlend);
    return radial*vec3(sin(polar)*ph*pole,mix(axial,cos(polar),pole));
}
vec4 morphField(vec3 p){
    vec3 z=p;float dr=1.,r=length(z),trap=4.,tube=4.;
    int iterations=8;
    for(int i=0;i<8;i++){
        r=length(z);if(i>=iterations||r>2.5)break;
        trap=min(trap,r);tube=min(tube,length(z.xy));
        r=max(r,1e-6);
        float radial=pow(r,gMorphPower-1.);
        dr=min(1e18,1.+gMorphJacobian*radial*dr);
        z=morphMap(z,r,radial*r)+p;
    }
    r=max(length(z),1e-6);
    return vec4(max(0.,.5*log(r)*r/max(dr,1.)),trap,tube,r);
}
float scene(vec3 p){return morphField(p).x;}
vec3 surfaceColorField(vec3 p,vec3 n,vec3 v,vec4 f){
    float r=length(p),seed=exp(-2.15*f.y),groove=exp(-4.8*f.z);
    float strata=.5+.5*cos(17.*log(1.+2.*r)+3.4*p.z+2.6*seed+uTime*.035);
    float grain=fract(sin(dot(floor(p*18.),vec3(12.9898,78.233,37.719)))*43758.5453);
    float filament=pow(max(0.,.5+.5*cos(25.*log(1.+2.*r)+6.*f.z+2.4*p.y+uTime*.075)),18.);
    float ridge=smoothstep(.79,.98,strata);
    vec3 abyss=vec3(.025,.032,.085),glacier=vec3(.045,.47,.57),amethyst=vec3(.31,.12,.49),amber=vec3(.98,.43,.17);
    vec3 base=mix(abyss,glacier,smoothstep(.18,.84,strata));
    base=mix(base,amethyst,smoothstep(.12,.68,seed)*(.34+.46*smoothstep(.25,.82,.5+.5*sin(r*8.5+p.y*2.))));
    base=mix(base,amber,smoothstep(.38,.78,groove)*.64);
    base*=.92+.16*grain;
    base=mix(base,vec3(.30,.86,.98),filament*.22);
    base=mix(base,vec3(1.,.78,.48),ridge*.18);
    float ao=clamp(.90+.10*exp(-.75*f.y)-.05*exp(-1.8*f.z),.82,1.);
    vec3 light=normalize(vec3(-.6,.8,1.));
    vec3 c=brdf(base,.34,.42,n,v,light,vec3(6.,5.5,4.5));
    c+=brdf(base,.26,.55,n,v,normalize(vec3(.9,.1,.6)),vec3(1.1,1.8,3.));
    c+=base*vec3(.075,.095,.15)*(.65+.35*sat(n.y));
    vec3 F=fresnel(sat(dot(n,v)),mix(vec3(.04),base,.34));
    c+=F*(.14+.20*pow(1.-abs(n.y),8.));
    float rim=pow(1.-sat(dot(n,v)),3.2);
    c+=vec3(.045,.19,.29)*rim;
    c+=vec3(.11,.36,.48)*filament*.055;
    c*=ao;
    return c;
}
vec3 surfaceColor(vec3 p,vec3 n,vec3 v){return surfaceColorField(p,n,v,morphField(p));}
vec3 morphNormal(vec3 p,float e,vec3 v){
    vec3 k1=vec3(1,-1,-1),k2=vec3(-1,-1,1),k3=vec3(-1,1,-1),k4=vec3(1,1,1);
    vec3 g=k1*scene(p+k1*e)+k2*scene(p+k2*e)+k3*scene(p+k3*e)+k4*scene(p+k4*e);
    return length(g)>1e-8?normalize(g):v;
}
void mainImage(out vec4 color,in vec2 px){
    gMorphPower=morphPower();
    gMorphBlend=morphSmoother(fract(gMorphPower));
    gMorphJacobian=max(gMorphPower,floor(gMorphPower)+gMorphBlend)+.25;
    vec2 uv=uvp(px);
    vec3 ro=vec3(3.1*cos(uTime*.09),1.25+.12*sin(uTime*.21),3.1*sin(uTime*.09));
    vec3 rd=camera(ro,vec3(0),uv,mix(1.48,1.98,smoothstep(3.2,5.,gMorphPower)));
    float radial=length(uv);
    vec3 bg=vec3(.003,.006,.018)+vec3(.018,.037,.055)*exp(-radial*1.8);
    bg+=vec3(.023,.009,.029)*exp(-dot(uv-vec2(-.35,.35),uv-vec2(-.35,.35))*2.5);
    float halo=exp(-pow((radial-.82)/.38,2.));
    float orbit=exp(-pow((radial-1.16)/.028,2.));
    bg+=vec3(.014,.026,.052)*halo+vec3(.009,.022,.043)*orbit;
    bg+=vec3(.025,.055,.085)*star(uv*78.);
    vec3 c=bg;float b=dot(ro,rd),disc=b*b-dot(ro,ro)+1.85*1.85;
    if(disc>0.){
        float far=-b+sqrt(disc),t=max(0.,-b-sqrt(disc));
        int limit=uQuality>.5?64:48;
        for(int i=0;i<64;i++){
            if(i>=limit||t>far)break;
            vec3 p=ro+t*rd;vec4 field=morphField(p);float d=field.x;
            float eps=max(.0022,t*.0011);
            if(d<eps){vec3 n=morphNormal(p,max(.0023,eps*1.2),-rd);c=mix(surfaceColorField(p,n,-rd,field),bg,1.-exp(-t*.035));break;}
            t+=max(eps*.65,d*.88);
        }
    }
    color=vec4(tone(c),1.);
}
