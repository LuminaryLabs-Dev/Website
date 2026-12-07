void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float t=uTime*.32,aa=2./min(uResolution.x,uResolution.y);
 float coast=smoothstep(-.32,.12,p.x),cone=.34*exp(-abs(p.x-.48)*5.8);
 float terrain=.25+.19*coast+cone+.025*sin(p.x*12.);float sea=.39;
 vec3 c=mix(vec3(.76,.83,.78),vec3(.22,.43,.57),smoothstep(.3,1.,p.y));
 float depth=terrain-p.y;float n=fb(p*5.);float strata=(depth+.08*sin(p.x*3.)+.06*n)*24.;
 vec3 rock=mix(vec3(.30,.20,.17),vec3(.76,.49,.26),.5+.5*sin(strata));
 rock*=.88+.17*noise2(p*62.);float crust=1.-smoothstep(.09,.12,depth);rock=mix(rock,mix(vec3(.29,.37,.34),vec3(.67,.57,.36),coast),crust);
 float plate=.21-.65*max(0.,p.x+.29);float slab=abs(p.y-plate);
 rock=mix(rock,vec3(.12,.28,.34),1.-smoothstep(.075,.082,slab));rock=mix(rock,vec3(.44,.62,.61),1.-smoothstep(.009,.015,abs(slab-.065)));
 rock=mix(rock,vec3(.32,.39,.38),.36*(1.-smoothstep(.0,.035,abs(slab-.095))));
 vec2 q=p-vec2(.49,-.28);float chamber=length(q*vec2(3.5,7.5));float magma=1.-smoothstep(.72,1.05,chamber+.16*sin(q.x*27.+t));
 float conduit=abs(q.x+.026*sin(q.y*22.+t));float pipe=(1.-smoothstep(.014,.037,conduit))*smoothstep(-.14,.01,q.y)*(1.-smoothstep(.99,1.11,q.y));
 float pulse=.68+.32*sin(q.y*16.-t*2.+3.*n);rock=mix(rock,mix(vec3(.73,.12,.035),vec3(1.,.68,.12),pulse),max(magma,pipe));
 c=mix(c,rock,1.-smoothstep(-aa,aa,-depth));
 float water=step(p.y,sea)*smoothstep(-aa,aa,-depth);c=mix(c,vec3(.11,.37,.47)+.04*sin(70.*p.y+t*2.),water);
 c=mix(c,vec3(.77,.83,.70),exp(-abs(p.y-sea)*90.)*water*.65);
 float ashY=p.y-.80;float ashX=p.x-.48-.34*max(0.,ashY);float plume=exp(-pow(abs(ashX)/(.028+.24*max(0.,ashY)),2.)*2.)*smoothstep(0.,.05,ashY)*(1.-smoothstep(.22,.31,ashY));
 c=mix(c,vec3(.51,.47,.41),clamp(plume*(.35+.35*fb(vec2(p.x*18.-t,p.y*17.-t))),0.,.55));
 color=vec4(clamp(c,0.,1.),1.);
}
