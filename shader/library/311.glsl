// Paper Crane Passage — a staged, stylized origami transformation.
float crTri(vec2 p,vec2 a,vec2 b,vec2 c){float area=(b.x-a.x)*(c.y-a.y)-(b.y-a.y)*(c.x-a.x);if(abs(area)<.00001)return -1.;float s=sign(area);vec2 ab=b-a,bc=c-b,ca=a-c;return min(min(s*(ab.x*(p.y-a.y)-ab.y*(p.x-a.x))/max(length(ab),.001),s*(bc.x*(p.y-b.y)-bc.y*(p.x-b.x))/max(length(bc),.001)),s*(ca.x*(p.y-c.y)-ca.y*(p.x-c.x))/max(length(ca),.001));}
void crPaint(inout vec3 c,vec2 p,vec2 a,vec2 b,vec2 d,vec3 ink,float aa){c=mix(c,ink,smoothstep(-aa,aa,crTri(p,a,b,d)));}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float ph=fract(uTime/max(1.,uDuration));float f=smoothstep(.08,.4,ph);float rise=smoothstep(.42,.82,ph);float fade=1.-smoothstep(.83,.99,ph);float aa=2./min(uResolution.x,uResolution.y);
 vec3 c=mix(vec3(.055,.10,.15),vec3(.52,.30,.21),smoothstep(-.8,.8,p.y));c+=.019*noise2(pixel*.3);for(int i=0;i<3;i++){float j=float(i);float ridge=-.55+j*.10+.07*sin(p.x*(2.+j)+j*4.)+.03*sin(p.x*7.+j);c=mix(c,vec3(.08,.14,.19)*(.55+j*.18),1.-smoothstep(ridge-aa,ridge+aa,p.y));}float sun=1.-smoothstep(.18,.19,length(p-vec2(.49,.45)));c=mix(c,vec3(.9,.65,.37),sun*.65);
 float water=1.-smoothstep(-.45,-.42,p.y);float glint=exp(-abs(p.x-.49)*5.)*pow(.5+.5*sin(p.y*76.+2.*sin(p.x*12.)-6.*PI*ph),5.);c=mix(c,vec3(.08,.16,.21)+vec3(.33,.19,.08)*glint,water*.8);vec2 q=p-vec2(.10*rise,rise*.44-.05);float flap=sin(32.*PI*ph)*.14*rise;
 vec2 a=vec2(-.77,.32+flap),b=vec2(0,.03),d=vec2(.70,.34-flap),e=vec2(.09,-.18);vec3 paper=vec3(.95,.78,.58);vec3 orig=c;float sq=1.-smoothstep(.44,.44+aa,max(abs(q.x),abs(q.y)));float crease=1.-smoothstep(.002,.002+aa,abs(abs(q.x)-abs(q.y)));vec3 square=mix(c,paper*(1.-.16*crease),sq);
 crPaint(orig,q,mix(vec2(-.44,.44),a,f),b,mix(vec2(-.44,-.44),e,f),paper*.8,aa);
 crPaint(orig,q,b,mix(vec2(.45,.45),d,f),mix(vec2(.45,-.45),e,f),paper,aa);
 crPaint(orig,q,b,e,vec2(-.16,-.10),paper*.65,aa);
 crPaint(orig,q,vec2(-.10,0),mix(vec2(-.10,.1),vec2(-.38,.31),f),mix(vec2(-.1,.1),vec2(-.28,.39),f),paper*.92,aa);crPaint(orig,q,vec2(-.28*f,.39*f),vec2(-.52*f,.34*f),vec2(-.38*f,.31*f),paper*.86,aa);
 crPaint(orig,q,vec2(.02,-.04),vec2(.45*f,-.02),vec2(.16*f,.15),paper*.72,aa);crPaint(orig,q,b,a,mix(b,vec2(-.29,.02),f),paper*.94,aa);crPaint(orig,q,b,d,mix(b,vec2(.34,.03),f),paper*.87,aa);
 vec3 formed=mix(square,orig,smoothstep(.08,.27,ph));vec2 reset=p+vec2(0,.05);float resetSq=1.-smoothstep(.44,.44+aa,max(abs(reset.x),abs(reset.y)));vec3 resetPaper=mix(c,paper*(1.-.16*(1.-smoothstep(.002,.002+aa,abs(abs(reset.x)-abs(reset.y))))),resetSq);c=mix(resetPaper,formed,fade);color=vec4(clamp(c,0.,1.),1.);
}
