// Original procedural ink marbling; no external textures.
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel),q=rot(.18)*p*2.4;float t=uTime*.12;
 for(int i=0;i<5;i++){float f=float(i)+1.;q+=.28*vec2(sin(q.y*f+t+f),cos(q.x*f-t+f))/sqrt(f);}
 float phase=q.x*5.+q.y*2.+2.*sin(q.y*2.)+.6*sin(q.x*3.-q.y),v=sin(phase);float aa=max(.015,fwidth(v));
 vec3 paper=vec3(.92,.86,.72),ink=vec3(.055,.13,.19);vec3 c=mix(ink,paper,smoothstep(-aa,aa,v));
 float vein=sin(phase*2.+.55);float hair=1.-smoothstep(.04,.04+max(.015,fwidth(vein)),abs(vein));c=mix(c,vec3(.45,.62,.61),hair*.66*(1.-smoothstep(-aa,aa,v)));c=mix(c,vec3(.72,.55,.35),.27*exp(-abs(v)*18.));
 c+=.055*(noise2(pixel*.36)-.5);color=vec4(clamp(c,0.,1.),1.);
}
