float enamelStroke(float d,float w){float aa=max(fwidth(d),0.0006);return 1.-smoothstep(w-aa,w+aa,d);}
float enamelFill(float d){float aa=max(fwidth(d),0.0007);return 1.-smoothstep(-aa,aa,d);}
void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=uvp(pixel);
    vec2 q=rot(.07)*p*1.12;
    vec2 tile=floor(q+.5);
    q=fract(q+.5)-.5;
    float r=length(q);
    float a=atan(q.y,q.x+.00001);
    float petalR=.26+.105*cos(6.*a)+.008*cos(12.*a);
    float outerR=.412+.027*cos(12.*a);
    float innerR=.094+.016*cos(6.*a);
    float corner=length(abs(q)-vec2(.5));

    float dPetal=r-petalR;
    float dInner=r-innerR;
    float dOuter=r-outerR;
    float dRoundel=corner-.17;
    float petal=enamelFill(dPetal);
    float center=enamelFill(dInner);
    float roundel=enamelFill(dRoundel);

    float grain=noise2(q*48.+tile*2.7)-.5;
    float variation=.965+.035*sin(dot(tile,vec2(1.7,2.3)));
    vec3 wine=mix(vec3(.12,.012,.032),vec3(.66,.055,.135),pow(1.-sat(r/max(petalR,.01)),.66));
    vec3 teal=mix(vec3(.009,.13,.16),vec3(.055,.46,.49),pow(1.-sat(r/max(innerR,.01)),.62));
    vec3 roundelColor=mix(vec3(.008,.085,.10),vec3(.045,.34,.38),pow(1.-sat(corner/.17),.72));
    vec3 enamel=vec3(.009,.039,.048)+vec3(.007,.014,.017)*grain;
    enamel=mix(enamel,wine,petal);
    enamel=mix(enamel,teal,center);
    enamel=mix(enamel,roundelColor,roundel);

    float petalHeight=sqrt(max(0.,1.-pow(sat(r/max(petalR,.001)),2.)));
    float centerHeight=sqrt(max(0.,1.-pow(sat(r/max(innerR,.001)),2.)));
    float roundelHeight=sqrt(max(0.,1.-pow(sat(corner/.17),2.)));
    float height=max(petalHeight*petal,max(centerHeight*center,roundelHeight*roundel));
    vec3 lightDir=normalize(vec3(-.48,.72,.92));
    vec3 viewDir=vec3(0.,0.,1.);
    vec3 normal=normalize(vec3(-dFdx(height)*11.,-dFdy(height)*11.,.76));
    float diffuse=.43+.57*max(dot(normal,lightDir),0.);
    float reflected=max(dot(reflect(-lightDir,normal),viewDir),0.);
    float specWide=pow(reflected,19.);
    float specTight=pow(reflected,62.);
    float fres=.045+.24*pow(1.-max(normal.z,0.),3.);
    float meniscus=(1.-smoothstep(.0,.028,min(min(abs(dPetal),abs(dInner)),abs(dRoundel))));
    float enamelLuster=.5+.5*cos(5.2*r-2.4*a+uTime*.16);
    enamel*=diffuse*(.99+.065*grain)*variation;
    enamel+=vec3(.27,.34,.37)*specWide*.22+vec3(.52,.62,.66)*specTight*.30;
    enamel+=enamel*fres*.24;
    enamel+=enamel*meniscus*.18+vec3(.12,.075,.045)*meniscus*.075;
    enamel+=vec3(.14,.24,.25)*pow(enamelLuster,12.)*(petal+center+roundel)*.035;

    float filigreeR=innerR*1.55+(petalR-innerR)*.48+.006*cos(12.*a);
    float filigreeD=abs(r-filigreeR);
    float filigreeMask=petal*(1.-center)*(1.-smoothstep(petalR*.83,petalR*.93,r));
    float filigreeDistance=mix(1.,filigreeD,filigreeMask);
    float roundelInnerDistance=mix(1.,abs(corner-.148),roundel);
    float wireD=min(min(abs(dPetal),abs(dInner)),min(abs(dOuter),min(abs(dRoundel),min(filigreeDistance,roundelInnerDistance))));
    float shadow=enamelStroke(wireD,.019);
    float wire=enamelStroke(wireD,.0094);
    float core=enamelStroke(wireD,.0023);
    float edgeLight=enamelStroke(abs(wireD-.0066),.0014);
    vec3 wireNormal=normalize(vec3(-dFdx(wireD)*17.,-dFdy(wireD)*17.,.72));
    float metalDiffuse=.38+.62*max(dot(wireNormal,lightDir),0.);
    float metalReflected=max(dot(reflect(-lightDir,wireNormal),viewDir),0.);
    float metalSpec=pow(metalReflected,72.);
    vec3 gold=mix(vec3(.18,.061,.013),vec3(.91,.56,.19),metalDiffuse);
    gold+=vec3(1.,.84,.55)*metalSpec*.72;
    gold=mix(gold,vec3(1.,.91,.70),core*.72+edgeLight*.24);
    vec3 c=enamel*(1.-shadow=.50);
    c=mix(c,gold,wire);
    c+=vec3(.075,.031,.008)*shadow*(1.-wire);

    float sweepAxis=dot(p,normalize(vec2(-.82,.57)));
    float sweepPosition=(fract(uTime*.05)-.22)*3.2;
    float sweep=exp(-pow((sweepAxis-sweepPosition)*1.75,2.));
    float glint=pow(max(0.,cos(6.*a+uTime*.28)),20.)*exp(-abs(r-filigreeR)*30.)*filigreeMask;
    float enamelMask=petal+center+roundel;
    float glaze=.5+.5*cos(5.*p.x+3.*p.y-uTime*.15);
    c+=vec3(.31,.22,.14)*sweep*(enamelMask:.32+wire*.48);
    c+=vec3(1.,.78,.46)*glint*.45;
    c+=vec3(.045,.075,.095)*pow(glaze,12.)*enamelMask*.22;
    c+=vec3(.008,.012,.014)*grain;
    c=clamp(c,0.,1.);
    color=vec4(c,1.);
}
