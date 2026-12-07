float schlNoise(vec2 p){
    float v=0.,a=.55;
    for(int i=0;i<3;i++){if(i==2&&uQuality<.5)break;v+=a*noise2(p);p=rot(.57)*p*2.02+7.;a*=.5;}
    return v/(uQuality<.5?.825:.9625);
}

vec2 flowDomain(vec2 p,float t){
    float h=max(p.y+.79,0.);
    float rise=smoothstep(-.035,.22,p.y+.79);
    vec2 q=p;
    q.x-=rise*(.112*sin(h*3.12-t*.52)+.038*sin(h*8.45+t*.68));
    vec2 a=q-vec2(.108*sin(t*.28),.17+.095*sin(t*.35));
    vec2 b=q-vec2(-.098*cos(t*.25),.50+.085*cos(t*.31));
    q+=vec2(-a.y,a.x)*exp(-dot(a,a)/.061)*.16;
    q-=vec2(-b.y,b.x)*exp(-dot(b,b)/.079)*.17;
    q.y+=.012*sin(q.x*8.2+h*3.9-t*.90)*rise;
    return q;
}

float schlDensity(vec2 p,float t){
    float h=p.y+.79;
    float gate=smoothstep(-.035,.105,h)*(1.-smoothstep(1.43,1.77,h));
    vec2 q=flowDomain(p,t);
    float center=.118*sin(h*3.18-t*.51)+.037*sin(h*8.55+t*.69);
    float width=.070+.198*sat(h*.66);
    float lateral=(q.x-center)/width;
    float n=schlNoise(vec2(q.x*9.1,h*5.0-t*1.54));
    float core=exp(-lateral*lateral*1.12);
    float shear=exp(-pow((abs(lateral)-.88)*1.42,2.));
    float texture=.67+.74*(n-.46);
    float crest=exp(-pow((h-1.22)/.24,2.))*exp(-lateral*lateral*.68);
    return max(0.,gate*exp(-max(h,0.)*.22)*(core*texture+.15*shear*(.52+.48*n)+.11*crest));
}

void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=uvp(pixel);
    float t=uTime;
    float f=schlDensity(p,t);
    float e=mix(.0080,.0048,uQuality);
    float fl=schlDensity(p-vec2(e,0.),t),fr=schlDensity(p+vec2(e,0.),t);
    float fd=schlDensity(p-vec2(0.,e),t),fu=schlDensity(p+vec2(0.,e),t);
    vec2 grad=vec2(fr-fl,fu-fd)/(2.*e);
    float gradLen=length(grad);
    float directional=dot(grad,normalize(vec2(.95,.31)));
    float signedEdge=directional/(1.+abs(directional)*.34);
    float edge=1.-exp(-gradLen*.63);
    float polarity=sat(.5+.5*signedEdge*1.72);
    float micro=noise2(vec2(p.x*27.+t*.29,p.y*16.5-t*2.35));
    edge*=.86+.30*micro;

    float refractedY=p.y+clamp(directional,-2.3,2.3)*.015;
    float broadBands=.5+.5*cos((refractedY+.016*p.x)*20.5+.25*sin(p.x*1.9));
    float fineBands=.5+.5*cos(refractedY*49.+.17*sin(p.x*2.8));
    float razorBands=pow(fineBands,13.);
    vec3 c=vec3(.007,.015,.024);
    c+=vec3(.012,.028,.040)*broadBands;
    c+=vec3(.024,.049,.063)*razorBands*(.44+.56*edge);
    c*=1.-.13*smoothstep(.43,2.05,length(vec2(p.x*.52,p.y*.78)));

    vec3 cold=vec3(.095,.49,.82);
    vec3 warm=vec3(1.0,.365,.105);
    vec3 schlieren=mix(cold,warm,polarity);
    float contour=.5+.5*cos(f*23.-t*.26);
    float fineStructure=.78+.22*contour;
    c+=schlieren*edge*(.47+.53*sqrt(sat(f)))*fineStructure;
    c+=mix(vec3(.075,.27,.42),vec3(.92,.25,.075),polarity)*pow(sat(f),2.)*.18;

    float plate=sdBox(vec3(p-vec2(0.,-.845),0.),vec3(.289,.035,.1));
    float plateMask=1.-smoothstep(-.006,.006,plate);
    c=mix(c,vec3(.043,.073,.089),plateMask);
    float topEdge=exp(-pow((p.y+.807)/.006,2.))*step(-.27,p.x)*step(p.x,.27);
    c+=vec3(.15,.23,.25)*topEdge*.32;
    float emitter=exp(-abs(p.y+.808)*122.)*exp(-pow(abs(p.x)/.208,5.));
    c+=vec3(1.0,.28,.07)*emitter;
    color=vec4(clamp(c,0.,1.),1.);
}
