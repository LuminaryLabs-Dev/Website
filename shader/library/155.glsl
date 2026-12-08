// A framed Cantor dust of lapis enamel and bronze, swept by two interlocking glints.
void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=uvp(pixel);
    float minRes=min(uResolution.x,uResolution.y);
    vec2 q=p*.56+.5;
    float radius=max(abs(p.x),abs(p.y));
    vec3 c=vec3(.004,.009,.018)+vec3(.010,.022,.034)*exp(-dot(p,p)*.42);

    if(all(greaterThanEqual(q,vec2(0.)))&&all(lessThanEqual(q,vec2(1.)))){
        vec2 cell=q,local=q,path=vec2(0.);
        float level=5.,invScale=1.;
        for(int i=0;i<5;i++){
            vec2 digit=floor(cell*3.);
            vec2 f=fract(cell*3.);
            path=path*3.+digit;
            local=f;
            invScale/=3.;
            if((digit.x>.5&&digit.x<1.5)||(digit.y>.5&&digit.y<1.5)){
                level=float(i);
                break;
            }
            cell=f;
        }

        vec2 cellPosition=(path+local)*invScale;
        float edge=min(min(local.x,1.-local.x),min(local.y,1.-local.y));
        float aa=max(1.12/(invScale*minRes),.0008);
        float rim=1.-smoothstep(0.,aa*.55,edge);
        float bevel=smoothstep(.012,.17,edge);
        float levelT=pow(clamp(level/5.,0.,1.),.79248125);
        float seed=h2(path+vec2(17.3,9.1));

        vec3 lapis=mix(vec3(.025,.105,.17),vec3(.08,.28,.36),seed*.30);
        vec3 bronze=mix(vec3(.44,.20,.08),vec3(.98,.62,.26),seed*.38);
        float bronzeWeight=sqrt(levelT);
        vec3 base=mix(lapis,bronze,bronzeWeight);
        float patina=smoothstep(.78,.98,seed)*(.06+.12*levelT);
        base=mix(base,vec3(.07,.31,.39),patina);

        float faceLight=.82+.18*(.58*(1.-local.y)+.42*local.x);
        float faceShade=.73+.27*bevel;
        float top=1.-smoothstep(0.,aa*1.25,local.y);
        float left=1.-smoothstep(0.,aa*1.25,local.x);
        float bottom=1.-smoothstep(0.,aa*1.25,1.-local.y);
        float right=1.-smoothstep(0.,aa*1.25,1.-local.x);
        float insetLine=1.-smoothstep(aa*.46,aa*1.30,abs(edge-.15));
        float hairline=1.-smoothstep(aa*.42,aa*1.18,abs(edge-.22));
        float insetEnable=1.-smoothstep(1.5,2.5,level);

        float phaseA=fract(uTime*.055+dot(cellPosition,vec2(.72,.48))-level*.16);
        float sweepA=(phaseA-.5)*8.2;
        float diffuseA=exp(-sweepA*sweepA);
        float specularA=exp(-sweepA*sweepA*3.4);
        float tailDelta=(phaseA-.64)*5.2;
        float tailA=exp(-tailDelta*tailDelta);

        float phaseB=fract(uTime*.032+dot(cellPosition,vec2(-.42,.82))+level*.09);
        float sweepB=(phaseB-.5)*9.0;
        float coolGlint=exp(-sweepB*sweepB);

        c=base*faceLight*faceShade;
        c=mix(c,base*.43,rim*.29);
        c+=vec3(.17,.10,.042)*(top+left)*.13;
        c-=base*(bottom+right)*.065;
        c+=base*insetLine*insetEnable*.085;
        c-=vec3(.018,.032,.040)*hairline*insetEnable*.30;
        c+=vec3(.36,.205,.082)*diffuseA*.46;
        c+=vec3(.82,.61,.34)*specularA*.22;
        c+=vec3(.035,.14,.19)*tailA*.12;
        c+=vec3(.035,.13,.19)*coolGlint*.13;
        c+=vec3(.12,.075,.032)*(top+left)*specularA*.09;
    }

    float railOuter=1.-smoothstep(.0014,.0034,abs(radius-.947));
    float railGold=1.-smoothstep(.0012,.0032,abs(radius-.925));
    float railInner=1.-smoothstep(.0012,.0030,abs(radius-.897));
    float railGlow=exp(-abs(radius-.925)*92.);
    c+=vec3(.045,.14,.19)*railOuter*.72;
    c+=vec3(.76,.47,.22)*railGold*.76;
    c+=vec3(.10,.31,.38)*railInner*.34;
    c+=vec3(.04,.08,.11)*railGlow*.18;

    vec2 cornerDelta=abs(p)-vec2(.925);
    float cornerPin=1.-smoothstep(.002,.0065,length(cornerDelta));
    float cornerCore=1.-smoothstep(.0008,.0022,length(cornerDelta));
    c+=vec3(.78,.49,.23)*cornerPin*.62;
    c+=vec3(.12,.35,.42)*cornerCore*.48;

    float sideTicks=
        (1.-smoothstep(.0015,.0035,abs(abs(p.x)-.925)))*(1.-smoothstep(.010,.018,abs(p.y)))+
        (1.-smoothstep(.0015,.0035,abs(abs(p.y)-.925)))*(1.-smoothstep(.010,.018,abs(p.x)));
    c+=vec3(.62,.39,.19)*sideTicks*.42;

    color=vec4(clamp(c,0.,1.),1.);
}
