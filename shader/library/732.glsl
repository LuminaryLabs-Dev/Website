// Anodic Color Chronicle: qualitative three-wavelength thin-film interference, not calibrated oxide chemistry.
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float cycle=.5-.5*cos(2.*PI*uTime/uDuration);vec2 q=rot(-.09)*p;
 float aspect=uResolution.x/uResolution.y;float halfW=min(1.15,max(1.,aspect)*.76);vec2 z=q/vec2(halfW,.70);float plate=max(abs(z.x),abs(z.y));vec3 col=mix(vec3(.025,.03,.043),vec3(.08,.11,.13),exp(-dot(p,p)*.7));
 float mask=1.-smoothstep(1.,1.012,plate);float grad=sat(z.x*.5+.5);
 float front=smoothstep(grad-.10,grad+.10,cycle);
 float d=8.+front*(25.+cycle*(35.+grad*240.));vec3 lambda=vec3(650.,535.,450.);
 float grain=noise2(q*vec2(150.,5.));float angle=.94+.035*sin(z.y*6.);
 vec3 film=.5+.5*cos(4.*PI*2.15*d*angle/lambda+vec3(.5,1.,1.5));
 vec3 metal=mix(vec3(.37,.40,.43),film,.84*front+.06)*(.78+.22*grain);
 metal+=vec3(.23)*exp(-25.*(z.y+.30*z.x)*(z.y+.30*z.x));
 metal+=vec3(.14,.10,.045)*exp(-1444.*(grad-cycle)*(grad-cycle))*front;
 float bevel=smoothstep(.93,1.,plate);metal=mix(metal,vec3(.42,.43,.45),bevel*.8);
 float marks=1.-smoothstep(.012,.023,abs(fract(grad*12.)-.5));metal=mix(metal,vec3(.85),marks*step(.87,abs(z.y))*.65);
 col=mix(col,metal,mask);float bar=(1.-smoothstep(.014,.022,abs(p.y+.86)))*(1.-smoothstep(halfW,halfW+.01,abs(p.x)));col=mix(col,vec3(.22,.26,.28),bar);col=mix(col,vec3(.87,.60,.27),bar*step((p.x/halfW+1.)*.5,cycle));
 color=vec4(col,1.);
}
