// A recursively reduced H-tree with level-dependent signal propagation.
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel),q=p;float aa=2./min(uResolution.x,uResolution.y);vec3 c=vec3(.018,.025,.042);float scale=.87;float t=uTime*.52;
 for(int i=0;i<5;i++){float j=float(i),w=scale*.50;float d=min(seg(q,vec2(-w,0),vec2(w,0)),min(seg(q,vec2(-w,-w),vec2(-w,w)),seg(q,vec2(w,-w),vec2(w,w))));float signal=2.7*sin(t-j*.62);float pulse=exp(-signal*signal);vec3 ink=mix(vec3(.08,.32,.50),vec3(1.55,.50,.075),pulse);float width=max(.0012,.012*pow(.55,j));float mask=1.-smoothstep(width,width+aa,d);float area=1.-smoothstep(.87,.89,max(abs(p.x),abs(p.y)));c=mix(c,ink*(.42+.58*pulse),mask*area);c+=ink*.065*exp(-d/(width*2.+aa))*area;
 vec2 branch=sign(q)*w;q-=branch;scale*=.5;}
 color=vec4(tone(c),1.);
}
