void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=uvp(pixel);
    float t=uTime;
    float plate=max(abs(p.x),abs(p.y));
    float plateMask=1.-smoothstep(.835,.855,plate);
    vec2 q=rot(.032*sin(t*.105))*p;
    vec2 x=q/.84;

    // Golden grains settle into a changing lattice of standing-wave paths.
    float modeA=sin(3.*PI*x.x)*sin(5.*PI*x.y)-sin(5.*PI*x.x)*sin(3.*PI*x.y);
    float modeB=sin(2.*PI*x.x)*sin(7.*PI*x.y)+sin(7.*PI*x.x)*sin(2.*PI*x.y);
    float modeC=sin(4.*PI*x.x)*sin(6.*PI*x.y)-sin(6.*PI*x.x)*sin(4.*PI*x.y);
    float modeD=sin(3.*PI*x.x)*sin(7.*PI*x.y)+sin(7.*PI*x.x)*sin(3.*PI*x.y);
    float field=.50*modeA*cos(t*.44)+.24*modeB*cos(t*.54+1.05)
               +.18*modeC*cos(t*.59+2.10)+.08*modeD*cos(t*.37+2.70);
    float gradient=max(length(vec2(dFdx(field),dFdy(field))),.0001);
    float nodalDistance=abs(field)/gradient;
    float bank=exp(-nodalDistance*.135)*plateMask;
    float ridge=exp(-nodalDistance*.36)*plateMask;
    float fineDeposit=exp(-nodalDistance*.22)*plateMask;

    // Larger grains build the banks while fine dust fills the gaps.
    vec2 coarseCells=x*mix(54.,72.,uQuality);
    vec2 coarseId=floor(coarseCells);
    float coarseSeed=h2(coarseId);
    vec2 coarseJitter=(vec2(h2(coarseId+17.1),h2(coarseId+39.7))-.5)*.62;
    vec2 coarseLocal=fract(coarseCells)-.5-coarseJitter;
    coarseLocal+=.025*sin(vec2(t*.19+coarseSeed*6.283,t*.15+coarseSeed*4.71));
    float coarseRadius=mix(.21,.47,coarseSeed);
    float coarseDistance=length(coarseLocal);
    float coarseAA=max(fwidth(coarseDistance),.014);
    float coarseBead=1.-smoothstep(coarseRadius-coarseAA,coarseRadius+coarseAA,coarseDistance);
    float coarseMask=smoothstep(.055,.40,bank*(.58+.42*coarseSeed));
    float coarseGrains=coarseBead*coarseMask;

    vec2 fineCells=x*mix(104.,132.,uQuality);
    vec2 fineId=floor(fineCells);
    float fineSeed=h2(fineId+71.3);
    vec2 fineJitter=(vec2(h2(fineId+91.7),h2(fineId+37.9))-.5)*.66;
    vec2 fineLocal=fract(fineCells)-.5-fineJitter;
    fineLocal+=.018*sin(vec2(t*.23+fineSeed*6.283,t*.17+fineSeed*5.13));
    float fineRadius=mix(.105,.245,fineSeed);
    float fineDistance=length(fineLocal);
    float fineAA=max(fwidth(fineDistance),.012);
    float fineBead=1.-smoothstep(fineRadius-fineAA,fineRadius+fineAA,fineDistance);
    float fineMask=smoothstep(.045,.34,fineDeposit*(.56+.44*fineSeed));
    float fineGrains=fineBead*fineMask*.62;

    vec3 background=vec3(.009,.015,.020);
    float surfaceNoise=noise2(p*18.);
    vec3 plateColor=vec3(.026,.037,.046)+vec3(.030,.036,.043)*surfaceNoise;
    plateColor*=.78+.22*exp(-dot(p,p)*1.2);
    vec3 c=mix(background,plateColor,plateMask);

    // A machined rim and four dark fasteners frame the vibrating surface.
    float innerRim=exp(-abs(plate-.805)*150.);
    float outerRim=exp(-abs(plate-.842)*95.);
    c+=vec3(.11,.080,.045)*innerRim*.42+vec3(.48,.31,.13)*outerRim*.58;
    vec2 screwOffset=abs(p)-vec2(.785,.785);
    float screwDistance=length(screwOffset);
    float screw=1.-smoothstep(.014,.021,screwDistance);
    float screwLip=exp(-abs(screwDistance-.024)*190.);
    c+=vec3(.18,.13,.075)*screwLip*.38;
    c=mix(c,vec3(.030,.037,.043),screw*.9);
    c+=vec3(.52,.34,.15)*screwLip*.12;

    // Raised sand banks catch warm highlights along each standing-wave path.
    float height=bank*.040+ridge*.010;
    vec3 bedNormal=normalize(vec3(-dFdx(height)*uResolution.y*4.2,-dFdy(height)*uResolution.y*4.2,1.));
    vec3 lightDir=normalize(vec3(-.42,.58,.70));
    float bedDiffuse=.24+.76*max(dot(bedNormal,lightDir),0.);
    float bedSpec=pow(max(dot(reflect(-lightDir,bedNormal),vec3(0.,0.,1.)),0.),22.);
    vec3 bedColor=vec3(.37,.185,.060)*bedDiffuse+vec3(1.,.76,.39)*bedSpec*.20;
    c+=bedColor*bank*.43+vec3(.24,.12,.035)*ridge*.20;

    float coarseZ=sqrt(max(.035,1.-dot(coarseLocal,coarseLocal)/(coarseRadius*coarseRadius)));
    vec3 coarseNormal=normalize(vec3(coarseLocal/coarseRadius,coarseZ));
    float coarseDiffuse=.28+.72*max(dot(coarseNormal,lightDir),0.);
    float coarseSpec=pow(max(dot(reflect(-lightDir,coarseNormal),vec3(0.,0.,1.)),0.),27.);
    vec3 coarseColor=mix(vec3(.42,.18,.040),vec3(1.18,.88,.48),.22+.78*coarseSeed);
    vec3 coarseLit=coarseColor*coarseDiffuse+vec3(1.,.86,.58)*coarseSpec*.58;
    c=mix(c,coarseLit,coarseGrains);

    float fineZ=sqrt(max(.04,1.-dot(fineLocal,fineLocal)/(fineRadius*fineRadius)));
    vec3 fineNormal=normalize(vec3(fineLocal/fineRadius,fineZ));
    float fineDiffuse=.34+.66*max(dot(fineNormal,lightDir),0.);
    float fineSpec=pow(max(dot(reflect(-lightDir,fineNormal),vec3(0.,0.,1.)),0.),19.);
    vec3 fineColor=mix(vec3(.48,.24,.075),vec3(1.,.88,.60),.30+.70*fineSeed);
    c=mix(c,fineColor*fineDiffuse+vec3(1.,.90,.68)*fineSpec*.30,fineGrains);

    // A soft pulse travels outward from the central exciter.
    float pulsePhase=fract(t/15.);
    float pulseRadius=.06+.82*pulsePhase;
    float pulseEnvelope=sin(PI*pulsePhase);
    float pulse=exp(-abs(length(x)-pulseRadius)*42.)*pulseEnvelope*plateMask;
    c+=vec3(.12,.065,.024)*pulse*.42;

    // The central exciter sits inside a small concentric metal ring.
    float center=length(p);
    float hub=1.-smoothstep(.018,.026,center);
    float hubRing=exp(-abs(center-.043)*240.);
    float hubOuter=exp(-abs(center-.060)*180.);
    c+=vec3(.15,.105,.055)*hubRing*.42+vec3(.28,.17,.075)*hubOuter*.18;
    c=mix(c,vec3(.040,.048,.054),hub*.92);
    c+=vec3(.78,.53,.24)*hubRing*.14;

    color=vec4(clamp(c,0.,1.),1.);
}
