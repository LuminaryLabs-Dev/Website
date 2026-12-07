// Braided Glacial River: a procedural aerial landscape, no textures.
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);p=rot(.40)*p;float y=p.y+uTime*.018;
 float n=fb(vec2(p.x*4.,y*3.));float axis=.24*sin(y*2.6)+.13*sin(y*5.1);
 float d=abs(p.x-axis)+.075*(noise2(vec2(p.x,y)*7.)-.5);float w=.41+.12*sin(y*3.4);float bed=1.-smoothstep(w,w+.10,d);
 float stream=10.;for(int i=0;i<5;i++){float j=float(i)-2.;float cx=axis+j*.13*(.60+.4*sin(y*2.7+j*.3))+.10*sin(y*(3.+float(i)*.52)+j*1.4);stream=min(stream,abs(p.x-cx)/(.023+.012*sin(y*5.+j)+.012*noise2(vec2(y*9.,j))));}
 float water=(1.-smoothstep(.81,1.18,stream))*bed;vec3 land=mix(vec3(.17,.24,.18),vec3(.47,.49,.32),n);vec3 gravel=mix(vec3(.35,.32,.26),vec3(.76,.70,.55),fb(vec2(p.x*24.,y*22.)));float texture=noise2(vec2(p.x,y)*65.);land*=.87+.23*texture;gravel*=.86+.24*texture;vec3 c=mix(land,gravel,bed);vec3 aqua=mix(vec3(.06,.35,.39),vec3(.38,.78,.74),n);aqua*=.91+.09*sin(12.*p.x+24.*y+6.*n-uTime*.9);float shore=exp(-((stream-1.15)*2.5)*((stream-1.15)*2.5))*bed;c=mix(c,vec3(.26,.26,.21),shore*.38);c=mix(c,aqua,water);color=vec4(c,1.);
}
