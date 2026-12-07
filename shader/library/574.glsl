// Stylized longitudinal spherical aberration ray diagram. Not an optical design solver.
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);if(uResolution.y>uResolution.x)p=vec2(p.y,-p.x);float aa=2.0/min(uResolution.x,uResolution.y);
 float t=uTime*.4;float lensX=-.37;float plane=.52+.19*sin(t);
 vec3 c=vec3(.018,.033,.057);vec2 g=abs(fract(p*10.+.5)-.5);c+=vec3(.009,.017,.022)*(1.-smoothstep(.01,.01+aa*10.,min(g.x,g.y)));
 float lens=abs(p.x-lensX)-(.10*(1.-pow(clamp(p.y/.64,-1.,1.),2.))+.015);
 float glass=(1.-smoothstep(-aa,aa,lens))*(1.-smoothstep(.64-aa,.64+aa,abs(p.y)));c=mix(c,vec3(.13,.31,.42),glass*.58);
 c+=vec3(.24,.66,.78)*.52*exp(-abs(lens)*105.)*(1.-smoothstep(.62,.65,abs(p.y)));for(int i=0;i<15;i++){float h=(float(i)-7.)*.077;float focus=.94-1.62*h*h;vec2 a=vec2(lensX,h),b=vec2(focus,0.);vec2 end=vec2(1.55,h*(1.-(1.55-lensX)/(focus-lensX)));float d=min(seg(p,vec2(-1.55,h),a),seg(p,a,end));vec3 ink=mix(vec3(.2,.79,.99),vec3(1.,.63,.20),abs(h)/.54);c+=ink*(.17*exp(-d*55.)+.75*(1.-smoothstep(aa*.45,aa*1.4,d)));float spot=h*(1.-(plane-lensX)/(focus-lensX));c+=ink*.45*exp(-length((p-vec2(plane,spot))*vec2(1.,.7))*85.);}
 c+=vec3(.24,.55,.61)*exp(-abs(p.y)*85.)*.55;
 float screen=abs(p.x-plane);c+=vec3(.85,.70,.40)*exp(-screen*90.)*(1.-smoothstep(.62,.66,abs(p.y)));
 float base=abs(p.y+.74);c+=vec3(.15,.29,.33)*exp(-base*95.)*step(abs(p.x),1.5);float tick=abs(fract((p.x+.01)*10.)-.5);c+=vec3(.23,.44,.49)*(1.-smoothstep(.035,.035+aa*10.,tick))*(1.-smoothstep(.025,.025+aa,base));color=vec4(tone(c),1.);
}
