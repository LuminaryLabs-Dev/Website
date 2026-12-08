// Wax Convection — Pass 03
// Final layered lamp study: advected wax lobes, warm subsurface response,
// restrained glass reflections and a brushed metal closure.
float waxField(vec2 p,float t,out vec2 gradient){
    float field=0.;
    gradient=vec2(0.);
    float thermal=.5+.5*sin(t*.16-1.1);
    for(int i=0;i<7;i++){
        float k=float(i);
        float phase=fract(t*(.036+.004*mod(k,3.))+k/7.);
        float life=smoothstep(0.,.10,phase)*(1.-smoothstep(.84,1.,phase));
        float y=mix(-.56,.57,phase)+.018*sin(t*.17+k*1.9);
        float x=.074*sin(t*.25+k*1.73+phase*3.4)+.024*sin(phase*6.283+k*2.1);
        float radius=(.056+.018*sin(k*2.3+t*.12))*(.82+.18*thermal)*life;
        vec2 q=p-vec2(x,y);
        float shear=.008*sin(q.y*15.+t*.55+k*1.7)+.004*sin(q.y*29.-t*.31+k);
        q.x+=shear;
        q.y+=.005*sin(q.x*19.-t*.31+k);
        float d=dot(q*vec2(1.0,1.08),q*vec2(1.0,1.08))+.0022;
        float r2=radius*radius;
        field+=r2/d;
        gradient+=-2.*r2*q*vec2(1.,1.08)/(d*d);
    }
    vec2 poolP=(p-vec2(.0,-.615))*vec2(.78,1.55);
    float poolD=dot(poolP,poolP)+.018;
    field+=.050/poolD;
    gradient+=-.100*poolP*vec2(.78,1.55)/(poolD*poolD);
    float plume=exp(-p.x*p.x*115.)*smoothstep(-.52,-.20,p.y)*(.016+.008*thermal);
    field+=plume;
    gradient+=vec2(-230.*p.x*plume,0.);
    return field;
}

