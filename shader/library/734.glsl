// Original analytic long-exposure illustration, not a calibrated sky map.
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel); vec2 z=p-vec2(.10,.27); float r=length(z), a=r>1e-6?atan(z.y,z.x):0.; float aa=2./min(uResolution.x,uResolution.y);
 vec3 c=mix(vec3(.23,.12,.16),vec3(.015,.026,.075),sat((p.y+.4)*.8));
 float ring=floor(r*70.);float rr=(ring+.2+.6*h2(vec2(ring,3.)))/70.;float ph=h2(vec2(ring,9.))*6.28318;
 float ang=mod(a-ph-uTime*.065,6.28318);float len=.24+1.15*h2(vec2(ring,12.));float arc=(1.-smoothstep(aa*.18,aa*(.65+.6*h2(vec2(ring,5.))),abs(r-rr)))*(1.-smoothstep(len*.65,len,ang));
 c+=arc*mix(vec3(.45,.62,.95),vec3(1.,.7,.35),h2(vec2(ring,2.)))*(.5+.5*exp(-ang*2.));
 c+=star(p*104.)*vec3(.38,.45,.65)*.25; c+=vec3(.14,.085,.07)*exp(-pow(abs(p.y+.43)*4.,2.))*fb(p*3.); float back=-.37+.08*sin(p.x*4.+.8)+.1*sin(p.x*2.-2.);c=mix(c,vec3(.065,.07,.10),1.-smoothstep(back-aa,back+aa,p.y)); float ridge=-.63+.12*sin(p.x*3.)+.09*sin(p.x*7.+1.)+.045*sin(p.x*15.)+.018*noise2(p*50.); c=mix(c,vec3(.016,.022,.035),1.-smoothstep(ridge-aa,ridge+aa,p.y));
 float tx=p.x*11.;float ti=floor(tx);float dx=abs(fract(tx)-.5);float base=-.85+.035*sin(ti*.7);float hh=.09+.24*h2(vec2(ti,41.));float ty=(p.y-base)/hh;float silhouette=step(0.,ty)*step(ty,1.)*(1.-smoothstep(.20*(1.-ty)+.025*sin(ty*34.),.20*(1.-ty)+.025*sin(ty*34.)+aa*11.,dx));c=mix(c,vec3(.008,.013,.019),silhouette); c+=vec3(.17,.14,.07)*exp(-dot(z,z)*1800.); color=vec4(clamp(c,0.,1.),1.);
}
