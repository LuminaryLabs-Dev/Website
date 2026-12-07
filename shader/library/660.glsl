// Analytic internal solitary wave in a stratified water-column cutaway.
float interfaceY(float x,float t){float a=cosh(clamp((x-.70*sin(t*.32))*2.6,-12.,12.));float b=cosh(clamp((x+.83-.34*sin(t*.32))*4.8,-12.,12.));return .10-.48/(a*a)-.10/(b*b);}
void mainImage(out vec4 color,in vec2 pixel){vec2 p=uvp(pixel);float y=interfaceY(p.x,uTime);float aa=2./min(uResolution.x,uResolution.y);float depth=p.y-y;
 vec3 c=mix(vec3(.014,.054,.13),vec3(.09,.38,.43),smoothstep(-.12,.12,depth));c*=.65+.35*smoothstep(-.8,.85,p.y);
 float phase=(p.y-y*exp(-abs(depth)*1.7))*38.;float line=1.-smoothstep(.035,.12+fwidth(phase)*.25,abs(sin(phase)));c+=line*vec3(.035,.12,.14)*(1.-.5*abs(p.y));
 c+=vec3(.19,.57,.43)*exp(-abs(depth)*27.);
 vec2 grid=vec2(p.x-uTime*.037,p.y-y*.30)*45.;vec2 f=fract(grid)-.5;float speck=step(.86,h2(floor(grid)))*exp(-dot(f,f)*90.);c+=speck*vec3(.11,.24,.17);
 float ground=-.8+.08*sin(3.*p.x)+.035*sin(10.*p.x);float soil=fb(p*14.);float strata=.5+.5*sin(55.*(p.y+.06*sin(p.x*5.))+soil*3.);vec3 bed=mix(vec3(.05,.043,.031),vec3(.25,.16,.08),soil*.8+.2*strata);c=mix(c,bed,1.-smoothstep(ground-aa,ground+aa,p.y));c+=vec3(.15,.21,.16)*exp(-abs(ground-p.y)*44.);
 c+=vec3(.08,.25,.23)*pow(sat((p.y+.7)/1.7),5.)*(.45+.55*sin(p.x*8.+.3*sin(uTime))*.5);color=vec4(c,1.);}