void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=uvp(pixel);
    float t=uTime;
    float aspect=uResolution.x/uResolution.y;
    float portrait=1.-smoothstep(.62,1.0,aspect);
    float frameScale=1.0+.32*portrait;
    p/=frameScale;
    float aa=1.5/min(uResolution.x,uResolution.y);
    float taper=sat((p.y+.65)/1.30);
    float w=mix(.255,.174,taper);
    float qx=abs(p.x)-w+.022;
    float qy=abs(p.y)-.65+.022;
    float vesselS=length(max(vec2(qx,qy),0.))+min(max(qx,qy),0.)-.022;
    float glass=1.-smoothstep(-aa,aa,vesselS);
    float innerS=max(abs(p.x)-(w-.012),abs(p.y)-.638);
    float interior=1.-smoothstep(0.,aa,innerS);

    float vignette=exp(-dot(p*vec2(.76,.88),p*vec2(.76,.88))*.72);
    float halo=exp(-p.x*p.x*2.8-pow((p.y+.02)*1.25,2.));
    vec3 c=vec3(.0025,.0035,.009)+vec3(.018,.005,.009)*vignette;
    c+=vec3(.024,.004,.008)*halo;
    c+=vec3(.042,.007,.009)*exp(-p.x*p.x*2.4-pow((p.y+.10)*1.45,2.));
    c+=vec3(.30,.045,.010)*exp(-p.x*p.x*8.-pow((p.y+.84)*15.,2.));

    float heat=sat(1.-(p.y+.38)*.72);
    float convection=.5+.5*sin(t*.18+p.y*4.2+sin(p.x*7.));
    vec3 chamber=mix(vec3(.013,.005,.022),vec3(.088,.010,.025),smoothstep(-.55,.55,.18-p.y));
    chamber+=vec3(.026,.007,.009)*convection*exp(-p.x*p.x*7.);
    chamber+=vec3(.070,.014,.006)*exp(-pow(abs(p.y+.56)*7.,2.))*heat;

    vec2 grad;
    float field=waxField(p,t,grad);
    float edge=max(.018,fwidth(field)*1.25);
    float wax=smoothstep(.78-edge,.78+edge,field);
    float core=smoothstep(1.28,2.35,field);
    vec3 normal=normalize(vec3(-grad*.025,1.0));
    vec3 lightDir=normalize(vec3(-.48,.70,.88));
    vec3 halfDir=normalize(lightDir+vec3(0.,0.,1.));
    float diffuse=.34+.66*max(dot(normal,lightDir),0.);
    float rough=mix(.38,.30,uQuality);
    float spec=pow(max(dot(normal,halfDir),0.),mix(48.,30.,rough));
    float broadSpec=pow(max(dot(normal,normalize(vec3(.38,.52,1.))),0.),16.);
    float rim=pow(1.-sat(normal.z),2.25);
    float subsurface=1.-smoothstep(.12,.95,length(grad)*.045);

    float marbleA=noise2(p*(10.0+3.0*uQuality)+vec2(t*.09,-t*.13));
    float marbleB=.5+.5*sin(marbleA*6.283+p.x*8.0-t*.12);
    float bands=.5+.5*sin(p.y*30.+3.8*marbleA+sin(p.x*11.-t*.26)*1.4);
    float veins=smoothstep(.88,.985,bands)*wax;
    float hotCore=exp(-p.x*p.x*30.-pow((p.y+.36)*2.5,2.))*heat;
    vec3 waxBase=mix(vec3(.22,.012,.004),vec3(.82,.23,.024),sat(.22+.50*marbleA+.18*heat));
    waxBase=mix(waxBase,vec3(1.0,.60,.15),smoothstep(.60,.92,marbleB)*.40);
    vec3 waxColor=waxBase*(.36+.64*diffuse);
    waxColor+=vec3(1.0,.54,.15)*spec*1.35;
    waxColor+=vec3(.40,.16,.032)*broadSpec*.48;
    waxColor+=vec3(.34,.095,.018)*rim;
    waxColor+=vec3(.34,.12,.024)*subsurface*.24;
    waxColor+=vec3(.19,.050,.008)*veins;
    waxColor+=vec3(.26,.058,.007)*hotCore;
    waxColor=mix(waxColor,vec3(.15,.008,.003),core*.45);
    float contourGlow=exp(-pow((field-.78)*11.,2.));
    waxColor+=vec3(.92,.29,.045)*contourGlow*.26;

    chamber=mix(chamber,waxColor,wax);
    chamber+=vec3(.080,.015,.004)*smoothstep(.22,.58,field)*(1.-wax);
    float streamX=.028*sin(p.y*5.0-t*.20)+.010*sin(p.y*13.0+t*.13);
    float stream=exp(-pow((p.x-streamX)*38.,2.))*smoothstep(-.48,.32,p.y);
    chamber+=vec3(.040,.012,.004)*stream;

    // Small entrained bubbles rise independently of the larger wax lobes.
    float bubbles=0.;
    for(int j=0;j<3;j++){
        float k=float(j);
        float phase=fract(t*(.052+.006*k)+k*.31);
        float fade=smoothstep(0.,.08,phase)*(1.-smoothstep(.88,1.,phase));
        float by=mix(-.40,.48,phase);
        float bx=.105*sin(t*.19+k*2.4+phase*2.2);
        float radius=.009+.003*(.5+.5*sin(k*4.1+t*.3));
        float d=length(p-vec2(bx,by));
        bubbles+=exp(-pow((d-radius)*360.,2.))*fade;
        bubbles+=.24*exp(-d*d*1700.)*fade;
    }
    chamber+=vec3(.28,.10,.026)*bubbles;
    c=mix(c,chamber,interior);

    // A soft meniscus separates the heated reservoir from the rising columns.
    float meniscusY=-.548+.018*cos(p.x*8.-t*.16)+.006*sin(p.x*19.+t*.11);
    float meniscus=exp(-pow((p.y-meniscusY)*145.,2.))*step(abs(p.x),w-.012);
    c+=vec3(.32,.105,.024)*meniscus*interior;

    float bend=.008*sin(p.y*8.-t*.18)+.004*sin(p.y*17.+t*.12);
    float leftRail=exp(-pow((p.x+w*.82+.010*sin(p.y*5.+t*.08)+bend)*82.,2.));
    float rightRail=exp(-pow((p.x-w*.82-.008*sin(p.y*4.-t*.06)-bend)*95.,2.));
    float frontReflection=exp(-pow((p.x+.025*sin(p.y*8.+t*.09))*17.,2.))*exp(-p.y*p.y*.35);
    float glint=exp(-pow((p.x+w*.58+.006*sin(p.y*8.))*170.,2.))*smoothstep(-.48,.45,p.y);
    c+=vec3(.23,.115,.105)*leftRail*glass+vec3(.12,.075,.14)*rightRail*glass;
    c+=vec3(.066,.050,.058)*frontReflection*glass+vec3(.36,.22,.12)*glint*glass;
    c+=vec3(.14,.042,.023)*exp(-abs(vesselS)*75.)*glass;

    float capTop=1.-smoothstep(.055,.064,abs(p.y-.704));
    float capBottom=1.-smoothstep(.060,.070,abs(p.y+.704));
    float capW=mix(.255,.178,step(0.,p.y));
    float groove=.5+.5*cos(p.y*250.);
    float brushed=.5+.5*sin(p.x*280.+p.y*13.);
    vec3 metal=vec3(.058,.071,.088)+vec3(.33,.30,.24)*exp(-pow((p.x+.025)*8.5,2.));
    metal*=.89+.11*groove+.022*brushed;
    metal+=vec3(.23,.17,.10)*pow(max(0.,1.-abs(p.x+.04)*3.8),7.);
    metal+=vec3(.15,.14,.12)*exp(-pow((abs(p.y)-.65)*145.,2.));
    float capMask=max(capTop,capBottom)*(1.-smoothstep(capW-.008,capW+.006,abs(p.x)));
    c=mix(c,metal,capMask);
    c+=vec3(.16,.12,.075)*exp(-pow((abs(p.y)-.65)*95.,2.))*step(abs(p.x),w+.008);
    c*=.92+.08*vignette;
    color=vec4(clamp(c,0.,1.),1.);
}
