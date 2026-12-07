// Original procedural arashi-shibori-inspired folded indigo cloth; no external textures.
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float t=uTime*.24;vec2 q=rot(-.32)*p;float fold=sin(q.x*14.+1.5*sin(q.y*3.+t));
 float w=q.x*5.5+.38*sin(q.y*5.+.5*sin(q.x*8.))+ .25*fb(q*9.)+.13*sin(q.y*2.+q.x*3.);
 float d=abs(fract(w)-.5);float width=.12+.055*sin(q.y*7.+floor(w)*1.7);float resist=1.-smoothstep(width-.05,width+.075,d+.035*sin(q.y*40.));
 vec3 dye=mix(vec3(.025,.075,.18),vec3(.06,.24,.44),fb(q*7.));vec3 cotton=mix(vec3(.78,.79,.69),vec3(.96,.92,.76),noise2(q*18.));
 vec3 c=mix(dye,cotton,resist*.9);float freq=mix(130.,210.,uQuality);float attenuation=1.-smoothstep(.6,2.8,freq*max(length(dFdx(q)),length(dFdy(q))));float threads=.5+.5*sin(q.x*freq)*sin(q.y*freq*.89)*attenuation;
 c*=.83+.17*fold+.11*threads; c+=vec3(.015,.024,.037)*pow(max(0.,fold),7.); color=vec4(clamp(c,0.,1.),1.);
}
