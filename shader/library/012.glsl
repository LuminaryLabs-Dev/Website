// Recursive Machinery — four independently driven concentric ring gears.
float rmRoundBox(vec3 p,vec3 b,float k){return sdBox(p,b)-k;}
float rmBox2(vec2 p,vec2 b,float k){vec2 q=abs(p)-b;return length(max(q,0.))+min(max(q.x,q.y),0.)-k;}
float rmTrapezoid(vec2 p,float r1,float r2,float h){vec2 k1=vec2(r2,h),k2=vec2(r2-r1,2.*h);p.x=abs(p.x);vec2 ca=vec2(p.x-min(p.x,p.y<0.?r1:r2),abs(p.y)-h);vec2 cb=p-k1+k2*clamp(dot(k1-p,k2)/dot(k2,k2),0.,1.);float s=(cb.x<0.&&ca.y<0.)?-1.:1.;return s*sqrt(min(dot(ca,ca),dot(cb,cb)));}
float rmExtrude(float d,float z,float h){vec2 w=vec2(d,abs(z)-h);return min(max(w.x,w.y),0.)+length(max(w,0.));}
float rmGearPhase(float t,float teeth,float index){float direction=mod(index,2.)<.5?1.:-1.;return direction*t*4.0/teeth+index*.17;}
vec2 rmSector(float rho,float a,float n,float phase){float sector=2.*PI/n;float local=mod(a+phase+.5*sector,sector)-.5*sector;return rho*vec2(cos(local),sin(local));}
float rmRing(float rho,float a,float z,float r,float n,float phase,float best){
    float bound=rmBox2(vec2(rho-r,z),vec2(.27,.15),0.);
    if(bound>best)return best;
    float band=rmBox2(vec2(rho-r,z),vec2(.105,.067),.014);
    float outerLip=rmBox2(vec2(rho-r-.086,z),vec2(.025,.096),.011);
    float d=min(best,min(band,outerLip));
    float toothBound=rmBox2(vec2(rho-r-.132,z),vec2(.12,.11),0.);
    if(toothBound>d)return d;
    vec2 tooth=rmSector(rho,a,n,phase);
    float toothD=rmExtrude(rmTrapezoid(vec2(tooth.y,tooth.x-r-.132),.061,.044,.092),z,.061);
    return min(d,toothD);
}
float scene(vec3 p){
    float rho=length(p.xy),a=rho>1e-5?atan(p.y,p.x):0.;
    float d=rmBox2(vec2(rho,p.z),vec2(.17,.62),.025);
    d=min(d,rmBox2(vec2(rho-.245,p.z-.43),vec2(.07,.09),.02));
    if(rmBox2(vec2(rho-.2,p.z-.54),vec2(.17,.074),0.)<d){vec2 hub=rmSector(rho,a,6.,uTime*.3333333);d=min(d,rmRoundBox(vec3(hub.x-.18,hub.y,p.z-.54),vec3(.13,.077,.055),.018));}
    float carrier=rmBox2(vec2(rho-.91,p.z+.48),vec2(.76,.045),.025);
    if(carrier<d){vec2 web=rmSector(rho,a,8.,-.08*uTime);float cut=rmRoundBox(vec3(web.x-1.06,web.y,p.z+.48),vec3(.41,.19,.15),.06);d=min(d,max(carrier,-cut));}
    if(abs(rho-2.13)<.19)d=min(d,rmBox2(vec2(rho-2.13,p.z+.52),vec2(.065,.09),.018));
    for(int i=0;i<4;i++){float f=float(i),r=.48+.42*f,n=12.+8.*f;float phase=rmGearPhase(uTime,n,f);d=rmRing(rho,a,p.z-.24*f+.32,r,n,phase,d);}
    return d;
}
vec3 rmNormal(vec3 p){
    const vec2 k=vec2(1.,-1.);
    float e=.002;
    return normalize(
        k.xyy*scene(p+k.xyy*e)+
        k.yyx*scene(p+k.yyx*e)+
        k.yxy*scene(p+k.yxy*e)+
        k.xxx*scene(p+k.xxx*e)
    );
}
vec3 surfaceColor(vec3 p,vec3 n,vec3 v){
    float rho=length(p.xy),idx=clamp(floor((rho-.48)/.42+.5),0.,3.),r=.48+.42*idx;
    float face=smoothstep(.34,.86,abs(n.z));
    float radial=abs(rho-r);
    float rim=1.-smoothstep(.014,.034,abs(radial-.096));
    float innerTrack=1.-smoothstep(.004,.012,abs(radial-.048));
    float outerTrack=1.-smoothstep(.004,.012,abs(radial-.079));
    float a=atan(p.y,p.x+1e-8);
    float count=12.+8.*idx;
    float phase=rmGearPhase(uTime,count,idx);
    float brushed=.5+.5*sin(rho*118.+sin(a*4.)*1.8);
    float grain=.5+.5*sin(rho*34.+a*7.);
    float indexMarks=smoothstep(.90,.985,cos((a+phase)*count*4.))*face*(1.-smoothstep(.025,.052,radial));
    float spokeMarks=smoothstep(.78,.97,cos((a+phase)*8.))*face*(1.-smoothstep(.014,.042,radial));
    float fineEtch=smoothstep(.90,.99,cos((a+phase)*count*2.))*face*(1.-smoothstep(.012,.026,abs(radial-.062)));
    float pulse=.92+.08*cos(uTime*.35+idx*1.3);
    float pointerMark=smoothstep(.91,.99,cos(a+phase))*face*(1.-smoothstep(.018,.052,abs(radial-.018)))*pulse;
    float counterMark=smoothstep(.91,.99,cos(a+phase+PI))*face*(1.-smoothstep(.018,.052,abs(radial-.018)))*pulse;
    float channel=face*max(innerTrack,outerTrack);

    vec3 steel=mix(vec3(.055,.085,.115),vec3(.48,.62,.70),rim*.62+face*.20);
    vec3 brass=mix(vec3(.14,.052,.016),vec3(.91,.55,.22),rim*.74+face*.22);
    vec3 gunmetal=mix(vec3(.022,.038,.052),vec3(.28,.38,.45),rim*.68+face*.18);
    vec3 bronze=mix(vec3(.16,.065,.022),vec3(.78,.39,.13),rim*.72+face*.20);
    vec3 base=steel;
    if(idx>0.5&&idx<1.5)base=brass;
    if(idx>1.5&&idx<2.5)base=gunmetal;
    if(idx>2.5)base=bronze;
    if(p.z<-.39){
        base=gunmetal;
        float housingFace=smoothstep(.35,.82,abs(n.z))*(1.-smoothstep(.035,.11,abs(rho-2.13)));
        float housingBolt=smoothstep(.995,.9999,cos(a*12.));
        base=mix(base,vec3(.72,.48,.22),housingFace*housingBolt*.48);
    }
    if(rho<.32)base=mix(vec3(.27,.13,.045),vec3(.86,.59,.29),rim*.6+face*.25);
    base*=.90+.10*mix(brushed,grain,.22);
    base=mix(base,vec3(.018,.032,.043),channel*.78);
    base=mix(base,vec3(.93,.56,.22),indexMarks*.34+fineEtch*.18);
    base=mix(base,vec3(.68,.82,.86),spokeMarks*.28);
    base=mix(base,vec3(1.0,.68,.30),pointerMark*.72+counterMark*.40);

    vec3 c=studio(base,.79,mix(.31,.16,rim),n,v);
    vec3 key=normalize(vec3(-.65+.18*sin(uTime*.11),.82+.06*cos(uTime*.09),1.1));
    vec3 halfV=normalize(key+v);
    float glint=pow(max(0.,dot(n,halfV)),54.);
    c+=glint*vec3(.55,.34,.16);
    vec3 refl=reflect(-v,n);
    float strip=pow(sat(1.-abs(dot(refl,normalize(vec3(.8,.45,.3)))-.46)),18.);
    c+=fresnel(sat(dot(n,v)),mix(vec3(.04),base,.79))*strip*vec3(.72,.88,1.08);
    float ao=sat(scene(p+n*.065)/.065);
    c=c*(.66+.34*ao)+base*.12;
    return c;
}
vec3 rmTrace(vec3 ro,vec3 rd,vec3 bg){
    float b=dot(ro,rd),h=b*b-dot(ro,ro)+5.1;if(h<0.)return bg;
    float t=max(0.,-b-sqrt(h)),end=-b+sqrt(h);
    for(int j=0;j<112;j++){if(j>=int(mix(80.,112.,uQuality))||t>end)break;vec3 p=ro+rd*t;float d=scene(p);if(d<.0009){vec3 n=rmNormal(p);return surfaceColor(p,n,-rd);}t+=max(.0007,d*.88);}
    return bg;
}
void mainImage(out vec4 color,in vec2 px){vec2 uv=uvp(px);vec3 ro=vec3(2.35+.30*sin(uTime*.13),2.45+.22*cos(uTime*.11),4.65),rd=camera(ro,vec3(0,0,-.08),uv,2.35);float r2=dot(uv,uv);float halo=exp(-dot(uv-vec2(-.18,.10),uv-vec2(-.18,.10))*2.4);vec3 bg=mix(vec3(.004,.008,.015),vec3(.032,.052,.073),exp(-r2*.34));bg+=vec3(.018,.009,.003)*halo;bg*=.78+.22*exp(-r2*.22);color=vec4(tone(rmTrace(ro,rd,bg)),1.);}
