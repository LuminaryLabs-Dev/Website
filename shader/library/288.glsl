void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float t=uTime*.35;float y=p.y+.20;
 vec3 c=mix(vec3(.60,.35,.25),vec3(.045,.075,.18),smoothstep(-.05,.94,y));
 float glow=length(p-vec2(.43,.18));c+=vec3(.48,.16,.07)*exp(-glow*5.5);
 float cloud=fb(vec2(p.x*2.8+t*.045,p.y*10.));c-=vec3(.20,.15,.12)*smoothstep(.50,.72,cloud)*smoothstep(.06,.19,y);
 float skyline=.035+.105*fb(vec2(p.x*7.,1.));c=mix(c,vec3(.07,.085,.13),1.-smoothstep(skyline,skyline+.01,y));
 if(y<0.){
  float z=max(.025,-y);float x=p.x/z;float wave=sin(x*7.+z*71.+t+2.*noise2(vec2(x*.7,z*10.)))*sin(z*31.-t*.6);c=mix(vec3(.045,.075,.12),vec3(.12,.22,.28),.5+.5*wave);
  c+=vec3(.75,.38,.13)*exp(-abs(x-.65)*1.7)*pow(.5+.5*sin(70.*z+t),3.);c+=vec3(.22,.35,.38)*pow(.5+.5*sin(x*13.+z*95.+t*.6),10.)*.15;
  float wall=abs(p.x)-(.23+.90*z);if(wall>0.){vec2 b=vec2(abs(p.x)*4./(z+.2),6./(z+.22));b.x+=.5*mod(floor(b.y),2.);float mortar=1.-smoothstep(.035,.09,min(fract(b.x),fract(b.y)));c=mix(vec3(.20,.18,.19),vec3(.09,.10,.13),mortar*.7);c*=.67+.33*noise2(floor(b));}
 }
 float side=abs(p.x);float coping=1.-smoothstep(.014,.024,abs(side-(.23+.90*max(-y,0.))));c=mix(c,vec3(.39,.32,.27),coping*step(y,.14));
 float gate=step(abs(p.x),.23)*step(-.14,y)*step(y,.11);float bars=1.-smoothstep(.025,.08,abs(fract(p.x*21.)-.5));float brace=1.-smoothstep(.008,.016,abs(y-.07+.35*abs(p.x)));c=mix(c,mix(vec3(.035,.06,.075),vec3(.20,.24,.25),max(bars,brace)),gate);
 for(int i=0;i<4;i++){float z=float(i);float w=.25+.12*z;float h=.10+.11*z;float post=1.-smoothstep(.009,.019,abs(side-w));c=mix(c,vec3(.07,.09,.12),post*step(-.14*z,y)*step(y,h));float lamp=length(vec2(side-w,y-h));c+=vec3(.88,.40,.09)*exp(-lamp*30.)*(.86+.14*sin(t+z));c+=vec3(.80,.51,.19)*(1.-smoothstep(.008,.016,lamp));}
 c*=1.-.18*smoothstep(.5,1.8,length(p));color=vec4(clamp(c,0.,1.),1.);
}
