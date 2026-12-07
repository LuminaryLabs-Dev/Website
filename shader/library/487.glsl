float cfMask(float d,float a){return 1.-smoothstep(-a,a,d);}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float a=2./min(uResolution.x,uResolution.y);float time=mod(uTime,18.);float progress=sqrt(sat(time/14.))*(1.-smoothstep(15.,18.,time));
 vec3 c=vec3(.065,.11,.13)+.055*fb(p*4.)+vec3(.045,.025,.008)*exp(-dot(p,p)*1.6);float grain=noise2(p*180.);
 for(int i=0;i<5;i++){
  float k=float(i);vec2 q=p-vec2((k-2.)*.29,0.);float paper=cfMask(max(abs(q.x)-.115,abs(q.y)-.72),a);c*=1.-.38*cfMask(max(abs(q.x-.017)-.13,abs(q.y+.019)-.735),.025);vec3 pc=vec3(.94,.88,.73)+.08*(grain-.5);pc*=.91+.09*smoothstep(0.,.09,.115-abs(q.x));
  float tick=cfMask(abs(fract((q.y+.70)*12.)-.5)-.045,a*12.)*cfMask(abs(q.x+.093)-.015,a);pc=mix(pc,vec3(.42,.36,.27),tick*.65);float base=-.64;float front=base+1.25*progress*(.67+.08*k);front+=.035*(fb(vec2(q.x*42.,k*8.))-.5);float wet=1.-smoothstep(front-.045,front+.025,q.y);wet*=smoothstep(base-.04,base+.01,q.y);
  vec3 ink=mix(vec3(.035,.24,.54),vec3(.76,.19,.075),k/4.);float edge=exp(-pow(abs((q.y-front)/.036),2.));float fiber=.55+.45*noise2(vec2(q.x*210.,q.y*12.));pc=mix(pc,ink,wet*(.58+.27*fiber));float bleed=exp(-pow(abs((q.y-front+.13)/.065),2.))*wet;pc=mix(pc,mix(ink,vec3(.92,.51,.10),.36),bleed*.55);pc=mix(pc,ink*.55,edge*.55*wet);pc+=.07*vec3(.6,.8,.9)*wet*exp(-pow(abs((q.x-.08)/.025),2.));c=mix(c,pc,paper);
 }
 c+=vec3(.035,.06,.06)*exp(-pow(abs((p.y+.84)/.035),2.))*exp(-pow(abs(p.x/.84),6.));float reservoir=cfMask(max(abs(p.x)-.76,abs(p.y+.75)-.07),a);c=mix(c,vec3(.10,.30,.35)+.035*cos(p.x*34.+uTime)+vec3(.22,.39,.40)*exp(-pow(abs((p.y+.70)/.012),2.)),reservoir);c+=vec3(.10,.17,.18)*cfMask(abs(max(abs(p.x)-.76,abs(p.y+.75)-.07))-.006,a);color=vec4(clamp(c,0.,1.),1.);
}
