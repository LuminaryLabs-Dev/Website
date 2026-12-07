// Parchment palimpsest: two layers of imaginary handwriting with raking illumination.
float glyph(vec2 p,float seed){float d=seg(p,vec2(-.3,-.3),vec2(-.19,.34));d=min(d,seg(p,vec2(-.19,.34),vec2(.12,-.1+.28*seed)));d=min(d,seg(p,vec2(.12,-.1+.28*seed),vec2(.35,.22)));if(seed>.45)d=min(d,seg(p,vec2(-.23,.08),vec2(.30,.08)));if(seed>.75)d=min(d,length(p-vec2(.32,-.19))-.045);if(seed<.24)d=min(d,seg(p,vec2(.12,-.1+.28*seed),vec2(.18,-.35)));return d;}
float script(vec2 p){vec2 z=p*vec2(11.,10.);vec2 id=floor(z),q=fract(z)-.5;float seed=h2(id);q.x+=.20*q.y+.10*sin(id.y*8.+id.x);q.y+=.07*sin(id.x*4.);float d=glyph(q,seed);return (1.-smoothstep(.035,.066,d))*step(.20,seed)*step(abs(q.y),.40);}
void mainImage(out vec4 color,in vec2 px){
 vec2 p=uvp(px),q=p;float edge=max(abs(q.x)-.72,abs(q.y)-.90)+.014*(noise2(q*39.)-.5);float page=1.-smoothstep(0.,.012,edge);float grain=fb(q*6.)*.25+noise2(q*180.)*.07;vec3 c=vec3(.065,.045,.035),paper=vec3(.67,.53,.32)+grain;
 float old=script(rot(.29)*q+vec2(.04,.012))*step(abs(q.x),.59)*step(abs(q.y),.73),newer=script(q+vec2(.015,.03))*step(abs(q.x),.59)*step(abs(q.y),.73);paper=mix(paper,vec3(.39,.21,.13),old*(.16+.31*exp(-pow(abs(q.x-.45*sin(uTime*.22))*3.,2.))));paper=mix(paper,vec3(.18,.09,.045),newer*.83);
 float rubric=exp(-abs(q.y-.80)*180.)*step(abs(q.x),.56)+exp(-abs(q.x+.63)*180.)*step(abs(q.y),.76);paper=mix(paper,vec3(.44,.12,.065),rubric*.58);float stains=pow(fb(q*4.+7.),3.)*.36;paper*=1.-stains;float crease=exp(-abs(q.x+.04*sin(q.y*4.))*100.);paper-=crease*.055;float light=.70+.35*exp(-pow(abs(q.x-.45*sin(uTime*.22))*1.8,2.));paper*=light;paper*=.83+.17*smoothstep(.0,.08,min(.72-abs(q.x),.90-abs(q.y)));
 c=mix(c,paper,page);color=vec4(clamp(c,0.,1.),1.);
}
