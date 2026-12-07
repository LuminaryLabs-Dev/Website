void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel),q=rot(.24)*p+vec2(.035*uTime,.15*sin(uTime*.12));
 float h=fb(q*1.9)+.28*sin(q.x*2.2+sin(q.y*2.7))+.20*cos(q.y*3.1-q.x);
 float level=h*14.,d=abs(fract(level+.5)-.5),aa=max(.014,fwidth(level));
 float line=1.-smoothstep(.035,.035+aa,d),major=1.-smoothstep(.09,.09+aa,abs(mod(level+2.5,5.)-2.5));
 vec3 c=mix(vec3(.10,.29,.35),vec3(.39,.62,.62),smoothstep(-.15,.34,h));
 vec3 land=mix(vec3(.92,.85,.66),vec3(.62,.39,.23),smoothstep(.38,1.1,h));
 c=mix(c,land,smoothstep(.33,.33+fwidth(h),h));
 c=mix(c,mix(vec3(.04,.23,.27),vec3(.30,.21,.14),step(.33,h)),max(line*mix(.32,.59,step(.33,h)),major*.84));
 c=mix(c,vec3(.12,.17,.16),1.-smoothstep(.005,.005+fwidth(h),abs(h-.33)));
 float grid=1.-smoothstep(.008,.008+max(fwidth(q.x),fwidth(q.y)),min(abs(fract(q.x*.8+.5)-.5),abs(fract(q.y*.8+.5)-.5)));
 c=mix(c,vec3(.42,.38,.30),grid*.10);c*=.96+.07*noise2(pixel*.65);color=vec4(clamp(c,0.,1.),1.);
}
