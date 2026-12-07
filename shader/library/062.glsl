// Copperplate Tide — engraved ocean swells, warm paper, ink and a setting sun.
float ctWave(float x,float k,float t){return -.91+.115*k+.105*sin(x*2.2+k*.8-t*.35)+.045*sin(x*5.5-k*.9+t*.5);}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float aa=2./min(uResolution.x,uResolution.y),t=uTime;vec3 paper=vec3(.93,.81,.62),ink=vec3(.11,.20,.23);vec3 c=paper;
 vec2 s=p-vec2(.38,.49);float disk=1.-smoothstep(.30-aa,.30+aa,length(s));c=mix(c,vec3(.75,.24,.12)*(.94+.08*noise2(p*90.)),disk);
 float skyLines=abs(fract(p.y*28.+.5)-.5);c=mix(c,ink,.12*(1.-smoothstep(.04,.04+fwidth(p.y*28.),skyLines))*(1.-disk));
 for(int i=0;i<9;i++){float k=float(8-i);float d=p.y-ctWave(p.x,k,t);float layer=1.-smoothstep(-aa,aa,d);vec3 base=mix(ink,paper,k/11.);float band=d*mix(29.,44.,k/8.)+.15*sin(p.x*11.+k);float stripe=abs(fract(band+.5)-.5);base=mix(base,ink,.7*(1.-smoothstep(.06,.06+fwidth(band),stripe)));float crest=exp(-abs(d)*80.);float foam=pow(.5+.5*cos(p.x*27.+k*2.-t*.7),4.);base=mix(base,paper,crest*(.55+.32*foam));c=mix(c,base,layer);}
 c*=.96+.07*noise2(pixel*.7);c=mix(c,ink,.09*exp(-abs(p.y-.16)*8.)*(1.-disk));color=vec4(clamp(c,0.,1.),1.);
}
