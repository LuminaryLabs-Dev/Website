// Hyperbolic Loom — pass 3: metric-correct geodesic web, central rosette and optimized dial detail.
float hlGeoDistance(vec2 p,float a,float b){
    vec2 u=vec2(cos(a),sin(a)),v=vec2(cos(b),sin(b));
    float det=u.x*v.y-u.y*v.x;
    if(abs(det)<.045)return 10.;
    vec2 c=vec2((v.y-u.y)/det,(u.x-v.x)/det);
    float radius=sqrt(max(dot(c,c)-1.,0.));
    return abs(length(p-c)-radius);
}
void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=uvp(pixel);float t=uTime;
    vec2 q=p/.84;float r=length(q);float a=atan(q.y,q.x+1e-7);
    float aa=max(fwidth(r)*1.2,.0010);
    vec3 col=vec3(.003,.007,.018)+vec3(.013,.027,.045)*exp(-dot(p,p)*1.55);
    float disk=1.-smoothstep(.996,1.014,r);
    float web=0.;vec3 webColor=vec3(0.);
    for(int i=0;i<12;i++){
        float ai=6.2831853*(float(i)+.08*sin(t*.09+float(i)))/12.;
        for(int k=2;k<=4;k++){
            if(uQuality<.5&&(i>=8||k>=4))continue;
            float aj=6.2831853*(float(i+k)+.08*sin(t*.09+float(i+k)))/12.;
            float d=hlGeoDistance(q,ai,aj);
            float line=1.-smoothstep(.0015+aa,.0050+aa,d);
            float pulse=.78+.22*sin(t*.52+ai*2.2+float(k)*.7);
            vec3 c=mix(vec3(.035,.34,.49),vec3(.78,.42,.17),.5+.5*sin(ai*2.0+float(k)));
            web=max(web,line*pulse);webColor+=c*line*pulse*.11;
        }
    }
    float metricR=log((1.+min(r,.994))/(1.-min(r,.994)));
    float rings=1.-smoothstep(.012,.043,abs(sin(metricR*5.8)));
    rings*=.17+.15*sat(r);
    float spokes=1.-smoothstep(.012,.048,abs(sin(a*8.)));
    spokes*=.18*(1.-smoothstep(.70,.99,r));
    vec3 diskCol=vec3(.006,.018,.034)+vec3(.012,.058,.078)*rings+vec3(.010,.044,.064)*spokes;
    diskCol+=webColor+web*vec3(.075,.24,.32);
    float centerGlow=exp(-dot(q,q)*5.5);
    float roseRadius=.17+.045*cos(8.*a-t*.12);
    float rosette=exp(-abs(r-roseRadius)*135.);
    float innerStar=1.-smoothstep(.015,.055,abs(sin(a*8.)));
    float innerRing=exp(-abs(r-.285)*95.);
    diskCol+=centerGlow*vec3(.035,.075,.10);
    diskCol+=rosette*vec3(.18,.48,.55)*.46+innerRing*vec3(.08,.23,.29)*.32;
    diskCol+=innerStar*(1.-smoothstep(.34,.48,r))*vec3(.045,.13,.17)*.42;
    float rim=exp(-abs(r-1.)*180.);
    float outer=exp(-abs(r-.966)*72.);
    diskCol+=rim*vec3(.95,.53,.23)*.72+outer*vec3(.06,.30,.41)*.24;
    float turn=fract(a/6.2831853+.5);
    float tickPos=fract(turn*48.);
    float tickDist=min(tickPos,1.-tickPos);
    float tickIndex=mod(floor(turn*48.),4.);
    float tickLen=tickIndex<.5?.055:.022;
    float ticks=(1.-smoothstep(.045,.13,tickDist))*(1.-smoothstep(tickLen,tickLen+.012,abs(r-.93)));
    diskCol+=ticks*vec3(.43,.32,.20)*.58;
    float glint=exp(-pow(atan(sin(a-t*.12),cos(a-t*.12))/.055,2.))*exp(-abs(r-.90)*70.);
    diskCol+=glint*vec3(.78,.58,.31)*.55;
    col=mix(col,diskCol,disk);
    col+=vec3(.025,.10,.15)*exp(-abs(r-1.04)*18.)*(1.-disk);
    col+=(fb(p*54.)-.5)*.008;
    color=vec4(tone(col),1.);
}