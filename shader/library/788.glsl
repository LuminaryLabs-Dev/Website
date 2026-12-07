// Chiton Armour — eight overlapping dorsal shell valves and a granular mantle.
float chMask(float d,float aa){return 1.-smoothstep(-aa,aa,d);}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);p=rot(.10*sin(uTime*.26))*p;if(uResolution.x>uResolution.y)p=p.yx;float aa=1.5/min(uResolution.x,uResolution.y);p*=.83;
 vec3 c=vec3(.035,.065,.072)*(1.+.5*fb(p*6.));float stone=fb(p*12.);c+=vec3(.028,.024,.016)*stone;float body=length(p/vec2(.40,.86))-1.;float mask=chMask(body,aa*3.);
 float n=noise2(p*75.);float speck=h2(floor(p*92.));vec3 mantle=mix(vec3(.22,.15,.12),vec3(.46,.34,.20),n)*(.65+.35*speck);c=mix(c,mantle,mask);
 for(int i=0;i<8;i++){float y=-.62+float(i)*.177;float w=.32*sqrt(max(.1,1.-y*y/.76));vec2 q=(p-vec2(0.,y))/vec2(w,.145);q.y+=.34*q.x*q.x;float d=length(q)-1.;float m=chMask(d,aa*6.);float ph=24.*length(vec2(q.x*.7,q.y))+2.*noise2(q*5.);float lines=.5+.5*cos(ph)*exp(-.15*pow(fwidth(ph),2.));float light=.30+.65*sqrt(max(0.,1.-dot(q,q)));vec3 shell=mix(vec3(.09,.24,.25),vec3(.68,.75,.48),light)*(.88+.16*lines);shell*=.54+.46*sat(q.y+.85);shell*=.92+.08*noise2(p*150.);shell+=vec3(.17,.12,.04)*exp(-pow(abs((d+.09)/.06),2.));float shadow=chMask(d-.07,aa*8.);c*=1.-.18*shadow;c=mix(c,shell,m);}
 color=vec4(c,1.);
}
