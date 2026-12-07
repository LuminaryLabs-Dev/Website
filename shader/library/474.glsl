// Original etched iron meteorite; stylized Widmanstatten-inspired intersecting crystal lamellae.
float meteBand(vec3 p,vec3 axis,float freq,float offset,float warp){return abs(fract(dot(p,axis)*freq+offset+warp)-.5);}
void mainImage(out vec4 color,in vec2 pixel){
 vec3 p=normalize(vObject),n=normalize(vNormal),v=normalize(vec3(0,0,3.5)-vPosition);
 float warp=.10*noise3(p*4.);float a=meteBand(p,vec3(1,1,1),3.8,.17,warp),b=meteBand(p,vec3(-1,1,1),5.1,.4,warp),c=meteBand(p,vec3(1,-1,1),4.3,.7,warp),d=meteBand(p,vec3(1,1,-1),5.8,.2,warp);
 float k=min(min(a,b),min(c,d));float aa=max(.008,fwidth(k));float band=1.-smoothstep(.09-aa,.12+aa,k);float edge=exp(-abs(k-.115)*75.);float grain=noise3(p*62.);float patina=smoothstep(.52,.78,noise3(p*7.));float etch=.5+.5*cos(100.*dot(p,vec3(.8,.4,-.3))+4.*grain);
 vec3 base=mix(vec3(.095,.15,.19),vec3(.72,.69,.60),band);base=mix(base,vec3(.33,.115,.039),patina*.68*(1.-band));base*=.72+.28*grain+.12*etch*band;base+=vec3(.09,.07,.04)*edge;
 vec3 lit=studio(base,.90,mix(.45,.24,band)+.07*grain,n,v);lit+=base*.07*(.4+.6*sat(dot(n,normalize(vec3(-.5,.8,.2)))));color=vec4(tone(lit),1.);
}
