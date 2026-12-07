// Recursive Machinery — four independently driven concentric ring gears.
float rmRoundBox(vec3 p,vec3 b,float k){return sdBox(p,b)-k;}
float rmBox2(vec2 p,vec2 b,float k){vec2 q=abs(p)-b;return length(max(q,0.))+min(max(q.x,q.y),0.)-k;}
vec2 rmSector(float rho,float a,float n,float phase){float sector=2.*PI/n;float local=mod(a+phase+.5*sector,sector)-.5*sector;return rho*vec2(cos(local),sin(local));}
float rmRing(float rho,float a,float z,float r,float n,float phase,float best){
    float bound=rmBox2(vec2(rho-r-.04,z),vec2(.17,.115),0.);
    if(bound>best)return best;
    float rim=rmBox2(vec2(rho-r,z),vec2(.088,.073),.017);
    float shoulder=rmBox2(vec2(rho-r+.085,z),vec2(.027,.09),.012);
    float d=min(best,min(rim,shoulder));
    float tb=rmBox2(vec2(rho-r-.105,z),vec2(.10,.077),0.);
    if(tb>d)return d;
    vec2 s=rmSector(rho,a,n,phase);
    return min(d,rmRoundBox(vec3(s.x-r-.10,s.y,z),vec3(.075,.053,.062),.014));
}
float scene(vec3 p){
    float rho=length(p.xy),a=rho>1e-5?atan(p.y,p.x):0.;
    float d=rmBox2(vec2(rho,p.z),vec2(.19,.61),.025);
    d=min(d,rmBox2(vec2(rho-.245,p.z-.43),vec2(.07,.09),.02));
    if(rmBox2(vec2(rho-.2,p.z-.54),vec2(.17,.074),0.)<d){vec2 hub=rmSector(rho,a,6.,uTime*.2667);d=min(d,rmRoundBox(vec3(hub.x-.18,hub.y,p.z-.54),vec3(.13,.077,.055),.018));}
    float carrier=rmBox2(vec2(rho-.91,p.z+.48),vec2(.76,.045),.025);
    if(carrier<d){vec2 web=rmSector(rho,a,8.,-.08*uTime);float cut=rmRoundBox(vec3(web.x-1.06,web.y,p.z+.48),vec3(.41,.19,.15),.06);d=min(d,max(carrier,-cut));}
    for(int i=0;i<4;i++){float f=float(i),r=.48+.42*f,n=12.+8.*f;float phase=(mod(f,2.)<.5?1.:-1.)*uTime*3.2/n+f*.17;d=rmRing(rho,a,p.z-.17*f+.26,r,n,phase,d);}
    return d;
}
vec3 surfaceColor(vec3 p,vec3 n,vec3 v){
    float rho=length(p.xy),idx=clamp(floor((rho-.48)/.42+.5),0.,3.),r=.48+.42*idx;
    float face=smoothstep(.45,.9,abs(n.z));
    float rim=1.-smoothstep(.018,.036,abs(abs(rho-r)-.071));
    float grain=.5+.5*sin(rho*120.);
    float brushed=mix(.5,grain,1.-smoothstep(.012,.034,2./min(uResolution.x,uResolution.y)));
    float groove=face*(1.-smoothstep(.006,.017,abs(abs(rho-r)-.044)));
    float a=atan(p.y,p.x+1e-8);float phase=(mod(idx,2.)<.5?1.:-1.)*uTime*3.2/(12.+8.*idx)+idx*.17;
    float marks=pow(.5+.5*cos((a+phase)*(12.+8.*idx)),18.)*face*(1.-smoothstep(.016,.035,abs(rho-r)));

    vec3 steel=mix(vec3(.17,.23,.29),vec3(.57,.68,.78),rim*.8+face*.12);
    vec3 bronze=mix(vec3(.24,.105,.035),vec3(.83,.46,.17),rim*.75+face*.19);
    vec3 base=mix(steel,bronze,mod(idx,2.));
    if(p.z<-.39)base=vec3(.12,.17,.23);
    if(rho<.32)base=vec3(.62,.43,.22);
    base*= (.92+.08*brushed)*(1.-.45*groove);
    base=mix(base,vec3(.66,.72,.73),marks*.45);
    vec3 c=studio(base,.67,mix(.36,.22,rim),n,v);
    vec3 refl=reflect(-v,n);float strip=pow(sat(1.-abs(dot(refl,normalize(vec3(.8,.45,.3)))-.46)),16.);
    c+=fresnel(sat(dot(n,v)),mix(vec3(.04),base,.67))*strip*vec3(.75,.9,1.2);
    float ao=sat(scene(p+n*.085)/.085);return c*(.56+.44*ao)+base*.12;
}
vec3 rmTrace(vec3 ro,vec3 rd,vec3 bg){
    float b=dot(ro,rd),h=b*b-dot(ro,ro)+4.5;if(h<0.)return bg;
    float t=max(0.,-b-sqrt(h)),end=-b+sqrt(h);
    for(int j=0;j<160;j++){if(j>=int(mix(112.,160.,uQuality))||t>end)break;vec3 p=ro+rd*t;float d=scene(p);if(d<.0009){vec3 n=normScene(p);return surfaceColor(p,n,-rd);}t+=max(.0007,d*.76);}
    return bg;
}
void mainImage(out vec4 color,in vec2 px){vec2 uv=uvp(px);vec3 ro=vec3(1.45+.55*sin(uTime*.17),1.65+.36*cos(uTime*.13),5.3),rd=camera(ro,vec3(0,0,.02),uv,2.42);color=vec4(tone(rmTrace(ro,rd,mix(vec3(.012,.02,.032),vec3(.06,.10,.15),exp(-dot(uv,uv)*.65)))),1.);}
