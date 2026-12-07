// Cartographic Relief — multiscale coastal atlas.
float crHeight(vec2 q){
 vec2 w=vec2(noise2(q*1.15+3.1),noise2(q*1.15-4.7))-.5;
 vec2 r=q+.26*w;
 float broad=fb(r*1.9)+.28*sin(r.x*2.2+sin(r.y*2.7))+.20*cos(r.y*3.1-r.x);
 float rv=2.*noise2(rot(.63)*r*5.7+8.)-1.;
 float ridge=1.-sqrt(rv*rv+.012);
 return broad+.065*(ridge-.5)*smoothstep(.28,.75,broad);
}
// Filter line width in screen pixels rather than height units.
float crInk(float level,float interval,float width){
 float s=level/interval;
 float aa=max(fwidth(s),.0015);
 float d=abs(fract(s+.5)-.5)/aa;
 return (1.-smoothstep(width*.5,width*.5+.8,d))*(1.-smoothstep(.22,.55,aa));
}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);
 // Continuous chart translation; slow cross-track survey motion, no time reset.
 vec2 q=rot(.24+.018*sin(uTime*.055))*p+vec2(.028*uTime,.14*sin(uTime*.12));
 float h=crHeight(q),dh=max(fwidth(h),.00001),land=smoothstep(.33-dh*.5,.33+dh*.5,h);
 float alt=clamp((h-.33)/.72,0.,1.),depth=clamp((.33-h)/.58,0.,1.);
 vec3 sea=mix(vec3(.49,.73,.69),vec3(.055,.24,.33),pow(depth,.68));
 vec3 soil=mix(mix(vec3(.94,.88,.70),vec3(.81,.65,.43),smoothstep(.05,.55,alt)),vec3(.61,.38,.23),smoothstep(.45,1.,alt));
 // Hillshade from the same elevation field as the contour geometry.
 vec2 slope=vec2(dFdx(h),dFdy(h))*.5*min(uResolution.x,uResolution.y);
 vec3 n=normalize(vec3(-slope*.52,1.));
 float illumination=dot(n,normalize(vec3(-.65,.58,.67)));
 float relief=clamp(.81+.34*illumination,.54,1.13);
 soil*=relief;
 sea*=mix(.85,1.08,smoothstep(-.45,.8,illumination));
 float shelfDistance=(h-.33)/.055;
 float shelf=exp(-shelfDistance*shelfDistance);
 sea=mix(sea,vec3(.53,.73,.68),shelf*.55);
 vec3 c=mix(sea,soil,land);
 float l=(h-.33)*18.;
 float minor=mix(crInk((h-.33)*13.,1.,.45),crInk(l,1.,.55),land);
 float major=mix(crInk((h-.33)*13.,5.,1.1),crInk(l,5.,1.35),land);
 c=mix(c,mix(vec3(.04,.22,.26),vec3(.29,.19,.12),land),max(minor*mix(.36,.62,land),major*.78));
 float shore=1.-smoothstep(.45,1.45,abs(h-.33)/dh);
 float coastal=1.-smoothstep(.6,1.8,abs(h-.315)/dh);
 c=mix(c,vec3(.75,.85,.73),coastal*(1.-land)*.65);
 c=mix(c,vec3(.12,.18,.16),shore*.92);
 float grid=max(crInk(q.x*.8,1.,.50),crInk(q.y*.8,1.,.50));
 c=mix(c,vec3(.42,.38,.30),grid*.19);
 float fine=noise2(pixel*.72),paper=mix(.5,noise2(q*80.),clamp(uQuality,0.,1.));
 c*=.97+.045*fine+.035*paper;
 // Subtle engraved hatching on the shaded steep slopes, subordinate to contours.
 float hatch=crInk((q.x+q.y*.72)*32.,1.,.35);
 c=mix(c,vec3(.29,.22,.14),land*hatch*.10*smoothstep(.25,.75,1.-illumination)*smoothstep(.4,1.3,length(slope)));
 color=vec4(clamp(c,0.,1.),1.);
}
