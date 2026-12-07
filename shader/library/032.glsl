// Gravity Lens 032: bounded screen-space gravitational lens approximation.
float glSq(float v){return v*v;}
vec3 glStars(vec2 p){
    vec2 cell=floor(p), f=fract(p)-.5;
    float k=h2(cell), j=h2(cell+19.);
    f-=.58*(vec2(j,h2(cell+57.))-.5);
    float width=.025+.065*j;
    float aa=max(length(fwidth(p))*.42,.008);
    float v=exp(-dot(f,f)/max(width*width+aa*aa,1e-5))*width*width/(width*width+aa*aa);
    return step(.975,k)*v*mix(vec3(.48,.69,1.),vec3(1.,.73,.42),j)*(.6+1.8*j*j);
}
void mainImage(out vec4 color,in vec2 px){
    float t=uTime;
    // Keep the disk inside the short viewport axis and make inclination breathe slowly.
    float framing=mix(1.17,1.,smoothstep(.85,1.5,uResolution.x/max(1.,uResolution.y)));
    vec2 p=rot(.15+.035*sin(t*.11))*uvp(px)*framing;
    float r=length(p),aa=2.*framing/max(1.,min(uResolution.x,uResolution.y));
    float shadow=.31;float rr=max(dot(p,p),.045);
    // Thin-lens equation, with a regularized central domain hidden by the shadow.
    vec2 q=p*(1.-.145/rr);
    q=rot(.018*t)*q;
    vec3 c=glStars(q*35.)+glStars(q*68.+17.)*.48;
    c+=vec3(.0008,.0014,.0032)*(1.+1.4*noise2(q*4.));
    float mask=smoothstep(shadow-aa,shadow+aa,r);c*=mask;
    float inclination=.22+.025*sin(t*.14);
    vec2 plane=vec2(p.x,p.y/inclination);
    float dr=length(plane);float a=atan(plane.y,plane.x+1e-6);
    float ann=smoothstep(.36,.43,dr)*(1.-smoothstep(.88,1.12,dr));
    // Differential rotation, with texture carried by the disk flow.
    float orbit=t*.38/pow(max(dr,.35),1.5);
    vec2 flow=vec2(cos(a-orbit),sin(a-orbit));
    float turbulence=noise2(flow*4.+vec2(dr*11.,dr*3.));
    if(uQuality>.5) turbulence=.72*turbulence+.28*noise2(flow*9.+vec2(dr*25.,dr*6.));
    float filaments=.5+.5*sin(86.*dr+7.*turbulence+3.*sin(a-orbit));
    float fine=.5+.5*sin(174.*dr+12.*turbulence)*exp(-glSq(174.*fwidth(dr)*.42));
    float tex=.24+.46*turbulence+.25*filaments+.09*fine;
    float heat=exp(-2.6*max(0.,dr-.38));
    float speed=.38*sqrt(.42/max(dr,.36));
    float doppler=1./(1.-speed*cos(a));
    float boost=doppler*doppler*doppler;
    vec3 disk=ann*heat*tex*boost*mix(vec3(1.6,.22,.012),vec3(3.9,1.75,.54),heat);
    float dust=exp(-glSq((dr-.77)/.12))*(.25+.75*turbulence);
    disk+=ann*dust*vec3(.22,.035,.008);
    // Project the near disk in front and the receding disk behind the shadow.
    float nearSide=1.-smoothstep(-aa,aa,p.y);
    c+=disk*mix(mask,1.,nearSide);
    float arcR=.35+.10*max(0.,p.y/max(r,.001));
    float arc=exp(-glSq((r-arcR)/.029))*smoothstep(-.025,.09,p.y);
    float theta=atan(p.y,p.x+1e-6);
    float arcTex=.55+.45*noise2(vec2(cos(theta-t*.15),sin(theta-t*.15))*9.+r*34.);
    c+=arc*vec3(2.1,.58,.09)*arcTex*(.60+.60*max(0.,p.x/max(r,.001)));
    // Thin secondary image close to the critical curve, attenuated behind the foreground disk.
    float secondary=exp(-glSq((r-.345)/max(.004,aa)))*smoothstep(.02,.13,p.y);
    c+=secondary*vec3(.50,.19,.047);
    c+=exp(-glSq((r-.326)/max(.006,aa)))*vec3(2.2,.85,.24)*(1.-.98*nearSide*ann)*(.60+.40*smoothstep(-.9,.85,p.x/max(r,.001)));
    c+=exp(-abs(r-.35)*22.)*mask*vec3(.035,.009,.002);
    c*=1.-.17*smoothstep(.8,2.2,length(uvp(px)));
    color=vec4(tone(c),1.);
}
