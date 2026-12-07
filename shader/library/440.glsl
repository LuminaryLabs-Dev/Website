// Snowmelt: a 24-second illustrated phase transition, not a physical simulation.
float snowDist(vec2 p){float a=atan(p.y,p.x+1e-7),r=length(p);a=mod(a+PI/6.,PI/3.)-PI/6.;vec2 q=r*vec2(cos(a),sin(a));float d=seg(q,vec2(0),vec2(.7,0));for(int i=1;i<=4;i++){float x=float(i)*.14;float l=.21-.024*float(i);d=min(d,seg(q,vec2(x,0),vec2(x+l*.5,l*.866)));d=min(d,seg(q,vec2(x,0),vec2(x+l*.5,-l*.866)));}return d;}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float t=fract(uTime/uDuration);float m=smoothstep(.14,.59,t)*(1.-smoothstep(.79,1.,t));float cyc=6.283185*t;
 vec3 c=mix(vec3(.023,.047,.062),vec3(.11,.22,.26),exp(-dot(p,p)*1.25));c+=.035*(fb(p*11.)-.5)+.016*(noise2(pixel*.85)-.5);
 float r=length(p*vec2(1.,1.5));float pool=(1.-smoothstep(.64,.69,r))*m;
 vec3 water=mix(vec3(.05,.20,.25),vec3(.19,.46,.49),fb(p*7.+vec2(cos(cyc),sin(cyc))*.15));
 float ripple=pow(max(0.,cos(44.*r-6.*cyc)),15.);water+=vec3(.13,.29,.26)*ripple*.55;
 c=mix(c,water,pool);c+=vec3(.30,.52,.55)*exp(-abs(r-.665)*130.)*m*.65;
 vec2 q=rot(.035*sin(cyc))*p/(1.-.62*m);float d=snowDist(q);float aa=2./min(uResolution.x,uResolution.y);float thickness=.012+.005*(1.-m);float ice=1.-smoothstep(thickness,thickness+aa,d);
 float core=1.-smoothstep(.002,.007+aa,d);float a=atan(q.y,q.x+1e-7);float fac=.55+.45*cos(6.*a+12.*length(q));vec3 crystal=mix(vec3(.34,.67,.84),vec3(.93,.99,1.),fac);
 c+=vec3(.12,.27,.37)*exp(-d*35.)*(1.-m);c=mix(c,crystal,ice*(1.-m));c=mix(c,vec3(.93,.99,1.),core*(1.-m)*.65);
 for(int i=0;i<6;i++){float a1=float(i)*PI/3.;vec2 center=vec2(cos(a1),sin(a1))*(.72-.19*m);float rd=length(p-center);float droplet=(1.-smoothstep(.025,.035,rd))*sin(PI*m);c=mix(c,vec3(.22,.51,.56)+.5*exp(-length(p-center-vec2(-.009,.012))*100.),droplet);}
 color=vec4(clamp(c,0.,1.),1.);
}
