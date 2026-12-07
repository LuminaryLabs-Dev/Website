// A glassblowing sequence: gather, inflate, and anneal a stylized glass vessel.
void mainImage(out vec4 color,in vec2 px){
 vec2 p=uvp(px);float phase=fract(uTime/max(uDuration,1.)),inflate=smoothstep(.12,.59,phase),cool=smoothstep(.63,.91,phase),fade=smoothstep(0.,.07,phase)*(1.-smoothstep(.94,1.,phase)),aa=2./min(uResolution.x,uResolution.y);
 vec3 c=vec3(.016,.019,.026)+vec3(.06,.021,.008)*exp(-dot(p+vec2(.27,0.),p+vec2(.27,0.))*2.);vec2 q=p-vec2(.15,0.);float x=q.x,ry=.21+.48*inflate,rx=.24+.36*inflate;
 float vessel=length(vec2(x/rx,q.y/(ry*(.85+.15*cos(x/rx*2.))))),inside=1.-smoothstep(1.,1.+aa*3.,vessel);float rim=exp(-abs(vessel-1.)*22.);
 vec3 hot=mix(vec3(1.,.28,.035),vec3(.035,.55,.76),cool);float swirl=.5+.5*sin(23.*q.y+3.*sin(7.*x+uTime*.4));float surface=exp(-pow(abs(q.y-.25*ry)/(.022+.016*inflate),2.))*exp(-pow(abs(x/rx+.10)*1.25,2.));float glint=exp(-pow(abs(q.y-.46*ry)/(.07+.02*inflate),2.));
 c+=fade*hot*(inside*(.24+.4*swirl)*(1.-cool*.70)+rim*1.55+glint*inside*.82);c+=fade*inside*surface*mix(vec3(.95,.53,.15),vec3(.52,.79,.90),cool)*.60;
 float pipe=1.-smoothstep(.025,.025+aa,abs(p.y));pipe*=step(p.x,.15-rx+.07);c=mix(c,vec3(.12,.13,.14)+.24*exp(-abs(p.y-.012)*140.),pipe*fade);
 c+=vec3(.40,.09,.015)*exp(-length(q)*3.5)*(1.-cool)*fade;
 color=vec4(tone(c),1.);
}
