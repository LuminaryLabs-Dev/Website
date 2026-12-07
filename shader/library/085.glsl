// Pollen Drift: analytic windborne grains with depth-layered focus.
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float t=uTime*.18;vec3 c=mix(vec3(.025,.055,.045),vec3(.08,.15,.075),sat(p.y*.5+.5));c+=.022*fb(p*2.);c+=.06*exp(-dot(p-vec2(-.7,.6),p-vec2(-.7,.6))*2.);
 for(int layer=0;layer<4;layer++){float z=float(layer),scale=3.+z*2.5;vec2 q=p*scale+vec2(t*(.6+z*.23),-.45*t);q.y+=.25*sin(q.x*1.5+t+z);vec2 cell=floor(q),f=fract(q);for(int j=-1;j<=1;j++)for(int i=-1;i<=1;i++){vec2 d=vec2(i,j),id=cell+d;vec2 center=d+vec2(h2(id+z),h2(id+z+17.));float r=length(f-center);float grain=exp(-r*r*(42.+z*65.));float halo=exp(-r*r*(12.+z*10.));float life=smoothstep(.42,.78,h2(id+z+33.));if(layer==3&&uQuality<.5)continue;c+=(grain*.85+halo*.07)*vec3(.77,.43,.085)*life*(.65+z*.12);}}
 color=vec4(tone(c),1.);
}
