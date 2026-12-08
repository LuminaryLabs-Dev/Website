// Nacre Cross-Section — pass 3: pearl-rich cutaway, staggered aragonite platelets and a moving spectral reflection.
void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=uvp(pixel);
    float aspect=uResolution.x/uResolution.y;
    float wide=smoothstep(1.22,1.72,aspect);
    float portrait=1.-smoothstep(.72,1.02,aspect);
    vec2 stretch=mix(vec2(1.,1.),vec2(1.16,.80),portrait);
    stretch=mix(stretch,vec2(.80,1.08),wide);
    vec2 q=rot(-.12)*p;
    vec2 origin=mix(vec2(-.015,.015),vec2(-.105,.012),wide);
    vec2 d=(q-origin)*stretch;
    float r=length(d);
    float a=atan(d.y,d.x);
    float cycle=6.2831853*mod(uTime,max(1.,uDuration))/max(1.,uDuration);

    float field=fb(q*2.45)-.5;
    float edgeNoise=noise2(vec2(cos(a),sin(a))*3.1)-.5;
    float shellR=.945+.026*cos(a-.24)+.015*sin(2.*a+.38)+.007*edgeNoise;
    float organic=smoothstep(.095,.34,r);
    float warp=r+organic*(.029*sin(2.*a+r*4.8)+.013*sin(5.*a-r*9.8))+.008*field;
    float layer=warp*23.0+.135*sin(2.*a)+.043*sin(5.*a)+.014*sin(8.*a);
    float f=fract(layer);
    float ridge=exp(-pow((f-.40)/.215,2.));
    float groove=exp(-pow((f-.955)/.073,2.));
    float shell=1.-smoothstep(shellR-.009,shellR+.014,r);

    float row=floor(layer);
    float column=a*30.+mod(row,2.)*.5+.09*sin(row*1.25+2.*a);
    float cell=fract(column);
    float seamDistance=min(cell,1.-cell);
    float seam=1.-smoothstep(.016,.072,seamDistance);
    float platelet=h2(vec2(row,floor(column)));
    float facet=.5+.5*cos(6.2831853*cell+row*.58);
    float plateletTone=.94+.085*platelet+.028*facet;
    float plateletEdge=exp(-pow((seamDistance-.065)/.028,2.));

    vec2 radial=normalize(d+vec2(.0001));
    float facing=abs(dot(radial,normalize(vec2(.34,.94))));
    float grazing=pow(1.-facing,1.2);
    vec3 normal=normalize(vec3(-dFdx(warp)*34.,-dFdy(warp)*34.,1.));
    vec3 viewDir=vec3(0.,0.,1.);
    float cosView=max(.08,dot(normal,viewDir));
    float opticalDepth=layer*.098+(1.-cosView)*.48+platelet*.075+.026*sin(2.*a+cycle*.8);
    vec3 wavelengths=vec3(1.,1.12,1.255);
    vec3 spectral=.5+.5*cos(6.2831853*(opticalDepth*wavelengths+vec3(.015,.16,.325)));
    vec3 pearlBase=vec3(.765,.755,.735);
    vec3 filmColor=pearlBase+(spectral-.5)*vec3(.31,.29,.37);
    vec3 mineral=mix(vec3(.255,.275,.275),vec3(.64,.565,.475),smoothstep(.04,.93,f));
    vec3 c=mix(mineral,filmColor,ridge*.76);
    c+=(spectral-.5)*ridge*vec3(.052,.047,.067);
    c-=vec3(.025,.028,.029)*groove;
    c*=plateletTone;
    c-=vec3(.018,.024,.029)*seam*.52;
    c+=vec3(.075,.086,.095)*plateletEdge*(.3+grazing)*.16;

    float stria=.5+.5*sin(216.*a+layer*1.75+field*3.0);
    float microNoise=noise2(q*37.)-.5;
    c*=.984+.016*stria;
    c*=.987+.026*microNoise;

    vec3 lightDir=normalize(vec3(-.48,.74,.84));
    vec3 halfDir=normalize(viewDir+lightDir);
    float diffuse=.80+.20*max(0.,dot(normal,lightDir));
    float specular=pow(max(0.,dot(normal,halfDir)),62.);
    float broadSpecular=pow(max(0.,dot(normal,halfDir)),18.);
    float fresnel=pow(1.-cosView,4.);
    c*=diffuse;
    c+=vec3(1.,.975,.93)*specular*.20;
    c+=vec3(.76,.84,.91)*broadSpecular*.035;
    c+=filmColor*fresnel*.095;

    float sweepAxis=dot(q,normalize(vec2(-.74,.39)));
    float sweepPosition=.50*sin(cycle);
    float sweep=exp(-pow((sweepAxis-sweepPosition)/.205,2.));
    float sweepCore=exp(-pow((sweepAxis-sweepPosition)/.060,2.));
    float caustic=pow(max(0.,cos(layer*.34+2.*a-cycle*1.65)),12.);
    float flow=.5+.5*sin(layer*.68+2.*a-cycle*.72);
    c=mix(c,c*(1.10+.08*grazing)+vec3(.045,.055,.070),sweep*.52);
    c+=vec3(.32,.40,.49)*sweepCore*(.35+grazing)*.30;
    c+=vec3(.72,.80,.88)*caustic*.050;
    c+=filmColor*ridge*flow*.028;

    float calciteBand=smoothstep(shellR-.17,shellR-.105,r)*(1.-smoothstep(shellR-.018,shellR+.005,r));
    float outerStrata=.5+.5*sin((shellR-r)*165.+field*2.);
    vec3 calcite=vec3(.69,.605,.49)+(spectral-.5)*vec3(.04,.035,.04);
    calcite*=.97+.035*outerStrata;
    c=mix(c,calcite,calciteBand*.72);
    float innerLip=exp(-abs(r-(shellR-.068))*62.);
    float outerLip=exp(-abs(r-shellR)*112.);
    c+=vec3(.20,.155,.12)*innerLip*.23;
    c+=vec3(1.,.95,.86)*outerLip*.66;

    float nucleus=1.-smoothstep(.07,.225,r);
    vec3 nucleusColor=vec3(.55,.59,.59)+(spectral-.5)*.085;
    float nucleusGlint=exp(-dot((q-origin)-vec2(-.12,.18),(q-origin)-vec2(-.12,.18))*28.);
    nucleusColor+=vec3(.11,.13,.14)*nucleusGlint;
    c=mix(c,nucleusColor,nucleus*.82);

    vec2 speckCell=floor(q*vec2(31.,26.));
    vec2 speckUv=fract(q*vec2(31.,26.))-.5;
    float inclusion=step(.992,h2(speckCell))*exp(-dot(speckUv,speckUv)*120.);
    c+=vec3(.42,.48,.49)*inclusion*.14;

    vec3 bg=vec3(.005,.010,.018)+vec3(.027,.040,.057)*exp(-dot(p,p)*.48);
    float halo=exp(-pow((length((q-origin)*vec2(.84,1.02))-1.10)/.34,2.));
    bg+=vec3(.021,.035,.050)*halo;
    float shadow=exp(-pow((r-shellR-.050)/.058,2.));
    bg-=vec3(.007,.010,.014)*shadow;
    c=mix(bg,c,shell);
    color=vec4(clamp(c,0.,1.),1.);
}
