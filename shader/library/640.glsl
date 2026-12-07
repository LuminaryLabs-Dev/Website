void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel); vec2 v=(2.*pixel-uResolution)/uResolution;vec2 z=vec2(.30+1.85*(v.x*.5+.5),18.*v.y+3.*sin(uTime*.16)); vec2 f=vec2(0.);
 for(int i=1;i<=64;i++){float l=log(float(i)),a=-z.y*l; f+=(i%2==1?1.:-1.)*exp(-z.x*l)*vec2(cos(a),sin(a));}
 float l=log(65.),ph=-z.y*l;f+=.5*exp(-z.x*l)*vec2(cos(ph),sin(ph));float m=length(f),a=atan(f.y,f.x+1e-12);vec3 c=mix(vec3(.06,.10,.16),pal(a/(2.*PI)+.33),.64)*(.15+.85*sat(m));float bands=.5+.5*cos(9.*log(max(m,.001)));c*=.73+.27*bands;float grid=max(1.-smoothstep(.02,.05,abs(fract(z.x*2.+.5)-.5)),1.-smoothstep(.015,.04,abs(fract(z.y/4.+.5)-.5)));c=mix(c,vec3(.85,.85,.72),grid*.07); float phase=PI*log(max(m,.001))/log(2.);float aa=max(.025,fwidth(phase));float contour=(1.-smoothstep(.025,.11+aa,abs(sin(phase))))*(1.-smoothstep(.20,.85,aa));c=mix(c,vec3(.92,.82,.59),contour*.23);color=vec4(c,1.);
}
