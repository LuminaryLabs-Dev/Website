// Original Luminary gallery concept: a looping bathysphere descent.
float bdMask(float d,float a){return 1.-smoothstep(-a,a,d);}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float a=2./min(uResolution.x,uResolution.y);float phase=fract(uTime/max(uDuration,1.));float depth=.5-.5*cos(phase*2.*PI);float drift=.04*sin(phase*2.*PI);
 vec3 c=mix(vec3(.055,.31,.37),vec3(.009,.025,.075),depth);c*=.65+.35*exp(-dot(p,p)*.7);
 for(int i=0;i<4;i++){float k=float(i);vec2 q=p*(5.+k*3.)+vec2(k*3.2,depth*(5.+k*4.));vec2 f=fract(q)-.5;float r=h2(floor(q));c+=vec3(.11,.32,.37)*exp(-dot(f,f)*90.)*step(.85,r)*(.8-.12*k);}
 float beam=exp(-pow(abs((p.x-.1-.23*p.y)*3.),2.))*smoothstep(-1.,.8,p.y);c+=vec3(.12,.23,.18)*beam*(1.-depth);
 float seabed=-.80+.08*sin(p.x*3.1)+.06*noise2(vec2(p.x*6.,2.)); c=mix(c,vec3(.025,.052,.064),depth*(1.-smoothstep(seabed-.04,seabed+.02,p.y))); vec2 q=(p-vec2(drift,.04))*.76;float r=length(q);float tether=bdMask(abs(q.x)-.012,a)*smoothstep(.34,.40,q.y);c=mix(c,vec3(.19,.24,.25),tether);
 float hull=bdMask(length(q/vec2(1.25,1.0))-.39,a); c=mix(c,vec3(.10,.14,.16)*(.75+.25*smoothstep(-.4,.4,q.y)),hull); float side=bdMask(length(vec2(abs(q.x)-.43,q.y+.05))-.065,a); c=mix(c,vec3(.33,.26,.16),side); vec3 metal=vec3(.34,.29,.18)*(.75+.45*q.y)+vec3(.14,.13,.07)*exp(-pow(abs((q.x+.18)*7.),2.));c=mix(c,metal,bdMask(r-.38,a));
 c=mix(c,vec3(.012,.028,.043),bdMask(r-.29,a));c=mix(c,mix(vec3(.017,.065,.085),vec3(.18,.48,.51),smoothstep(-.24,.20,q.y)),bdMask(r-.245,a));
 c+=vec3(.16,.33,.35)*exp(-pow(abs((q.y-.095+.36*q.x)*20.),2.))*bdMask(r-.22,a); c+=vec3(.28,.46,.42)*exp(-pow(abs((r-.229)*60.),2.))*smoothstep(-.1,.2,q.y);
 float bolts=bdMask(abs(r-.33)-.012,a)*step(.90,cos(atan(q.y,q.x+float(r<.001)*.001)*12.));c=mix(c,vec3(.69,.54,.29),bolts);
 vec2 lamp=q-vec2(0.,-.39);c+=vec3(.35,.24,.08)*exp(-dot(lamp,lamp)*120.);c+=vec3(.34,.24,.09)*exp(-pow(abs((p.x-drift)/( .12+.32*max(0.,-p.y-.38))),2.))*smoothstep(-1.,-.5,p.y)*(1.-smoothstep(-.43,-.38,q.y))*depth;
 color=vec4(clamp(c,0.,1.),1.);
}
