// Rotary Commutator Canon: deterministic 96 BPM contact sequencing.
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float aa=2./min(uResolution.x,uResolution.y);float r=length(p),a=atan(p.y,p.x);float tick=uTime*uBpm/60.;float theta=tick*PI/12.;
 vec3 c=vec3(.025,.032,.038)+.04*exp(-r*r); c+=vec3(.025,.03,.033)*(.5+.5*cos(r*340.))*exp(-r*r*2.);float rim=1.-smoothstep(aa,2.*aa,abs(r-.83)-.035);c=mix(c,vec3(.72,.48,.20)*(.55+.45*cos(a+.65)),rim);
 float phase=fract((a-theta)/(2.*PI)*12.);float ring=max(abs(r-.58)-.16,abs(phase-.5)*.18-.075);float mask=1.-smoothstep(-aa,aa,ring);float shine=.35+.65*pow(.5+.5*cos(a+1.),3.);c=mix(c,vec3(.95,.46,.17)*shine*(.76+.24*sin(phase*PI)),mask);
 float band=1.-smoothstep(-aa,aa,abs(r-.35)-.035);c=mix(c,vec3(.22,.29,.31),band);
 for(int i=0;i<4;i++){float ang=float(i)*PI*.5+.4+float(i)*.095;vec2 q=rot(-ang)*p;float contact=max(abs(q.y)-.045,abs(q.x-.73)-.14);float cover=1.-smoothstep(-aa,aa,contact);float ph=fract((ang-theta)/(2.*PI)*12.);float on=pow(max(0.,sin(PI*ph)),9.);c=mix(c,mix(vec3(.21,.27,.26),vec3(.97,.74,.29),on),cover);c+=vec3(.8,.43,.13)*on*.22*exp(-abs(contact)*24.);}
 float groove=1.-smoothstep(aa,2.*aa,abs(r-.925)-.006); c=mix(c,vec3(.29,.35,.36),groove); float marks=1.-smoothstep(.07,.17,abs(fract(a/6.283185*48.)-.5));c+=vec3(.38,.40,.37)*marks*(1.-smoothstep(.012,.023,abs(r-.94))); float inner=1.-smoothstep(aa,2.*aa,abs(r-.27)-.008); c=mix(c,vec3(.39,.42,.39),inner); float screw=length(vec2(r-.88,abs(fract(a/6.283185*8.)-.5)*.69)); c=mix(c,vec3(.62,.61,.48),1.-smoothstep(.014,.019,screw)); float spindle=1.-smoothstep(.12-aa,.12+aa,r);c=mix(c,vec3(.47,.48,.46)*(.45+.55*pow(.5+.5*cos(a-theta),6.)),spindle);
 color=vec4(c,1.);
}
