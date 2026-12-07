// Ammonite Cross Section: logarithmic shell with mineral-filled chambers.
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel),q=rot(.08*sin(uTime*.22))*p;float r=length(q),a=atan(q.y,q.x+.00001),aa=2./min(uResolution.x,uResolution.y);
 float phase=log(max(r,.025))*4.5-a;float band=abs(fract(phase/(2.*PI)+.5)-.5);float ridge=1.-smoothstep(.019,.019+aa*2.,band);float chamber=abs(sin(a*11.+4.*log(max(r,.025))+1.2*sin(phase)));
 vec3 c=vec3(.065,.075,.07)+.055*fb(p*5.);float shell=1.-smoothstep(.84,.84+aa,r);vec3 stone=mix(vec3(.14,.10,.065),vec3(.92,.77,.48),smoothstep(.15,.8,fb(q*9.)));stone+=.18*exp(-abs(band-.04)*26.);stone=mix(stone,vec3(.13,.10,.075),ridge);stone=mix(stone,vec3(.86,.73,.48),exp(-chamber*12.)*.65);c=mix(c,stone*(.80+.20*cos(a-.7-uTime*.13)),shell);c+=.19*exp(-abs(r-.83)*90.);c+=.018*(noise2(pixel*.65)-.5);color=vec4(clamp(c,0.,1.),1.);
}
