float flapSeg(vec2 p,vec2 a,vec2 b){return 1.-smoothstep(.035,.055,seg(p,a,b));}
float digit(vec2 p,float n){
 float mask=0.;float a=step(.5,abs(n-1.))*step(.5,abs(n-4.));float b=step(.5,abs(n-5.))*step(.5,abs(n-6.));float cc=step(.5,abs(n-2.));float d=a*step(.5,abs(n-7.));float e=(1.-step(.5,mod(n,2.)))*step(.5,abs(n-4.));float f=step(.5,abs(n-1.))*step(.5,abs(n-2.))*step(.5,abs(n-3.))*step(.5,abs(n-7.));float g=step(.5,abs(n))*step(.5,abs(n-1.))*step(.5,abs(n-7.));
 mask=max(mask,a*flapSeg(p,vec2(-.18,.32),vec2(.18,.32)));mask=max(mask,b*flapSeg(p,vec2(.23,.04),vec2(.23,.28)));mask=max(mask,cc*flapSeg(p,vec2(.23,-.28),vec2(.23,-.04)));mask=max(mask,d*flapSeg(p,vec2(-.18,-.32),vec2(.18,-.32)));mask=max(mask,e*flapSeg(p,vec2(-.23,-.28),vec2(-.23,-.04)));mask=max(mask,f*flapSeg(p,vec2(-.23,.04),vec2(-.23,.28)));mask=max(mask,g*flapSeg(p,vec2(-.18,0.),vec2(.18,0.)));return mask;
}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel),q=rot(.025*sin(uTime*.12))*p*2.25;vec2 id=floor(q),f=fract(q)-.5;
 float phase=uTime*.53+id.x*.16+id.y*.11,n=mod(floor(phase)+floor(h2(id)*10.),10.);float k=fract(phase),flip=smoothstep(.42,.95,k),next=mod(n+1.,10.);
 float face=1.-smoothstep(.425,.447,max(abs(f.x),abs(f.y)));float top=step(0.,f.y),started=step(.001,flip),ended=step(.999,flip);
 float scale=max(.025,abs(cos(PI*flip))),falling=step(.5,flip);float cover=1.-smoothstep(.42*scale,.42*scale+.012,abs(f.y));
 float side=mix(top,1.-top,falling),flipMask=started*(1.-ended)*side*cover;
 float baseGlyph=digit(f,mix(n,next,max(top*started,ended)));
 float flapGlyph=digit(vec2(f.x,f.y/scale),mix(n,next,falling));float glyph=mix(baseGlyph,flapGlyph,flipMask);
 vec3 dark=vec3(.025,.03,.032),panel=vec3(.08,.10,.11)*(1.+.35*f.y);panel+=vec3(.015,.012,.008)*noise2(pixel*.7);
 panel*=1.-.45*flipMask*(1.-scale);panel+=vec3(.18,.13,.06)*flipMask*(1.-smoothstep(.009,.032,abs(abs(f.y)-.42*scale)));
 vec3 c=mix(dark,panel,face);c=mix(c,vec3(.98,.81,.43)*(.82+.18*top)*(1.-.26*flipMask*(1.-scale)),glyph*face);
 float seam=exp(-abs(f.y)*130.);c*=1.-.88*seam*face;c+=vec3(.10,.08,.045)*face*exp(-abs(abs(f.y)-.407)*140.);
 float vignette=1.-.23*min(1.,dot(p,p)*.24);color=vec4(clamp(c*vignette,0.,1.),1.);
}
