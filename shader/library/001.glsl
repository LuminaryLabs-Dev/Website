// Ion Vortex — a five-arm magnetized plasma whirl with layered emission depth.
float ivBand(float x,float width,float aa){float z=x/max(width+aa,.001);return exp(-z*z);}
float ivStar(vec2 p,float footprint){
    vec2 i=floor(p),f=fract(p)-.5;
    float h=h2(i);vec2 offset=vec2(fract(h*37.1),fract(h*71.7))*.48-.24;
    float radius=mix(.032,.10,fract(h*13.7));
    float w=sqrt(radius*radius+footprint*footprint);
    return step(.969,h)*exp(-dot(f-offset,f-offset)/(w*w))*radius*radius/(w*w)*mix(.28,1.,fract(h*5.3));
}
void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=uvp(pixel)-vec2(-.052,.012),q=rot(-.155)*p;q.y*=1.105;q*=1.075;
    float t=uTime,r=length(q),a=atan(q.y,q.x+1e-7),sr=sqrt(r*r+.021*.021);
    float drift=.47*(.24*t)+.30*sin(.30*(.24*t))/(1.+2.65*r*r);
    vec2 adv=rot(-drift)*q;
    float potential=noise2(adv*2.2+vec2(.078*t,-.052*t));
    vec2 curl=vec2(dFdy(potential),-dFdx(potential));
    vec2 flow=adv+.036*curl;
    float n=fb(flow*4.35+vec2(.105*t,-.145*t));
    float n2=.5+.5*sin(6.28318*(1.35*n+1.8*potential+.035*t));
    float phase=5.*a+7.72*log(sr+.122)-5.*drift+1.02*(n-.5)+.20*(n2-.5)+.27*sin(8.3*r-.78*t);
    float ridge=abs(sin(.5*phase));
    float aa=clamp(fwidth(ridge)*.76,.004,.125);
    float body=ivBand(ridge,.43,aa);
    float spine=ivBand(ridge,.050,aa);
    float sheath=ivBand(abs(ridge-(.205+.080*sin(13.2*r-1.02*t+3.1*n))),.031,aa);
    float outer=ivBand(ridge,.69,aa);
    float grain=clamp(.58*n+.42*n2,0.,1.);
    float cloud=clamp(.72*potential+.28*n,0.,1.);
    float cloud2=clamp(.45*n+.55*n2,0.,1.);
    float finePhase=phase*4.25+18.2*r+4.6*n+1.15*n2;
    float fineAA=clamp(fwidth(cos(finePhase)),0.,1.);
    float filaments=pow(.5+.5*cos(finePhase),mix(14.,3.1,fineAA));
    float braidPhase=phase*2.35+29.*r+3.8*n2;
    float braidAA=clamp(fwidth(cos(braidPhase)),0.,1.);
    float braid=pow(.5+.5*cos(braidPhase),mix(16.,4.,braidAA));
    float radial=pow(.5+.5*cos(31.*r-2.18*t+2.8*n),13.);
    float shock=pow(.5+.5*cos(18.*r-1.52*t+3.5*n2),17.);
    float dust=ivBand(abs(ridge-.31),.034,aa)*smoothstep(.36,.77,grain);
    float asym=.73+.27*cos(2.*a-2.*drift+.68*r);
    float envelope=smoothstep(.018,.12,r)*exp(-1.30*r*r);
    float energy=envelope/(.32+r);

    // Three to five offset depth slices create a soft plasma volume around the same spiral.
    float volume=0.,volumeBlue=0.,volumeWarm=0.;
    for(int i=0;i<5;i++){
        if(uQuality<.5&&i>=2)continue;
        if(uQuality>=.5&&i>=3)continue;
        float z=(float(i)-2.)*.22;
        vec2 lp=rot(z*.19+drift*.10)*flow*(1.+z*.055)+z*vec2(.055,-.075);
        float lr=length(lp),la=atan(lp.y,lp.x+1e-7);
        float nz=.5+.5*sin(6.28318*(dot(lp,vec2(1.15,-.82))*1.35+potential*1.65+n2*.8+z*1.4+.075*t));
        float ph=5.*la+7.55*log(sqrt(lr*lr+.0005)+.12)-5.*drift+.92*(nz-.5)+z*.48+.16*sin(lr*8.-.72*t);
        float arm=ivBand(abs(sin(.5*ph)),.49,.035);
        float depth=exp(-z*z*2.6);
        float density=arm*depth*exp(-lr*1.10)*(.48+.82*nz);
        volume+=density;
        volumeBlue+=density*smoothstep(.30,.78,nz);
        volumeWarm+=density*(1.-smoothstep(.24,.70,nz));
    }
    float volumeScale=uQuality<.5?.43:.29;
    vec3 c=vec3(.0009,.0011,.006)+exp(-r*r*1.0)*vec3(.008,.003,.025);
    float nebula=pow(max(0.,cloud-.28),1.55);
    float haze=exp(-r*r*1.28)*(.17*nebula+.085*cloud2);
    c+=haze*vec3(.075,.023,.18);
    c+=volume*envelope*volumeScale*vec3(.19,.038,.48);
    c+=volumeBlue*envelope*volumeScale*vec3(.015,.12,.30);
    c+=volumeWarm*envelope*volumeScale*vec3(.12,.035,.08);
    c+=outer*energy*(.11+.22*cloud)*vec3(.16,.024,.42)*.40;
    float armMask=1.-.50*dust;
    c+=body*energy*(.29+1.02*grain)*vec3(.34,.042,.86)*asym*armMask;
    c+=spine*energy*(.36+1.66*pow(.5+.5*cos(24.*r+1.85*t+2.25*n),7.))*vec3(.032,.50,1.38);
    c+=sheath*energy*(.24+.92*cloud2)*vec3(.98,.065,.54);
    c+=filaments*body*energy*vec3(.13,.36,.78)*(.24+.76*n2)*.56;
    c+=braid*body*energy*vec3(.055,.24,.58)*.38;
    c+=radial*spine*energy*vec3(.20,.60,.98)*.31;
    c+=shock*body*energy*vec3(.38,.19,.50)*.17;
    float hot=spine*pow(.5+.5*cos(45.*r+3.1*t+6.8*n),19.)*smoothstep(.51,.77,grain);
    c+=hot*energy*vec3(1.22,.56,.20)*.76;

    // A dark nucleus, two ionized rings and a restrained scattering corona.
    float coreRing=exp(-pow((r-.083)/.021,2.));
    float innerRing=exp(-pow((r-.043)/.011,2.));
    float corona=exp(-r*6.8)*(1.-.90*smoothstep(.021,.052,r));
    float polarGlow=exp(-pow((r-.145)/.060,2.))*(.5+.5*cos(5.*a-2.*drift));
    c+=coreRing*vec3(1.12,.48,1.92)+innerRing*vec3(.18,.60,1.52);
    c+=corona*vec3(.16,.032,.29)+polarGlow*vec3(.12,.035,.28);
    c*=1.-.60*(1.-smoothstep(.019,.051,r));

    // Three parallax star layers keep the field alive without competing with the vortex.
    for(int j=0;j<3;j++){
        float z=float(j)+1.,scale=19.+z*14.;
        vec2 s=rot(.011*t/z)*p*scale+vec2(z*19.7,z*7.3);
        float footprint=scale/max(1.,min(uResolution.x,uResolution.y));
        float twinkle=.78+.22*sin(1.02*t+z*4.6+h2(floor(s))*6.28318);
        c+=ivStar(s,footprint)*mix(vec3(.42,.58,1.),vec3(1.,.71,.85),z/4.)*.66/z*twinkle;
    }
    color=vec4(tone(c),1.);
}
