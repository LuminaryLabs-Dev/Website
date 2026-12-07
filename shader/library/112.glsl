void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float t=uTime*.35;vec3 c=vec3(.12,.084,.057)+.055*fb(p*6.)+.015*noise2(pixel*.7);float aa=2./min(uResolution.x,uResolution.y);
 float u=p.x+.027*sin(p.y*4.+t)*(1.-smoothstep(-.5,.76,p.y));float cell=floor(u*5.+.5),x=u-cell/5.;float h=h2(vec2(cell,1.));float end=-.44-.40*h;
 float cord=(1.-smoothstep(.014,.014+aa,abs(x)))*smoothstep(end,end+aa,p.y)*(1.-smoothstep(.76,.76+aa,p.y));
 vec3 yarn=mix(vec3(.62,.28,.12),vec3(.19,.45,.44),h);float freq=mix(85.,145.,uQuality);float rib=.85+.15*sin(p.y*freq+x*100.);yarn*=.55+.55*sqrt(max(0.,1.-pow(abs(x)/.019,2.)));
 float sh=(1.-smoothstep(.025,.075,abs(x-.027)))*smoothstep(end,end+.035,p.y)*(1.-smoothstep(.76,.78,p.y));c*=1.-.30*sh;c=mix(c,yarn*rib,cord);float k=abs(fract((p.y+.9)*4.+h)-.5);float knot=length(vec2(x*28.,k*4.));float mask=(1.-smoothstep(.80,1.,knot))*smoothstep(end,end+.03,p.y)*(1.-smoothstep(.60,.64,p.y));float ridge=.70+.30*sin(p.y*freq+x*110.);c=mix(c,yarn*ridge*(1.+.45*(1.-knot)),mask);
 float header=1.-smoothstep(.032,.032+aa,abs(p.y-.76));c=mix(c,vec3(.44,.29,.14)*(.65+.35*sin(p.x*freq+p.y*80.))*(.6+.4*sqrt(max(0.,1.-pow(abs(p.y-.76)/.034,2.)))),header);color=vec4(clamp(c,0.,1.),1.);
}
