// A banded gas giant: latitude-dependent differential rotation, analytic sphere projection.
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel); float r=length(p),t=uTime*.12;vec3 c=vec3(.009,.014,.032)+vec3(.17,.22,.30)*star(p*65.);
 float R=.80; if(r<R){vec2 q=p/R;vec3 n=vec3(q,sqrt(max(0.,1.-dot(q,q))));n.xy=rot(-.23)*n.xy;float lat=asin(n.y),lon=atan(n.x,n.z);float a=lon+t*(.55+.35*cos(lat*6.));vec2 f=vec2(a*2.8,lat*13.);float w=fb(f);float band=.5+.5*sin(lat*24.+w*4.5+.7*sin(a*4.));vec3 lo=vec3(.32,.13,.09),hi=vec3(.94,.72,.47);vec3 base=mix(lo,hi,band);base=mix(base,vec3(.68,.34,.19),smoothstep(.42,.8,w)*.55);vec2 storm=vec2((a+.35)*1.8,(lat+.22)*5.);float sd=length(storm);float sw=atan(storm.y,storm.x+1e-6);float vortex=exp(-sd*sd*3.)*(.5+.5*sin(16.*sd-2.*sw));base=mix(base,vec3(.86,.36,.21),vortex*.80);base*=.87+.22*noise2(vec2(a*27.,lat*90.));float light=max(0.,dot(n,normalize(vec3(-.65,.35,.8))));c=base*(.24+.76*light);c+=vec3(.33,.18,.07)*pow(1.-n.z,3.)*light;}
 c+=vec3(.20,.32,.49)*exp(-abs(r-R)*65.)*.28*(.55+.45*sat(-p.x/R)); color=vec4(clamp(c,0.,1.),1.);
}
