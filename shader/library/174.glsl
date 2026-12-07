// Three phase-locked satin strands weave a luminous score around independent shuttles.
float loomPhase(float rate){return 6.28318530718*uTime*uBpm/60.*rate*.25;}
void loomFrame(float x,float j,float phase,float coupling,float spread,out float y,out float slope,out float curvature){
    float a=4.8*x+phase+j*.96;
    float b=9.6*x-phase*.5+j*1.92;
    float sa=sin(a),sb=sin(b);
    float ca=cos(a),cb=cos(b);
    float amp=.119+.009*coupling;
    y=(j-1.)*.47*spread+amp*sa+.022*sb;
    slope=amp*4.8*ca+.2112*cb;
    curvature=-amp*23.04*sa-2.0736*sb;
}
void mainImage(out vec4 color,in vec2 px){
    vec2 p=uvp(px);
    float aspect=uResolution.x/max(uResolution.y,1.);
    float portrait=1.-smoothstep(.58,1.18,aspect);
    float spread=1.+.14*portrait;
    vec2 bgp=p*vec2(.48,1.05);
    float bgRadius=dot(bgp,bgp);
    vec3 c=vec3(.0035,.008,.018)+vec3(.025,.042,.067)*(1.-smoothstep(.0,2.65,bgRadius));
    float warpCell=abs(fract(p.x*5.5+.5)-.5);
    float warp=1.-smoothstep(.0,.010,warpCell);
    float warpAura=1.-smoothstep(.0,.075,warpCell);
    float crossCell=abs(fract(p.y*5.2+.5)-.5);
    float crossWeft=1.-smoothstep(.0,.012,crossCell);
    c+=vec3(.018,.029,.045)*warp+vec3(.003,.006,.011)*warpAura+vec3(.0035,.005,.008)*crossWeft;
    float upperRail=1.-smoothstep(.0,.018,abs(p.y-.83));
    float lowerRail=1.-smoothstep(.0,.018,abs(p.y+.83));
    c+=vec3(.010,.016,.027)*(upperRail+lowerRail);
    for(int i=0;i<3;i++){
        float j=float(i),rate=3.+j;
        float phase=loomPhase(rate);
        float nextPhase=loomPhase(3.+mod(j+1.,3.));
        float prevPhase=loomPhase(3.+mod(j+2.,3.));
        float coupling=.58*sin(phase-nextPhase)+.42*cos(phase-prevPhase);
        float y,slope,curvature;
        loomFrame(p.x,j,phase,coupling,spread,y,slope,curvature);
        float norm=sqrt(1.+slope*slope);
        float d=(p.y-y)/norm;
        float ad=abs(d),width=.0365;
        float aa=max(fwidth(d)*1.25,1.0/max(min(uResolution.x,uResolution.y),1.));
        float body=1.-smoothstep(width-aa,width+aa,ad);
        float v=d/width;
        vec3 ink=i==0?vec3(1.0,.315,.17):(i==1?vec3(.10,.88,.77):vec3(.73,.55,1.0));
        float face=.42+.23*(1.-abs(v))+.11*max(0.,1.-abs(v+.54)*1.8)-.13*pow(abs(v),2.);
        float grain=fract(p.x*38.+phase*.025+j*.31);
        float satin=.014*(1.-abs(grain*2.-1.));
        vec3 surface=ink*max(.13,face+satin);
        float edge=1.-smoothstep(.07,.21,abs(abs(v)-.86));
        c+=ink*.036*(1.-smoothstep(.0,.078,ad))*(1.-body);
        c=mix(c,surface,body*.97);
        c+=ink*.21*edge*body;
        for(int k=0;k<2;k++){
            float lane=(float(k)-.5)*.72;
            float filament=1.-smoothstep(.045,.105,abs(v-lane));
            c+=ink*filament*.09*body;
        }
        float warpIndex=floor(p.x*5.5+.5);
        float crossing=warp*(1.-smoothstep(.004,.035,abs(d)))*body;
        float over=mod(warpIndex+j,2.);
        c+=mix(ink*.18,vec3(.004,.007,.012),over)*crossing*.42;
        float sxDelta=mod(p.x-2.*(phase/6.28318530718)+1.,2.)-1.;
        float sx=p.x-sxDelta;
        float sy=y-slope*sxDelta+.5*curvature*sxDelta*sxDelta;
        float ss=slope-curvature*sxDelta;
        vec2 tangent=normalize(vec2(1.,ss)),normal=vec2(-tangent.y,tangent.x);
        vec2 local=vec2(dot(vec2(sxDelta,p.y-sy),tangent),dot(vec2(sxDelta,p.y-sy),normal));
        vec2 shellPoint=vec2(local.x/.080,local.y/.0205);
        float shell2=dot(shellPoint,shellPoint);
        float hull=1.-smoothstep(.84,1.11,shell2);
        float rim=1.-smoothstep(.64,.88,shell2);
        float crown=(1.-smoothstep(.001,.012,abs(local.y-.006)))*hull;
        float slot=(1.-smoothstep(.0005,.006,abs(local.y+.001)))*(1.-smoothstep(.035,.08,abs(local.x)))*hull;
        vec2 capPointL=local-vec2(-.066,0.),capPointR=local-vec2(.066,0.),nosePoint=local-vec2(.074,0.);
        float capL=1.-smoothstep(.00010,.00026,dot(capPointL,capPointL));
        float capR=1.-smoothstep(.00010,.00026,dot(capPointR,capPointR));
        float nose=1.-smoothstep(.00004,.00040,dot(nosePoint,nosePoint));
        vec3 shuttleMetal=mix(ink*.42,vec3(.66,.77,.90),.58);
        c+=shuttleMetal*hull*.82;
        c+=vec3(.20,.24,.32)*rim*.12+vec3(.28,.32,.40)*crown*.28;
        c-=ink*.24*slot;
        c+=vec3(.84,.90,.98)*(.58*(capL+capR)+.28*nose);
        float warpNode=warp*(1.-smoothstep(.004,.035,abs(p.y-y)));
        c+=ink*warpNode*.07;
    }
    float centerGuide=1.-smoothstep(.0,.009,abs(p.y));
    c+=vec3(.009,.015,.026)*centerGuide;
    vec2 vignettePoint=p*vec2(.49,.88);
    float vignette=1.-.22*smoothstep(.09,2.95,dot(vignettePoint,vignettePoint));
    c*=vignette;
    color=vec4(tone(c),1.);
}
