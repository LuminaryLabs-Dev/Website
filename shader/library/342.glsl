// Rotating-frame effective potential of a circular restricted three-body system.
float potential(vec2 p){float mu=.18;return .5*dot(p,p)+(1.-mu)/max(length(p+vec2(mu,0)),.025)+mu/max(length(p-vec2(1.-mu,0)),.025);}
float mark(vec2 p,vec2 a){float d=length(p-a);return exp(-abs(d-.025)*180.)+exp(-d*d*1500.)*.5;}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 q=uvp(pixel),p=q*1.14+vec2(.28,0.);float v=potential(p),r=length(q);float z=log(max(v-1.,.04));float band=z*7.5;float a=max(fwidth(band),.01);float line=(1.-smoothstep(.035,.035+min(a,.35),abs(fract(band+.5)-.5)))*(1.-smoothstep(.3,.65,a));
 vec3 c=mix(vec3(.006,.014,.028),vec3(.021,.12,.15),sat((v-1.4)*.48));c+=line*mix(vec3(.018,.25,.36),vec3(1.15,.53,.12),pow(.5+.5*cos(band*.8-uTime*.7),9.));
 float d1=length(p+vec2(.18,0)),d2=length(p-vec2(.82,0));float aa=2.3/min(uResolution.x,uResolution.y);vec2 d=p+vec2(.18,0);vec3 n=normalize(vec3(d/.13,sqrt(max(0.,1.-dot(d,d)/(.13*.13))))+vec3(0,0,.00001));c=mix(c,vec3(.85,.44,.12)*(.28+.72*sat(dot(n,normalize(vec3(-.6,.8,1.)))))+vec3(.6,.2,.02)*exp(-d1*12.),1.-smoothstep(.13-aa,.13+aa,d1));d=p-vec2(.82,0);n=normalize(vec3(d/.075,sqrt(max(0.,1.-dot(d,d)/(.075*.075))))+vec3(0,0,.00001));c=mix(c,vec3(.13,.65,.9)*(.3+.7*sat(dot(n,normalize(vec3(-.6,.8,1.))))),1.-smoothstep(.075-aa,.075+aa,d2));
 c+=vec3(.75,.46,.12)*(mark(p,vec2(.32,.866))+mark(p,vec2(.32,-.866)));float saddle=potential(vec2(.465,0.));float separatrix=abs(v-saddle);float sw=max(fwidth(v),.002);c+=vec3(.9,.38,.08)*exp(-separatrix/max(sw*1.2,.007))*.30; c+=vec3(.06,.13,.17)*exp(-abs(p.y)*170.)*.5;c*=.65+.35*exp(-r*r*.25);color=vec4(tone(c),1.);
}
