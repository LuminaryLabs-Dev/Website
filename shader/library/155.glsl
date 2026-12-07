// Cantor Mosaic: a traveling glint crosses recursive bronze and lapis tesserae.
void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=uvp(pixel);
    float minRes=min(uResolution.x,uResolution.y);
    vec2 q=p*.56+.5;
    float radius=max(abs(p.x),abs(p.y));
    vec3 c=vec3(.007,.012,.024)*(0.78+0.22*exp(-dot(p,p)*.15));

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
                level=float(i);break;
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
        vec3 base=mix(lapis,bronze,sqrt(levelT));
        float accent=smoothstep(.72,.98,seed)*(.12+.20*levelT);
        base=mix(base,vec3(.07,.31,.39),accent);
        float faceLight=.84+.16*(.55*(1.-local.y)+.45*local.x);
        float faceShade=.76+.24*bevel;
        float top=1.-smoothstep(0.,aa*1.35,local.y);
        float left=1.-smoothstep(0.,aa*1.35,local.x);
        float bottom=1.-smoothstep(0.,aa*1.35,1.-local.y);
        float right=1.-smoothstep(0.,aa*1.35,1.-local.x);
        float insetLine=1.-smoothstep(aa*.55,aa*1.35,abs(edge-.17));
        float insetEnable=1.-smoothstep(1.5,2.5,level);
        float wavePhase=fract(uTime*.055+dot(cellPosition,vec2(.72,.48))-level*.16);
        float waveD=(wavePhase-.5)*7.;
        float wave=exp(-waveD*waveD);
        c=base*faceLight*faceShade;
        c=mix(c,base*.46,rim*.28);
        c+=vec3(.15,.082,.030)*(top+left)*.12;
        c-=base*(bottom+right)*.055;
        c+=base*insetLine*insetEnable*.085;
        c+=vec3(.36,.205,.082)*wave*.56;
        c+=vec3(.04,.16,.21)*wave*.19;
    }

    float frameA=1.-smoothstep(.0016,.0042,abs(radius-.914));
    float frameB=1.-smoothstep(.0014,.0037,abs(radius-.936));
    float frameShade=exp(-abs(radius-.925)*78.);
    c+=vec3(.70,.43,.20)*frameA*.72;
    c+=vec3(.075,.24,.30)*frameB*.62;
    c+=vec3(.04,.09,.13)*frameShade*.28;
    color=vec4(clamp(c,0.,1.),1.);
}
