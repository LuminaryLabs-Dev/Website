// Original tie-resist textile. Irregular bound areas and dye penetration, not a physical dye simulation.
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel)*2.8; p=rot(.20)*p; float t=uTime*.13;
 p+=.15*vec2(sin(p.y*1.5+t),sin(p.x*1.7-t));
 float drape=p.x*.91+p.y*.63+.48*sin(p.y*1.5+t);p.x+=.13*sin(drape);
 vec2 cell=floor(p+.5),f=fract(p+.5)-.5;float seed=h2(cell);f=rot((seed-.5)*.65)*f;
 float a=atan(f.y,f.x+1e-6),r=length(f*vec2(1.,1.13));float edge=.016*sin(a*13.+seed*22.)+.012*sin(a*23.+seed*17.)+(noise2(p*35.)-.5)*.030;
 float rad=.23+.09*seed;float ring=1.-smoothstep(.009,.043,abs(r-rad+edge));
 float inner=1.-smoothstep(.007,.023,abs(r-rad*.56+edge*.7));float core=1.-smoothstep(.025,.063,r+edge*.5);
 float feather=exp(-abs(r-rad+edge)*22.)*.55;float resist=max(ring,max(inner*.68,core));
 resist*=.87+.13*noise2(p*74.);
 float grain=noise2(p*95.);float weave=sin(p.x*160.)*sin(p.y*160.);float folds=.5+.5*sin(drape+t);
 vec3 blue=mix(vec3(.025,.065,.15),vec3(.075,.25,.38),noise2(p*5.)*.8+.1);blue=mix(blue,vec3(.16,.36,.49),feather);
 vec3 linen=vec3(.90,.87,.74)*(.89+.11*grain);
 vec3 c=mix(blue,linen,resist);c*=.66+.31*folds+.05*grain+.035*weave;
 c+=.045*pow(folds,9.);color=vec4(clamp(c,0.,1.),1.);
}
