// Original stylized glass pendants, illuminated by three deterministic beat subdivisions.
float pendantMask(float d,float a){return 1.-smoothstep(-a,a,d);}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float aa=2./min(uResolution.x,uResolution.y),beatTime=uTime*uBpm/60.;
 vec3 c=mix(vec3(.014,.019,.044),vec3(.07,.075,.14),exp(-dot(p,p)*.8));
 for(int i=0;i<5;i++){float k=float(i),x=(k-2.)*.39,phase=fract(beatTime*(1.+.25*mod(k,3.))+k*.18),pulse=exp(-5.*phase)*smoothstep(0.,.08,phase);
 vec2 q=p-vec2(x,.15-.15*abs(k-2.)+.07*sin(phase*6.283));float len=.35+.06*cos(k*2.);float d=length(vec2(q.x*1.4,q.y))-len*.52;
 vec3 tint=mix(vec3(.13,.63,.80),vec3(1.,.39,.12),k*.25);c+=tint*.15*exp(-dot(q,q)*7.)*(.2+pulse);
 float castGlow=exp(-dot(vec2(q.x*2.8,q.y+.4),vec2(q.x*2.8,q.y+.4))*5.);c+=tint*.025*castGlow;float line=pendantMask(abs(q.x)-.004,aa)*step(len*.45,q.y);c=mix(c,vec3(.53,.44,.31),line*.80);
 float body=pendantMask(d,aa);float rim=exp(-abs(d)*70.);float cap=pendantMask(max(abs(q.x)-.043,abs(q.y-len*.52)-.025),aa);c=mix(c,vec3(.66,.52,.28),cap);float light=exp(-pow(abs((q.x+.07)*14.),2.))*.55+exp(-pow(abs((q.y-.08)*15.),2.))*.28;
 c=mix(c,c*.45+tint*(.28+.62*pulse+.30*light),body);c+=tint*rim*(.38+.55*pulse);c+=tint*.32*body*light;float facets=.5+.5*cos(atan(q.y,q.x+1e-6)*8.);c+=body*tint*.09*facets;float glint=exp(-pow(abs((q.x+.07)*75.),2.))*exp(-pow(abs((q.y-.045)*13.),2.));c+=body*glint*vec3(.50,.65,.72);
 } color=vec4(clamp(c,0.,1.),1.);
}
