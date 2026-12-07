float ciLine(float d,float w){return 1.-smoothstep(w,w+1.8/min(uResolution.x,uResolution.y),abs(d));}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float t=uTime*.32;float grain=noise2(pixel*.7);vec3 c=vec3(.89,.86,.76)-.025*grain-.06*sat(length(p)*.5);
 vec2 g=abs(fract(p*8.+.5)-.5)/8.;c=mix(c,vec3(.69,.71,.65),ciLine(min(g.x,g.y),.0004)*.45);
 vec2 q=p+vec2(.42,0.);float angle=.13*sin(t);q=rot(angle)*q;
 float a=.27;float axis=ciLine(q.y,.0014)*step(abs(q.x-.32),.84);c=mix(c,vec3(.35,.40,.37),axis*.6);
 c=mix(c,vec3(.39,.51,.49),ciLine(length(q-vec2(a,0.))-a,.0017)*.7);c=mix(c,vec3(.56,.37,.22),ciLine(q.x-2.*a,.0018)*step(abs(q.y),.85)*.8);
 for(int j=0;j<5;j++){float k=float(j);float b=.17+.05*k;float f=q.y*q.y*(2.*b-q.x)-q.x*q.x*q.x;vec2 n=vec2(-q.y*q.y-3.*q.x*q.x,2.*q.y*(2.*b-q.x));float d=f/max(length(n),.003);float m=ciLine(d,.003)*smoothstep(.006,.038,q.x)*(1.-smoothstep(.78,.94,abs(q.y)));vec3 ink=mix(vec3(.08,.28,.34),vec3(.63,.21,.12),k/4.);c=mix(c,ink,m);}
 float theta=1.03*sin(t);float v=tan(theta);vec2 end=vec2(2.*a*v*v/(1.+v*v),2.*a*v*v*v/(1.+v*v));float ray=ciLine(seg(q,vec2(0),end),.0016);c=mix(c,vec3(.47,.44,.32),ray*.8);c=mix(c,vec3(.75,.22,.09),1.-smoothstep(.018,.025,length(q-end)));c=mix(c,vec3(.18,.27,.29),1.-smoothstep(.009,.017,length(q)));color=vec4(c,1.);
}
