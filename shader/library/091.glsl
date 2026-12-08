// A twelve-lancet rose window with bronze tracery and living jewel light.
float roseOgee(vec2 q,vec2 c,float spread,float radius){
    float a=length(q-(c+vec2(0.,spread)))-radius;
    float b=length(q-(c-vec2(0.,spread)))-radius;
    return max(a,b);
}
float roseStroke(float d,float width,float aa){return 1.-smoothstep(width-aa,width+aa,abs(d));}
vec3 roseGlass(float id){
    vec3 c=vec3(.67,.022,.070);
    c=mix(c,vec3(.018,.175,.60),step(.5,id));
    c=mix(c,vec3(.98,.34,.040),step(1.5,id));
    c=mix(c,vec3(.39,.085,.58),step(2.5,id));
    c=mix(c,vec3(.014,.37,.27),step(3.5,id));
    return c;
}
void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=uvp(pixel);
    float r=length(p),a=atan(p.y,p.x+.000001);
    float aa=2./max(1.,min(uResolution.x,uResolution.y));
    const float sector=PI/6.;
    float f=mod(a+sector*.5,sector)-sector*.5;
    vec2 z=vec2(cos(f),sin(f))*r;
    float cell=mod(floor((a+PI)/sector),12.);

    float outerOgee=abs(roseOgee(z,vec2(.515,0.),.158,.354));
    float innerOgee=abs(roseOgee(z,vec2(.315,0.),.078,.193));
    float trefoilAngle=atan(z.y,z.x-.445);
    float trefoil=abs(length(z-vec2(.445,0.))-(.092+.017*cos(3.*trefoilAngle)));
    float quatrefoil=abs(r-(.145+.023*cos(4.*a)+.006*cos(12.*a)));
    float centerRose=abs(r-(.073+.010*cos(12.*a)));
    float hub=abs(r-.108);
    float innerRing=abs(r-.222);
    float middleRing=abs(r-.354);
    float outerRing=abs(r-.744);
    float frameRing=abs(r-.842);
    float outerBead=abs(r-.862);

    float radial=abs(f)*r;
    radial=mix(1.,radial,smoothstep(.15,.225,r));
    float veinCurve=.024*sin((z.x-.19)*7.0)+.008*sin((z.x-.19)*14.);
    float vein=abs(z.y-veinCurve);
    vein=mix(1.,vein,step(.255,z.x)*(1.-step(.795,z.x)));
    float transom=abs(z.y-.012*sin(z.x*13.));
    transom=mix(1.,transom,step(.355,z.x)*(1.-step(.61,z.x)));

    float lead=min(outerOgee,innerOgee);
    lead=min(lead,min(trefoil,quatrefoil));
    lead=min(lead,min(centerRose,hub));
    lead=min(lead,min(innerRing,min(middleRing,min(outerRing,min(frameRing,outerBead)))));
    lead=min(lead,min(radial,min(vein,transom)));

    float chamber=step(.222,r)+step(.354,r)+step(.744,r);
    float halfPane=step(0.,z.y);
    float paneSeed=h2(vec2(cell*1.73+chamber*3.17,halfPane+chamber*5.3));
    float palette=floor(paneSeed*5.);
    vec3 glass=roseGlass(palette);
    glass*=mix(.88,1.14,h2(vec2(cell+17.,chamber*4.+halfPane)));

    float slow=uTime*.045;
    float grain=fb(p*12.0+vec2(slow*.42,-slow*.66));
    float striae=.5+.5*cos(z.x*76.+z.y*34.+grain*3.4+uTime*.10);
    float wave=.5+.5*sin(z.x*17.-z.y*12.+grain*3.8-uTime*.13);
    vec2 sunDir=normalize(vec2(cos(uTime*.145),sin(uTime*.145)+.24));
    float incidence=.5+.5*dot(normalize(p+vec2(.0001)),sunDir);
    float thickness=.79+.20*incidence+.045*wave;
    float absorption=exp(-.38*max(0.,.14-lead));
    glass*=thickness*absorption*(.94+.10*grain+.045*striae);

    float causticPhase=a*12.+r*18.-uTime*.38+grain*.62;
    float causticR=pow(max(0.,cos(causticPhase+.045)),16.);
    float causticG=pow(max(0.,cos(causticPhase)),16.);
    float causticB=pow(max(0.,cos(causticPhase-.055)),16.);
    glass+=vec3(causticR,causticG,causticB)*vec3(.34,.22,.13)*(.28+.72*paneSeed);
    float movingLight=pow(max(0.,dot(normalize(p+vec2(.0001)),sunDir)),9.)*smoothstep(.12,.23,r)*(1.-smoothstep(.76,.88,r));
    float glint=movingLight*(.55+.45*sin(uTime*.22+r*15.+a*3.));
    glass+=vec3(.19,.12,.075)*glint*.40;
    float glassRim=exp(-lead*29.)*(.5+.5*incidence);
    glass+=vec3(.065,.034,.023)*glassRim;
    glass=pow(max(glass,vec3(0.)),vec3(.90));

    vec3 bg=vec3(.004,.004,.009);
    float vignette=1.-smoothstep(.12,1.5,r);
    float halo=exp(-abs(r-.93)*21.);
    float beam=pow(max(0.,cos(a*6.-uTime*.12)),18.)*exp(-r*1.02);
    float ray=pow(max(0.,cos(a*12.+uTime*.07)),27.)*exp(-r*1.38);
    bg+=vec3(.032,.009,.010)*halo+vec3(.029,.009,.015)*beam*vignette;
    bg+=vec3(.016,.010,.020)*ray*vignette;

    float stoneBand=smoothstep(.865,.878,r)*(1.-smoothstep(.945,.957,r));
    float tooling=.5+.5*cos(a*48.+grain*1.6);
    float stoneGrain=.5+.5*cos(r*78.+a*5.+grain*2.2);
    float stoneTone=.67+.18*stoneGrain+.10*tooling;
    vec3 stone=mix(vec3(.042,.031,.030),vec3(.25,.165,.112),stoneGrain)*stoneTone;
    float groove=min(abs(r-.882),min(abs(r-.91),abs(r-.944)));
    float grooveMask=1.-smoothstep(.002,.007,groove);
    float bevel=exp(-abs(r-.889)*155.)+exp(-abs(r-.938)*155.);
    stone=mix(stone,vec3(.012,.010,.013),grooveMask*.67);
    stone+=vec3(.20,.12,.062)*bevel*.24;
    float bead=exp(-pow((r-.93)*245.,2.))*pow(.5+.5*cos(a*48.),12.);
    stone+=vec3(.31,.17,.075)*bead*.40;

    float window=1.-smoothstep(.854,.872,r);
    float leadMask=roseStroke(lead,.00425,aa*.78);
    float bevelLead=exp(-abs(lead-.008)*190.);
    float shadow=exp(-lead*118.);
    vec3 leadColor=vec3(.006,.007,.012)+vec3(.28,.17,.085)*bevelLead*.40;
    leadColor+=vec3(.018,.031,.057)*shadow*.18;
    vec3 pane=glass*(.98+.07*exp(-lead*46.));
    pane+=vec3(.050,.030,.021)*exp(-lead*40.);
    vec3 inside=mix(pane,leadColor,leadMask);
    inside+=vec3(.27,.16,.078)*exp(-abs(lead-.013)*145.)*.075;

    float coreGlow=exp(-r*32.)*(.5+.5*cos(12.*a-uTime*.20));
    inside+=vec3(.18,.075,.035)*coreGlow*.30;
    vec3 result=mix(bg,inside,window);
    result=mix(result,stone,stoneBand);
    result+=vec3(.19,.085,.036)*(1.-smoothstep(.002,.012,abs(r-.872)))*.22;
    color=vec4(clamp(result,0.,1.),1.);
}