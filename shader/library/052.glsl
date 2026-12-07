void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel),q=rot(.18)*p*17.;q+=vec2(.7*sin(p.y*3.+uTime*.28),.7*cos(p.x*3.+uTime*.28));
 vec2 cell=floor(q),f=fract(q)-.5;float over=mod(cell.x+cell.y,2.);
 float z=mix(f.x,f.y,over),along=mix(f.y,f.x,over),radius=z/.44,height=sqrt(max(0.,1.-radius*radius));
 vec2 motif=abs(fract(cell/14.+.5)-.5);float diamond=motif.x+motif.y;
 vec3 a=mix(vec3(.055,.22,.23),vec3(.78,.52,.20),1.-smoothstep(.21,.36,diamond));
 vec3 b=mix(vec3(.09,.17,.22),vec3(.88,.71,.36),1.-smoothstep(.30,.34,diamond));
 float gap=1.-smoothstep(.40,.48,abs(z));float threads=.94+.06*cos(30.*z+2.*sin(6.*along))*max(0.,1.-fwidth(z)*12.);
 float fold=.80+.20*cos(4.*p.y+1.1*sin(p.x*2.)-uTime*.34);
 vec3 c=mix(vec3(.034,.044,.047),mix(a,b,over)*(.37+.70*height)*threads*fold,gap);
 float sheen=pow(height,7.)*(.12+.10*sin(p.x*2.-p.y*3.+uTime*.45));
 color=vec4(clamp(c+sheen*gap,0.,1.),1.);
}
