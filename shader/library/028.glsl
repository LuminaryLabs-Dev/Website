float sdRoundBoxFold(vec3 p,vec3 b,float r){vec3 q=abs(p)-b;return length(max(q,0.))+min(max(q.x,max(q.y,q.z)),0.)-r;}
float sdOctaFold(vec3 p,float s){p=abs(p);return (p.x+p.y+p.z-s)*.57735027;}
vec3 foldPoint(vec3 p,out float scale,out float seamTrap,out float layer){
    scale=1.;seamTrap=10.;layer=0.;
    p.xz=rot(uTime*.047)*p.xz;
    for(int i=0;i<4;i++){
        p=abs(p);
        if(p.x<p.y)p.xy=p.yx;
        if(p.x<p.z)p.xz=p.zx;
        if(p.y<p.z)p.yz=p.zy;
        p.xy=rot(.16)*p.xy;
        p=p*1.66-vec3(.76,.57,.43);
        scale*=1.66;
        layer+=1.;
        seamTrap=min(seamTrap,min(min(abs(p.x),abs(p.y)),abs(p.z)));
    }
    return p;
}
float scene(vec3 p){
    float scale,trap,layer;vec3 f=foldPoint(p,scale,trap,layer);
    float outer=sdRoundBoxFold(f,vec3(.47),.065);
    float inner=sdRoundBoxFold(f,vec3(.265),.042);
    float octa=sdOctaFold(f,1.05);
    float shell=max(max(outer,octa),-inner);
    float tunnelZ=sdRoundBoxFold(f,vec3(.12,.12,.62),.025);
    float tunnelX=sdRoundBoxFold(f,vec3(.62,.12,.12),.025);
    shell=max(shell,-min(tunnelZ,tunnelX));
    return shell/scale;
}
vec3 surfaceColor(vec3 p,vec3 n,vec3 v){
    float scale,trap,layer;vec3 f=foldPoint(p,scale,trap,layer);
    float radial=length(p);
    float band=.5+.5*cos(10.5*log(1.+radial*2.7)+f.y*2.4+uTime*.10);
    float facet=.5+.5*cos(7.*f.x-5.*f.y+6.*f.z);
    vec3 obsidian=vec3(.009,.015,.04);
    vec3 ultramarine=vec3(.025,.065,.20);
    vec3 cyan=vec3(.055,.31,.43);
    vec3 brass=vec3(.35,.17,.055);
    vec3 base=mix(obsidian,ultramarine,smoothstep(.12,.86,band));
    base=mix(base,cyan,smoothstep(.55,.96,facet)*.42);
    base=mix(base,brass,pow(sat(1.-band),8.)*.20);
    float seam=1.-smoothstep(.008,.06,trap);
    float rim=pow(1.-sat(dot(n,v)),4.);
    vec3 c=studio(base,.74,.20,n,v);
    c+=seam*vec3(.025,.34,.70)*.58;
    c+=rim*vec3(.09,.24,.62)*.78;
    return c;
}
void mainImage(out vec4 color,in vec2 px){
    float a=uTime*.043;
    vec3 ro=vec3(3.25*cos(a),1.55+.08*sin(uTime*.08),3.25*sin(a));
    vec3 rd=camera(ro,vec3(0.,.02,0.),uvp(px),2.15);
    vec3 bg=vec3(.0025,.005,.016)+sky(rd)*.085;
    color=vec4(tone(traceScene(ro,rd,bg)),1.);
}
