float plumeNoise(vec2 p){
    float v=0.,a=.55;
    for(int i=0;i<3;i++){
        if(i==2&&uQuality<.5)break;
        v+=a*(noise2(p)-.5);
        p=rot(.57)*p*2.02+vec2(7.0,13.0);
        a*=.5;
    }
    return v/(uQuality<.5?.825:.9625);
}

vec2 flowDomain(vec2 p,float t){
    float h=max(p.y+.79,0.);
    float rise=smoothstep(-.03,.25,p.y+.79);
    vec2 q=p;
    q.x-=rise*(.108*sin(h*2.55-t*.33)+.032*sin(h*7.05+t*.44)+.013*sin(h*13.0-t*.68));
    vec2 a=q-vec2(.108*sin(t*.21),.24+.112*sin(t*.26));
    vec2 b=q-vec2(-.104*cos(t*.18),.69+.092*cos(t*.22));
    vec2 c=q-vec2(.036*sin(t*.15+1.0),1.10+.072*sin(t*.18));
    q+=vec2(-a.y,a.x)*exp(-dot(a,a)/.062)*.132;
    q-=vec2(-b.y,b.x)*exp(-dot(b,b)/.084)*.146;
    q+=vec2(-c.y,c.x)*exp(-dot(c,c)/.108)*.092;
    float shear=sin(q.y*5.0-t*.70+sin(q.x*3.0+t*.17));
    q.x+=rise*.017*shear;
    q.y+=rise*.0075*sin(q.x*8.6+h*3.2-t*.78);
    return q;
}

float schlDensity(vec2 p,float t){
    float h=p.y+.79;
    float gate=smoothstep(-.035,.11,h)*(1.-smoothstep(1.41,1.77,h));
    vec2 q=flowDomain(p,t);
    float center=.030*sin(h*2.38-t*.30)+.020*sin(h*6.45+t*.40);
    float width=.082+.208*smoothstep(.05,1.40,h);
    float x=(q.x-center)/width;
    float n=plumeNoise(vec2(q.x*7.35+h*1.02,h*4.12-t*1.08));
    float billow=.5+.5*sin(h*5.85-t*.88+x*1.72+n*1.35);
    float split=smoothstep(.34,1.06,h);
    float offset=(.43+.085*sin(h*2.25-t*.29))*split;
    float central=exp(-x*x*.82);
    float branchA=exp(-pow((x-offset)/.48,2.));
    float branchB=exp(-pow((x+offset)/.50,2.));
    float core=mix(central,.58*central+.27*(branchA+branchB),split*.82);
    float shearA=exp(-pow((abs(x)-(.92+.10*sin(h*3.2-t*.40)))*1.50,2.));
    float rollA=exp(-pow((x-offset-.12*sin(h*3.0-t*.58))/.23,2.));
    float rollB=exp(-pow((x+offset+.11*sin(h*2.8+t*.49))/.24,2.));
    float sideRoll=exp(-pow((abs(x)-1.42)*1.75,2.))*exp(-pow((h-.88)/.42,2.));
    float filaments=.085*(rollA+rollB)+.055*sideRoll;
    float crown=exp(-pow((h-1.27)/.30,2.))*(.52*branchA+.52*branchB);
    float texture=.84+.34*n+.085*sin(h*13.4+x*4.8-t*.88);
    return max(0.,gate*exp(-max(h,0.)*.19)*(core*texture+.17*shearA*(.58+.42*billow)+filaments*(.72+.28*billow)+.10*crown));
}

void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=uvp(pixel);
    float t=uTime;
    float f=schlDensity(p,t);
    float e=mix(.0072,.0045,uQuality);
    vec2 knife=normalize(vec2(.94,.34));
    float directional=(schlDensity(p+knife*e,t)-schlDensity(p-knife*e,t))/(2.*e);
    float signedEdge=directional/(1.+abs(directional)*.23);
    float edge=1.-exp(-abs(directional)*.86);
    float polarity=sat(.5+.5*signedEdge*1.60);
    float density=sat(f*1.30);
    float micro=noise2(vec2(p.x*23.+t*.20,p.y*15.5-t*1.45));
    edge*=.92+.16*micro;

    float opticalY=p.y+clamp(directional,-2.0,2.0)*.0155;
    float phase=opticalY+.014*p.x+.0016*sin(p.x*2.0-t*.04);
    float broad=.5+.5*cos(phase*20.8);
    float medium=.5+.5*cos(phase*35.8+.11*sin(p.x*2.65));
    float dispersion=clamp(directional,-2.2,2.2)*.006;
    float fineR=pow(.5+.5*cos((phase+dispersion)*53.0+.14*sin(p.x*2.35+t*.06)),12.);
    float fineG=pow(.5+.5*cos(phase*53.0+.14*sin(p.x*2.35+t*.06)),12.);
    float fineB=pow(.5+.5*cos((phase-dispersion)*53.0+.14*sin(p.x*2.35+t*.06)),12.);
    vec3 c=vec3(.005,.012,.020);
    c+=vec3(.010,.025,.037)*broad;
    c+=vec3(.004,.010,.017)*medium;
    c+=vec3(.019,.042,.056)*vec3(fineR,fineG,fineB)*(.38+.62*edge);
    c*=1.-.11*smoothstep(.58,2.10,length(vec2(p.x*.48,p.y*.73)));

    vec3 cold=vec3(.065,.415,.765);
    vec3 warm=vec3(1.0,.375,.102);
    vec3 schlieren=mix(cold,warm,polarity);
    float contour=.5+.5*cos(f*28.-t*.18);
    float contourRidge=pow(max(0.,contour),5.);
    float glow=1.-exp(-f*1.34);
    c+=schlieren*edge*(.42+.58*sqrt(density))*(.82+.18*contour);
    c+=mix(vec3(.12,.49,.76),vec3(1.0,.32,.085),polarity)*contourRidge*edge*.22;
    c+=vec3(.012,.034,.056)*glow*(.62+.38*micro);

    float plate=sdBox(vec3(p-vec2(0.,-.845),0.),vec3(.289,.035,.1));
    float plateMask=1.-smoothstep(-.006,.006,plate);
    c=mix(c,vec3(.043,.073,.089),plateMask);
    float topEdge=exp(-pow((p.y+.807)/.006,2.))*step(-.27,p.x)*step(p.x,.27);
    c+=vec3(.15,.23,.25)*topEdge*.32;
    float emitter=exp(-abs(p.y+.808)*122.)*exp(-pow(abs(p.x)/.208,5.));
    c+=vec3(1.0,.30,.085)*emitter;
    color=vec4(clamp(c,0.,1.),1.);
}
