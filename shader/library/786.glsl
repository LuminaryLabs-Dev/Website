// Vernier Meridian — two concentric scales of 60 and 59 divisions.
float vmRing(float r,float a,float b,float aa){return smoothstep(a-aa,a+aa,r)*(1.-smoothstep(b-aa,b+aa,r));}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float r=length(p),a=atan(p.y,p.x+1e-7),aa=2./min(uResolution.x,uResolution.y),ang=.42*sin(uTime*.35);
 vec3 c=mix(vec3(.018,.028,.038),vec3(.065,.094,.11),exp(-r*r*1.4));
 c*=1.-.35*exp(-pow(abs((r-.85)/.09),2.));
 float outer=vmRing(r,.65,.83,aa),inner=vmRing(r,.49,.64,aa);float grain=noise2(p*160.);
 vec3 brass=mix(vec3(.26,.13,.045),vec3(.79,.53,.22),.5+.5*cos(a+.8));c=mix(c,brass*(.92+.10*grain+.045*sin(r*190.)*(1.-smoothstep(.6,2.,fwidth(r*190.)))),outer);c=mix(c,vec3(.12,.22,.24)*(.8+.2*cos(a)),inner);
 float t0=abs(sin(30.*a)),t1=abs(sin(29.5*(a-ang)));float major=step(.90,cos(6.*a));
 float m0=(1.-smoothstep(.025,.025+aa*45.,t0))*vmRing(r,mix(.75,.69,major),.815,aa);
 float align=pow(.5+.5*cos(a+59.*ang),20.);
 float m1=(1.-smoothstep(.028,.028+aa*38.,t1))*vmRing(r,.505,.59,aa);
 c=mix(c,vec3(.035,.024,.012),m0);c=mix(c,mix(vec3(.90,.78,.51),vec3(.95,.38,.14),align),m1);
 float bezel=vmRing(r,.842,.87,aa);c=mix(c,brass*(.6+.4*cos(a+1.)),bezel);
 float rim=vmRing(r,.831,.841,aa)+vmRing(r,.641,.649,aa)+vmRing(r,.479,.489,aa);c+=rim*vec3(.54,.33,.12);
 float needle=1.-smoothstep(.006,.006+aa,seg(p,vec2(0),.47*vec2(cos(ang),sin(ang))));c=mix(c,vec3(.96,.28,.12),needle);c=mix(c,vec3(.73,.48,.22),1.-smoothstep(.045,.045+aa,r));
 float sub=vmRing(r,.31,.32,aa)+vmRing(r,.40,.402,aa);c+=sub*vec3(.13,.19,.18);
 float tick=(1.-smoothstep(.022,.022+aa*30.,abs(sin(12.*a))))*vmRing(r,.32,.36,aa);c+=tick*vec3(.24,.31,.28);
 float g=(1.-smoothstep(.001,.001+aa,min(abs(p.x),abs(p.y))))*step(r,.46);c+=g*.08;float screw=0.;for(int i=0;i<4;i++){float a2=PI*.25+PI*.5*float(i);vec2 d=p-.855*vec2(cos(a2),sin(a2));screw=max(screw,1.-smoothstep(.010,.010+aa,length(d)));}c=mix(c,vec3(.12,.085,.04),screw);
 color=vec4(clamp(c,0.,1.),1.);
}
