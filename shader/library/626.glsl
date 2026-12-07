// Nematic director field observed through crossed polarizers; illustrative retardance.
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float t=uTime*.19;
 vec2 a=p-vec2(-.47+.12*sin(t),.19),b=p-vec2(.46,-.21+.12*cos(t)),c=p-vec2(.03,.55),d=p-vec2(-.08,-.62);
 float theta=.5*(atan(a.y,a.x+1e-7)-atan(b.y,b.x+1e-7)+atan(c.y,c.x+1e-7)-atan(d.y,d.x+1e-7))+.25*sin(t)+.16*sin(p.x*3.+p.y*4.);
 float delay=2.1+1.1*sin(3.*p.x+2.*p.y+t)+.30*sin(8.*p.y-3.*p.x+2.*fb(p*3.));
 float x=sin(2.*theta);float ext=x*x;vec3 wave=sin(delay*vec3(1.,1.23,1.49));vec3 interference=wave*wave;
 float texture=0.965+.035*noise2(p*175.);float fade=exp(-.065*dot(p,p));
 vec3 col=vec3(.009,.013,.024)+ext*interference*vec3(.98,.86,.96)*texture*fade;
 float core=min(min(length(a),length(b)),min(length(c),length(d)));col=mix(vec3(.016,.023,.03),col,smoothstep(.006,.025,core));
 color=vec4(pow(clamp(col,0.,1.),vec3(.78)),1.);
}
