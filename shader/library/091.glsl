// Gothic Rose — P03: a twelvefold cathedral rose with pointed lights, a quatrefoil heart, and backlit jewel glass.
float roseLens(vec2 p,vec2 c,float spread,float radius){
    float upper=length(p-(c+vec2(0.,spread)))-radius;
    float lower=length(p-(c-vec2(0.,spread)))-radius;
    return max(upper,lower);
}
float roseLine(float d,float width,float aa){return 1.-smoothstep(width-aa,width+aa,abs(d));}
vec3 roseGlass(float id){
    vec3 c=vec3(.56,.035,.082);
    c=mix(c,vec3(.030,.205,.56),step(.5,id));
    c=mix(c,vec3(.86,.34,.065),step(1.5,id));
    c=mix(c,vec3(.31,.105,.47),step(2.5,id));
    c=mix(c,vec3(.018,.39,.32),step(3.5,id));
    return c;
}
void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=uvp(pixel);
    float r=length(p),a=atan(p.y,p.x+.000001);
    float aa=2./min(uResolution.x,uResolution.y);
    const float sector=PI/6.;
    float f=mod(a+sector*.5,sector)-sector*.5;
    vec2 z=vec2(cos(f),sin(f))*r;
    float cell=floor((a+PI)/sector);

    // Main ogival light and a smaller inner arch establish the Gothic radial rhythm.
    float outerArch=abs(roseLens(z,vec2(.525,0.),.155,.345));
    float innerArch=abs(roseLens(z,vec2(.315,0.),.074,.190));
    float quatrefoil=abs(r-(.142+.026*cos(4.*a)));
    float hub=abs(r-.076);
    float innerRing=abs(r-.218);
    float middleRing=abs(r-.335);
    float outerRing=abs(r-.765);
    float borderRing=abs(r-.858);
    float radial=abs(f)*r;
    radial=mix(1.,radial,smoothstep(.17,.225,r));

    // One restrained curved mullion divides each main lancet into two panes.
    float veinCurve=.034*sin((z.x-.205)*6.5);
    float vein=abs(z.y-veinCurve);
    vein=mix(1.,vein,step(.245,z.x)*(1.-step(.805,z.x)));

    // Each distance remains independent so every internal tracery line is preserved.
    float lead=min(outerArch,innerArch);
    lead=min(lead,min(quatrefoil,hub));
    lead=min(lead,min(innerRing,min(middleRing,min(outerRing,borderRing))));
    lead=min(lead,min(radial,vein));

    // Pane colors vary by sector and actual chamber, avoiding uniform concentric bands.
    float chamber=0.;
    chamber+=step(.225,r);
    chamber+=step(.345,r);
    chamber+=step(.755,r);
    float halfPane=step(0.,z.y);
    float paneSeed=h2(vec2(cell*1.7+chamber*3.1,halfPane+chamber*5.7));
    float palette=floor(paneSeed*5.);
    vec3 glass=roseGlass(palette);
    glass*=mix(.91,1.10,h2(vec2(cell+11.,chamber*4.+halfPane)));

    // A single low-cost glass field supplies soft striae, thickness and light variation.
    float grain=fb(p*14.+vec2(uTime*.010,uTime*.022));
    float striae=.5+.5*cos(z.x*72.+z.y*31.+grain*3.2);
    vec2 sunDir=normalize(vec2(cos(uTime*.18),sin(uTime*.18)+.20));
    float incidence=.5+.5*dot(normalize(p+vec2(.0001)),sunDir);
    float transmission=.76+.20*incidence+.055*sin(a*2.-uTime*.24+r*7.);
    float caustic=pow(max(0.,cos(a*12.+r*18.-uTime*.32+grain*.65)),13.);
    glass*=transmission*(.88+.16*grain+.035*striae);
    glass+=vec3(.30,.17,.078)*caustic*(.24+.76*paneSeed);
    glass+=vec3(.075,.028,.016)*pow(sat(1.-abs(r-.50)*2.0),5.);

    // Quiet cathedral darkness, with a slow directional wash behind the glass.
    vec3 bg=vec3(.008,.006,.014);
    float vignette=smoothstep(1.5,.16,r);
    float halo=exp(-abs(r-.935)*17.);
    float beam=pow(max(0.,cos(a*6.-uTime*.14)),16.)*exp(-r*1.12);
    bg+=vec3(.032,.010,.009)*halo+vec3(.028,.010,.016)*beam*vignette;

    // Carved limestone ring: broad enough to read as masonry, with three fine cut edges.
    float stoneBand=smoothstep(.878,.889,r)*(1.-smoothstep(.945,.956,r));
    float tooling=.5+.5*cos(a*36.+grain*1.8);
    float stoneTone=.72+.18*grain+.10*tooling;
    vec3 stone=mix(vec3(.070,.048,.041),vec3(.225,.145,.098),grain)*stoneTone;
    float groove=min(abs(r-.891),min(abs(r-.918),abs(r-.944)));
    float grooveMask=1.-smoothstep(.0025,.008,groove);
    stone=mix(stone,vec3(.025,.019,.020),grooveMask*.58);
    float bead=exp(-pow((r-.931)*230.,2.))*pow(.5+.5*cos(a*36.),10.);
    stone+=vec3(.24,.13,.065)*bead*.26;

    float window=1.-smoothstep(.866,.883,r);
    float leadMask=roseLine(lead,.0056,aa*.72);
    float bevel=exp(-abs(lead-.011)*165.);
    float shadow=exp(-lead*115.);
    vec3 leadColor=vec3(.010,.011,.017)+vec3(.19,.125,.073)*bevel*.48;
    leadColor+=vec3(.018,.028,.048)*shadow*.24;
    vec3 pane=glass*(.93+.10*exp(-lead*55.));
    pane+=vec3(.055,.035,.025)*exp(-lead*48.);
    vec3 inside=mix(pane,leadColor,leadMask);
    inside+=vec3(.26,.15,.072)*exp(-abs(lead-.015)*130.)*.075;

    vec3 result=mix(bg,inside,window);
    result=mix(result,stone,stoneBand);
    result+=vec3(.15,.068,.030)*(1.-smoothstep(.002,.014,abs(r-.884)))*.22;
    color=vec4(clamp(result,0.,1.),1.);
}
