void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float t=fract(uTime/max(uDuration,1.));float phase=2.*PI*t;float x=1.75*cos(phase);float r=length(p),moon=length(p-vec2(x,0.));float sun=1.-smoothstep(.53,.54,r);float cover=1.-smoothstep(.548,.555,moon);float total=exp(-abs(x)*6.);vec3 c=vec3(.008,.015,.033)+star(p*45.)*(.15+.7*total);
 float a=atan(p.y,p.x+1e-8);float rays=.40+.25*sin(a*9.+sin(r*13.))+.25*sin(a*17.-r*8.);float corona=exp(-max(0.,r-.53)*7.)*rays;c+=mix(vec3(1.,.35,.07),vec3(.65,.82,1.),total)*corona*(.65+total*.8);
 c=mix(c,vec3(1.,.65,.18)*(.6+.4*fb(p*13.+vec2(cos(phase),sin(phase))*.4)),sun);c+=vec3(1.,.64,.26)*exp(-abs(r-.535)*120.)*(1.-cover);c=mix(c,vec3(.006,.009,.016)+vec3(.018,.025,.039)*fb((p-vec2(x,0.))*17.),cover);color=vec4(clamp(c,0.,1.),1.);
}
