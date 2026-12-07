// Lenticular Eclipse — pass 3: refined eclipse plate and efficient cylindrical lens response.
float eclipseDisk(float d,float radius,float aa){return 1.-smoothstep(radius-aa,radius+aa,d);}
float pwr5(float x){float x2=x*x;return x2*x2*x;}
vec3 dayPlate(vec2 p,float t,float aa,float detail){
    float r=length(p),a=atan(p.y,p.x+1e-6);
    vec2 moonCenter=vec2(.255,.008*sin(t*.055));
    float moonDist=length(p-moonCenter);
    float sun=eclipseDisk(r,.475,aa);
    float moon=eclipseDisk(moonDist,.438,aa);
    float grain=.5+.5*sin(p.x*63.+p.y*29.+t*.02);
    vec3 sky=vec3(.0035,.008,.022)+vec3(.010,.020,.040)*(1.-smoothstep(.1,1.15,r));
    float corona=smoothstep(.445,.478,r)*(1.-smoothstep(.492,.585,r));
    float outerCorona=smoothstep(.478,.505,r)*(1.-smoothstep(.56,.70,r));
    float ray=.68+(.20+.02*detail)*sin(a*11.+t*.10)+.10*detail*sin(a*23.-t*.07);
    float rayCore=max(0.,ray-.52)*2.;
    float ray2=rayCore*rayCore;ray2*=ray2;ray2*=ray2;
    float prominence=ray2*smoothstep(.505,.535,r)*(1.-smoothstep(.555,.615,r));
    vec3 coronaColor=vec3(1.48,.59,.19)*corona*max(.18,ray);
    coronaColor+=vec3(.82,.29,.08)*outerCorona*(.68+.32*ray);
    coronaColor+=vec3(1.0,.34,.09)*prominence*.72;
    vec3 solar=vec3(.98,.42,.12)*(.91+.09*grain)+vec3(.15,.05,.014)*grain;
    solar*=.92+.08*sin(r*75.+grain*2.);
    vec3 c=sky+coronaColor;
    c=mix(c,solar,sun*(1.-moon));
    vec3 moonFace=vec3(.0035,.008,.019)+vec3(.004,.010,.020)*clamp(.5+.5*p.y,0.,1.);
    c=mix(c,moonFace,moon);
    float limb=smoothstep(.422,.438,moonDist)*(1.-smoothstep(.441,.455,moonDist));
    float contact=(1.-smoothstep(.475,.486,r))*smoothstep(.462,.475,r)*(1.-smoothstep(.438,.449,moonDist))*smoothstep(.427,.438,moonDist);
    c+=vec3(.18,.31,.42)*limb*.38;
    float solarLimb=smoothstep(.469,.477,r)*(1.-smoothstep(.482,.495,r));
    c+=vec3(1.10,.62,.28)*solarLimb*(1.-moon)*.30;
    c+=vec3(1.25,.83,.47)*contact*.62;
    c+=vec3(.78,.36,.13)*(1.-smoothstep(.475,.489,r))*smoothstep(.461,.475,r)*(1.-moon)*.17;
    return c;
}
vec3 nightPlate(vec2 p,float t){
    float r=length(p);
    float haze=.5+.5*sin(p.x*3.3+p.y*2.2+t*.012);
    vec3 c=vec3(.0018,.0045,.016)+vec3(.015,.034,.080)*(1.-smoothstep(.15,1.15,r));
    c+=vec3(.014,.035,.082)*haze*(1.-smoothstep(.15,1.35,r));
    float limb=smoothstep(.40,.47,r)*(1.-smoothstep(.49,.59,r));
    float inner=smoothstep(.438,.449,r)*(1.-smoothstep(.456,.47,r));
    float outer=smoothstep(.52,.55,r)*(1.-smoothstep(.57,.63,r));
    float wave=.82+.18*sin(p.x*8.5-p.y*4.2-t*.12);
    c+=vec3(.13,.32,.72)*limb*wave;
    c+=vec3(.40,.69,1.)*inner*.40+vec3(.06,.17,.42)*outer*.62;
    float s=star(p*30.);
    float twinkle=.88+.12*sin(t*1.15);
    c+=vec3(.70,.84,1.)*s*twinkle;
    c+=vec3(.22,.42,.78)*smoothstep(.46,.477,r)*(1.-smoothstep(.484,.50,r))*.42;
    return c;
}
void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=uvp(pixel);
    float t=uTime;
    float minRes=max(1.,min(uResolution.x,uResolution.y));
    float aa=max(fwidth(length(p)),1.5/minRes);
    float pitch=max(4.,minRes/95.);
    float cell=fract(pixel.x/pitch);
    float lensX=2.*cell-1.;
    float lensZ=sqrt(max(.055,1.-lensX*lensX));
    float view=clamp(.5+.66*sin(t*.45),0.,1.);
    float viewAngle=(view-.5)*.72;
    float parallax=.010*viewAngle;
    float detail=mix(.78,1.,clamp(uQuality,0.,1.));
    vec3 day=dayPlate(p+vec2(parallax,0.),t,aa,detail);
    vec3 night=nightPlate(p-vec2(parallax*.72,0.),t);
    float transition=max(.055,.72*fwidth(cell));
    float interlace=smoothstep(view-transition,view+transition,cell);
    vec3 c=mix(day,night,interlace);
    float ndv=clamp(lensZ+lensX*viewAngle*.94,0.,1.);
    float fresnel=.035+.965*pwr5(1.-ndv);
    float n2=ndv*ndv,n4=n2*n2,n8=n4*n4;
    float reflection=n8*n4;
    float edge=smoothstep(.82,.99,abs(lensX));
    float groove=1.-smoothstep(.018,.075,1.-abs(lensX));
    c*=.935+.065*lensZ;
    c*=1.-.032*groove;
    c+=vec3(.045,.105,.18)*fresnel*.105;
    c+=vec3(.48,.66,.86)*reflection*.065;
    c+=vec3(.19,.28,.40)*edge*.028;
    c+=vec3(.30,.095,.025)*smoothstep(.82,.99,lensX)*.020;
    c+=vec3(.025,.12,.32)*smoothstep(.82,.99,-lensX)*.020;
    float vignette=.82+.18*(1.-smoothstep(.28,1.42,length(p*vec2(.78,1.))));
    color=vec4(tone(c*vignette),1.);
}
