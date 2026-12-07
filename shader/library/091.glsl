// Rose window: animated transmitted light behind leaded radial tracery.
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel),q=rot(.035*uTime)*p;float r=length(q),a=atan(q.y,q.x+.000001),aa=2./min(uResolution.x,uResolution.y);
 float sector=PI/6.,f=mod(a+sector*.5,sector)-sector*.5;
 vec2 z=vec2(cos(f),sin(f))*r;
 float petal=abs(length(z-vec2(.48,0.))-.24),rib=abs(z.y),ring=min(abs(r-.30),min(abs(r-.72),abs(r-.87)));
 float inner=abs(length(z-vec2(.24,0.))-.12);
 float leaf=abs(length(z-vec2(.63,.13))-.13);
 float lead=min(ring,min(min(petal,inner),min(leaf,rib*step(.30,r)+step(r,.30))));
 float cell=floor((a+PI)/sector),n=h2(vec2(cell,floor(r*5.)));
 vec3 glass=mix(vec3(.05,.24,.45),vec3(.84,.19,.10),smoothstep(.1,.8,n));
 glass=mix(glass,vec3(.96,.64,.19),1.-smoothstep(.06,.20,abs(r-.79)));
 float light=.65+.35*sin(a*3.+uTime*.5+r*8.);glass*=light*(.86+.32*fb(q*28.));
 glass+=vec3(.13,.06,.02)*pow(sat(1.-abs(r-.5)),4.);
 float texture=fb(q*mix(20.,35.,uQuality));glass*=.86+.25*texture;
 vec3 c=vec3(.035,.023,.042)+vec3(.16,.055,.025)*exp(-abs(r-.87)*12.);
 vec3 inside=mix(vec3(.034,.023,.028),glass,smoothstep(.009,.009+aa,lead));
 inside+=vec3(.22,.13,.05)*exp(-abs(lead-.015)*90.)*.32;
 c=mix(c,inside,1.-smoothstep(.87,.87+aa,r));color=vec4(clamp(c,0.,1.),1.);
}
