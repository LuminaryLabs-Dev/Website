// Skyrmion Atlas — pass 3: varied hexagonal Bloch textures, spiral isocontours and directional spin glyphs.
void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=uvp(pixel);float t=uTime;
    float row=floor((p.y+1.02)/.68);
    float shift=mod(row,2.)*.36-.18;
    float column=floor((p.x+1.80-shift)/.72);
    vec2 center=vec2((column+.5)*.72+shift-1.80,(row+.5)*.68-1.02);
    vec2 local=p-center;float r=length(local);float angle=atan(local.y,local.x+1e-7);
    float hero=step(.5,1.-abs(column-2.)) * step(.5,1.-abs(row-1.));
    float radius=mix(.27,.34,hero);
    float theta=3.14159265*(1.-smoothstep(0.,radius,r));
    float helicity=angle+1.5707963+.22*sin(t*.26+column*.7+row*.9)+hero*.24;
    vec3 spin=vec3(sin(theta)*cos(helicity),sin(theta)*sin(helicity),cos(theta));
    float hue=fract(atan(spin.y,spin.x)/(2.*PI)+.5);
    vec3 chroma=pal(hue*.84+.035);
    float polarity=.5+.5*spin.z;
    vec3 col=vec3(.003,.008,.019)+vec3(.012,.026,.041)*exp(-dot(p,p)*.8);
    float inCore=1.-smoothstep(radius*.97,radius*1.05,r);
    float ring=exp(-abs(r-radius*.69)*105.);
    float innerRing=exp(-abs(r-radius*.30)*130.);
    float radialContour=1.-smoothstep(.012,.044,abs(sin(theta*6.2)));
    float spiralContour=1.-smoothstep(.025,.075,abs(sin(angle*4.+log(max(r,.012))*4.2+t*.07)));
    float texture=(fb(local*31.+center*5.)-.5)*.035;
    vec3 domain=mix(vec3(.003,.013,.027),chroma,.18+.78*polarity);
    domain*=.82+.18*fb(local*7.5+vec2(t*.06,0.));
    domain+=texture;
    domain+=ring*vec3(.18,.43,.54)*.48+innerRing*vec3(.42,.58,.62)*.19;
    domain+=radialContour*inCore*vec3(.07,.19,.25)*.16;
    domain+=spiralContour*inCore*vec3(.08,.22,.28)*.18;
    domain+=exp(-r*43.)*vec3(1.,.51,.18)*(.70+.20*hero);
    float boundary=1.-smoothstep(.001,.006,abs(r-radius));
    domain+=boundary*vec3(.50,.78,.84)*.28;
    float arrows=0.;
    if(r<radius*.91){
        for(int i=0;i<6;i++){
            float a=6.2831853*float(i)/6.+.12*sin(t*.3+row+column);
            vec2 start=vec2(cos(a),sin(a))*radius*.56;
            vec2 dir=normalize(vec2(-sin(a),cos(a)));
            vec2 tip=start+dir*.038;
            float shaft=seg(local,start,tip);
            float headA=seg(local,tip,tip-dir*.013+vec2(-dir.y,dir.x)*.009);
            float headB=seg(local,tip,tip-dir*.013-vec2(-dir.y,dir.x)*.009);
            arrows=max(arrows,1.-smoothstep(.0022,.0050,min(shaft,min(headA,headB))));
        }
    }
    domain+=arrows*vec3(.72,.91,.94)*.64;
    col=mix(col,domain,inCore);
    float lattice=1.-smoothstep(.002,.006,min(abs(fract(p.x*1.38)-.5),abs(fract(p.y*1.48)-.5)));
    col+=lattice*vec3(.012,.033,.047)*.12;
    float frame=max(1.-smoothstep(.004,.012,abs(abs(p.x)-1.68)),1.-smoothstep(.004,.012,abs(abs(p.y)-.88)));
    col+=frame*vec3(.17,.32,.37)*.38;
    float sweep=exp(-pow(p.y-(.48*sin(t*.22+p.x*.62)),2.)*150.)*.065;
    col+=sweep*vec3(.12,.32,.42);
    color=vec4(tone(col),1.);
}