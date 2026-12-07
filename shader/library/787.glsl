// Ebru Comb Marbling — periodic comb displacement of ink bands, not fluid simulation.
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel)*1.5;float t=uTime*.23;
 vec2 q=p;q.y+=.38*sin(q.x*7.+t);q.x+=.18*sin(q.y*11.-t*.7);q.y+=.095*sin(q.x*13.+.8*sin(q.y*5.)-t*.5);
 float f=q.y*11.+1.4*noise2(q*2.)+.9*sin(q.x*4.);
 float fw=max(.012,fwidth(f));float a=.5+.5*sin(f)*exp(-.11*fw*fw),b=.5+.5*sin(f*2.+1.4)*exp(-.45*fw*fw),v=.5+.5*sin(f*3.)*exp(-1.0*fw*fw);
 vec3 c=mix(vec3(.055,.16,.19),vec3(.76,.80,.64),smoothstep(.37,.63,a));c=mix(c,vec3(.71,.25,.11),smoothstep(.74,.91,b));c=mix(c,vec3(.99,.83,.52),smoothstep(.93,.99,v)*.65);
 float edge=abs(sin(f));float width=sqrt(.065*.065+fw*fw*.18);float fine=exp(-pow(edge/width,2.))*.065/width;c=mix(c,vec3(.97,.91,.69),fine*.75);c*=.96+.07*noise2(p*130.);c*=1.-.14*sat(length(p)*.3);c=mix(c,c*vec3(.88,1.02,1.06),.22*fb(p*3.));
 color=vec4(c,1.);
}
