// Seismic Section — Pass 3 qualification optimization.
// Original 2D cutaway, displaced fault, epicenter and twin illustrative wavefronts preserved.
float ssFold(vec2 p){
    float broad=.108*sin(p.x*2.12+.32*sin(p.y*1.48));
    float secondary=.037*sin(p.x*4.62-p.y*1.58);
    float arch=.028*cos(p.x*2.75+p.y*.38);
    return broad+secondary+arch;
}
float ssFaultPlane(vec2 p){return p.x+.27*p.y-.20;}
float ssThrow(vec2 p){
    float side=smoothstep(-.026,.026,ssFaultPlane(p));
    float depth=smoothstep(-1.20,.78,p.y);
    return .19*side*depth;
}
float ssPulse(float distance,float travel,float width,float frequency){
    float delta=abs(distance-travel);
    float envelope=1.-smoothstep(0.,.12,delta);
    float carrier=.43+.57*cos((distance-travel)*frequency);
    return envelope*carrier;
}
vec3 ssLithology(float layer){
    float m=mod(abs(layer),7.);
    if(m<1.) return vec3(.215,.119,.078);
    if(m<2.) return vec3(.49,.286,.164);
    if(m<3.) return vec3(.71,.515,.315);
    if(m<4.) return vec3(.29,.218,.165);
    if(m<5.) return vec3(.61,.412,.235);
    if(m<6.) return vec3(.405,.315,.235);
    return vec3(.76,.61,.39);
}
void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=uvp(pixel);
    float aspect=uResolution.x/max(1.,uResolution.y);
    float portrait=1.-smoothstep(.78,1.12,aspect);
    p.x*=mix(1.,1.34,portrait);

    float cycle=mod(uTime,13.6);
    float travel=cycle*.25;
    float eventFade=smoothstep(0.,.18,cycle)*(1.-smoothstep(12.25,13.6,cycle));
    vec2 source=vec2(-.62,.64);
    vec2 delta=p-source;
    float fold=ssFold(p);
    float throw=ssThrow(p);
    float localStructure=fold+throw;
    float velocity=1.+.052*sin(delta.x*2.65+delta.y*2.05+localStructure*3.5);
    float r=length(delta*vec2(.92,1.18))*velocity;
    float fade=(1.-smoothstep(2.62,3.4,travel))*eventFade;
    float primary=ssPulse(r,travel,11.,70.)*fade;
    float secondaryTravel=travel*.68;
    float secondary=ssPulse(r,secondaryTravel,13.2,82.)*(1.-smoothstep(2.45,3.38,travel))*eventFade;
    float waveWarp=.0115*sin((r-travel)*44.)*primary+.0065*sin((r-secondaryTravel)*51.)*secondary;

    float strata=p.y+localStructure+waveWarp;
    float grain=noise2(p*mix(10.,15.,uQuality));
    float level=strata*7.35+.042*sin(p.x*1.25+p.y*1.9);
    float band=fract(level);
    float index=floor(level);
    vec3 rock=ssLithology(index);
    float depth=smoothstep(-1.,.72,p.y);
    rock*=mix(.69,1.08,depth);
    rock*=.79+.36*grain;

    float aa=max(.008,fwidth(level));
    float edge=min(band,1.-band);
    float bedBoundary=1.-smoothstep(aa*.45,.038+aa,edge);
    float lamina=1.-smoothstep(.012,.062,abs(fract(level*4.35)-.5));
    float mineralSeam=1.-smoothstep(.004,.018,abs(fract(level*2.05+.16)-.5));
    rock=mix(rock,vec3(.078,.054,.043),bedBoundary*.56);
    rock=mix(rock,vec3(.84,.69,.45),lamina*.13);
    rock=mix(rock,vec3(.155,.103,.068),mineralSeam*.22);

    vec2 bedGradient=vec2(dFdx(strata),dFdy(strata));
    float relief=clamp(.94-.58*bedGradient.x+.16*bedGradient.y,.72,1.13);
    rock*=relief;

    float fault=ssFaultPlane(p);
    float faultDistance=abs(fault)/1.036;
    float damage=1.-smoothstep(.008,.14,faultDistance);
    float core=1.-smoothstep(.001,.028,faultDistance);
    float striation=.5+.5*sin((p.y-p.x*.265)*122.+grain*2.);
    float fractureMask=smoothstep(.70,.89,grain)*damage;
    float jointDistance=abs(p.x*.82+p.y*.47+.67);
    float joint=(1.-smoothstep(.004,.045,jointDistance))*(.28+.72*grain);
    rock=mix(rock,vec3(.19,.122,.082),damage*.34);
    rock=mix(rock,vec3(.058,.041,.035),core*.82);
    rock+=vec3(.12,.078,.041)*damage*striation*.18;
    rock=mix(rock,vec3(.092,.066,.051),fractureMask*.32);
    rock=mix(rock,vec3(.11,.077,.058),joint*.18);

    float surfaceBase=mix(.94,1.46,portrait);
    float surface=surfaceBase+.012*sin(p.x*2.8)+.006*sin(p.x*8.0+.4);
    float section=1.-smoothstep(surface-.004,surface+.012,p.y);
    float topEdge=1.-smoothstep(.001,.025,abs(p.y-surface));
    float soilCap=(1.-smoothstep(.006,.06,abs(p.y-(surface-.036))))*section;
    vec3 upper=mix(vec3(.018,.027,.039),vec3(.042,.050,.058),smoothstep(surface,surface+.22,p.y));
    rock=mix(upper,rock,section);
    rock=mix(rock,vec3(.34,.225,.132),soilCap*.43);
    rock+=vec3(.16,.105,.058)*topEdge*.34;

    float grid=min(abs(fract(p.x*2.+.5)-.5),abs(fract(p.y*2.+.5)-.5));
    float gridLine=(1.-smoothstep(.002,.008+1.2/min(uResolution.x,uResolution.y),grid))*section;
    rock=mix(rock,vec3(.86,.73,.52),gridLine*.043);

    float primaryLine=clamp(primary*.76*section,0.,.82);
    float secondaryLine=clamp(secondary*.56*section,0.,.72);
    rock=mix(rock,vec3(.095,.65,.77),primaryLine);
    rock=mix(rock,vec3(.91,.47,.175),secondaryLine);
    rock+=vec3(.025,.13,.18)*primary*section*.19;
    rock+=vec3(.16,.062,.013)*secondary*section*.14;

    float sourceDist2=dot(delta,delta);
    float sourceMark=(1.-smoothstep(.00005,.00068,sourceDist2))*section;
    float sourceHalo=(1.-smoothstep(.025,.20,length(delta)))*section;
    float sourcePulse=.88+.12*sin(uTime*4.1);
    rock=mix(rock,vec3(.96,.88,.68),sourceMark*sourcePulse);
    rock+=vec3(.18,.125,.055)*sourceHalo*.15;

    float vignette=1.-.10*smoothstep(.82,1.95,length(p*vec2(.72,1.)));
    color=vec4(clamp(rock*vignette,0.,1.),1.);
}
