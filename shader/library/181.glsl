void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float t=uTime*.055;float aa=2./min(uResolution.x,uResolution.y);vec3 c=mix(vec3(.87,.49,.29),vec3(.09,.15,.29),sat(p.y*.78+.43));
 vec2 sun=p-vec2(.42,.37+.025*sin(t));c+=vec3(.32,.19,.06)*exp(-dot(sun,sun)*8.);c=mix(c,vec3(1.,.84,.53),1.-smoothstep(.13-aa,.13+aa,length(sun)));
 c+=vec3(.18,.10,.09)*smoothstep(.55,.78,fb(vec2(p.x*2.+t,p.y*15.)))*smoothstep(.05,.45,p.y);
 for(int i=0;i<5;i++){float k=float(i);float x=p.x*(1.2+k*.35)+k*5.+t*(.3+k*.1);float h=.12-k*.16+.22*fb(vec2(x,k*2.3))+.09*sin(x*2.);vec3 rock=mix(vec3(.42,.31,.39),vec3(.035,.07,.085),k/4.);rock+=vec3(.06,.025,.012)*smoothstep(.30,.70,fb(vec2(x*2.,p.y*13.)))*exp(-max(h-p.y,0.)*4.);c=mix(c,rock,1.-smoothstep(h-aa,h+aa,p.y));}
 float z=max(.015,-p.y-.25),x=p.x/(.10+z);float bank=.30*sin(2.4/(.55+z)+t);float river=1.-smoothstep(.20,.23,abs(x-bank));float ripple=noise2(vec2(x*11.,z*85.-uTime*.9));vec3 water=mix(vec3(.11,.18,.22),vec3(.57,.40,.25),smoothstep(.34,.88,ripple));float fade=smoothstep(.04,.23,z);c=mix(c,vec3(.12,.16,.15),exp(-abs(abs(x-bank)-.23)*22.)*fade*.65);c=mix(c,water,river*fade);color=vec4(clamp(c,0.,1.),1.);
}
