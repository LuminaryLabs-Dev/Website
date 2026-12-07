// Moth Scale Mosaic — staggered pigmented, anisotropic scales in a macro view.
void mainImage(out vec4 color,in vec2 px){
 vec2 p=uvp(px);float t=uTime*.27;vec2 q=p*vec2(14.,11.);q.x+=.42*sin(p.y*2.)+.11*sin(p.y*8.);q.y+=.55*sin(p.x*2.7);float row=floor(q.y);q.x+=mod(row,2.)*.5;vec2 cell=floor(q),f=fract(q)-vec2(.5,.48);
 float d=length(f/vec2(.49,.53));float mask=1.-smoothstep(.91,1.02,d);float rim=exp(-abs(d-.91)*18.);float rand=h2(cell);float pigment=.5+.5*sin(p.x*5.+3.*sin(p.y*2.5)+.38*rand+.45*fb(p*3.));
 vec3 base=mix(vec3(.045,.11,.14),vec3(.51,.20,.08),smoothstep(.2,.8,pigment));base=mix(base,vec3(.81,.66,.29),smoothstep(.78,.99,pigment)*.75);float ridge=pow(.5+.5*cos(f.x*53.+f.y*5.),5.)*smoothstep(.03,.10,1.-d);float lit=.72+.28*max(0.,cos(f.x*2.5+t));vec3 c=vec3(.035,.019,.022);c=mix(c,base*(.75+.25*rand)*lit,mask);c+=vec3(.23,.20,.12)*ridge*mask*lit;c+=vec3(.13,.34,.38)*pow(max(0.,cos(3.*f.x+t+p.y)),10.)*mask;c+=rim*vec3(.12,.085,.045)*(.6+.4*rand);c*=.75+.25*exp(-dot(p,p)*.28);color=vec4(clamp(c,0.,1.),1.);
}
