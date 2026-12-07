// Original illustrated photopolymer plate exposure, washout and ink sequence.
float prMotif(vec2 p){
 float stem=seg(p,vec2(0,-.68),vec2(.05,.64));float d=stem;
 for(int i=0;i<6;i++){float y=-.44+float(i)*.18;float side=mod(float(i),2.)*2.-1.;vec2 a=vec2(.015,y),b=vec2(.38*side,y+.26);vec2 x=rot(-side*.64)*(p-(a+b)*.5);float leaf=(length(x/vec2(.18,.071))-1.)*.071;d=min(d,min(leaf,seg(p,a,b)-.009));}
 float blossom=length(p-vec2(.05,.65))-.075;return min(d-.008,blossom);
}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel)*.94;float t=fract(uTime/max(uDuration,1.)); float expose=smoothstep(.08,.33,t),wash=smoothstep(.34,.60,t),ink=smoothstep(.64,.85,t),fade=smoothstep(.94,1.,t);
 float plate=max(abs(p.x)-.79,abs(p.y)-.88);float aa=2./min(uResolution.x,uResolution.y);float mask=1.-smoothstep(-aa,aa,prMotif(p));
 vec3 bg=vec3(.13,.11,.10)+.035*fb(p*4.);vec3 base=mix(vec3(.53,.36,.15),vec3(.33,.17,.07),expose*mask);base=mix(base,vec3(.22,.115,.065),wash*(1.-mask));base=mix(base,vec3(.025,.18,.21),ink*mask);
 float bevel=mask-(1.-smoothstep(-aa,aa,prMotif(p+vec2(.014,-.014))));base+=wash*bevel*.45;
 float veins=0.;for(int i=0;i<6;i++){float y=-.44+float(i)*.18;float side=mod(float(i),2.)*2.-1.;vec2 x=rot(-side*.64)*(p-vec2(.015+side*.19,y+.13));float inside=1.-smoothstep(.94,1.,length(x/vec2(.18,.071)));float v=abs(x.y)-.42*abs(mod(x.x+.026,.052)-.026);veins=max(veins,inside*max(exp(-abs(x.y)*240.),exp(-abs(v)*260.)*.56));}base+=wash*veins*vec3(.11,.15,.12);
 float detail=exp(-abs(prMotif(p)) * 130.);base+=wash*detail*vec3(.15,.11,.07);
 base=mix(base,vec3(.53,.36,.15),fade);
 float frame=1.-smoothstep(aa,aa*2.,abs(max(abs(p.x)-.74,abs(p.y)-.83)));base=mix(base,vec3(.75,.48,.22),frame*.70);
 float reg=0.;for(int i=0;i<4;i++){vec2 k=vec2(mod(float(i),2.)*2.-1.,floor(float(i)/2.)*2.-1.)*vec2(.69,.78);reg=max(reg,1.-smoothstep(.005,.010,min(max(abs(p.x-k.x),abs(p.y-k.y)-.028),max(abs(p.y-k.y),abs(p.x-k.x)-.028))));}base=mix(base,vec3(.76,.6,.32),reg);
 float scan=exp(-pow((p.y-mix(-1.,1.,expose))/.045,2.))*sin(PI*expose);base+=(1.-fade)*scan*vec3(.5,.34,.1);
 base+=.035*(noise2(pixel*.22)-.5);vec3 c=mix(bg,base,1.-smoothstep(-aa,aa,plate));
 color=vec4(clamp(c,0.,1.),1.);
}
