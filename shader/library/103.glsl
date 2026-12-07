// Benthic Snow — depth-ordered integration of drifting particles and attenuation.
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float t=uTime*.22;vec3 sum=vec3(0.);float tr=1.;
 for(int i=0;i<16;i++){if(i>=12&&uQuality<.5)break;float z=.18+float(i)*.19;vec2 q=p*(1.4+z*1.3)+vec2(.12*sin(z*2.+t),t*.32+z*5.);vec2 grid=q*(4.+z);vec2 f=fract(grid)-.5;float rnd=h2(floor(grid)+float(i)*17.);f-=.28*vec2(sin(rnd*80.),cos(rnd*90.));float rad=.045+.12*rnd;float flake=exp(-dot(f,f)/(rad*rad))*step(.94,rnd);float shaft=exp(-pow(abs(p.x+.24*p.y-.14*sin(z+t*.3))*2.8,2.))*smoothstep(-.9,1.,p.y); shaft+=.28*exp(-pow(abs(p.x-.42+.48*p.y)*5.,2.))*smoothstep(-.6,1.,p.y);float density=.022+.025*noise2(q+z);vec3 glow=mix(vec3(.08,.28,.48),vec3(.48,.86,.82),sat(shaft))*flake*(.35+2.4*shaft)*exp(-z*.45);sum+=tr*(vec3(.015,.07,.11)*density*(.6+shaft*2.)+glow);tr*=exp(-density);}
 float ray=exp(-pow(abs(p.x+.24*p.y)*2.5,2.))*smoothstep(-.8,1.2,p.y);vec3 bg=vec3(.002,.008,.025)+vec3(.016,.08,.095)*ray;color=vec4(tone(bg*tr+sum),1.);
}
