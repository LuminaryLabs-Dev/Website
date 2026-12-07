// Equal-length parallelogram linkage: midpoint P drives Q=2P about fixed pivot O.
float lineMask(float d,float r,float aa){return 1.-smoothstep(r,r+aa,d);}
void mainImage(out vec4 color,in vec2 px){
 vec2 p=uvp(px)*1.15,o=vec2(-.69,-.44);float t=uTime*.55,aa=2./min(uResolution.x,uResolution.y);vec2 P=vec2(.48,.30)+vec2(.16*cos(t),.115*sin(t));float L=.47;
 vec2 A=.5*P+normalize(vec2(-P.y,P.x))*sqrt(max(0.,L*L-.25*dot(P,P))),B=2.*A,D=A+P,Q=2.*P;
 vec2 q=p-o;vec3 c=vec3(.83,.79,.69)+.025*noise2(p*130.);vec2 gr=abs(fract(p*10.)-.5);c-=.065*smoothstep(.46,.49,max(gr.x,gr.y));
 float ellipse=abs(length((q-vec2(.96,.60))/vec2(.32,.23))-1.)*.23;
 c=mix(c,vec3(.07,.25,.42),lineMask(ellipse,.006,aa));float inputTrace=abs(length((q-vec2(.48,.30))/vec2(.16,.115))-1.)*.115;c=mix(c,vec3(.37,.36,.30),lineMask(inputTrace,.003,aa));
 float lines=min(min(seg(q,vec2(0),B),seg(q,B,Q)),min(seg(q,A,P),seg(q,P,D)));
 float shadow=min(min(seg(q+vec2(-.018,.023),vec2(0),B),seg(q+vec2(-.018,.023),B,Q)),min(seg(q+vec2(-.018,.023),A,P),seg(q+vec2(-.018,.023),P,D)));c*=1.-.16*lineMask(shadow,.045,aa);c=mix(c,vec3(.26,.20,.13),lineMask(lines,.031,aa));c=mix(c,vec3(.70,.44,.19),lineMask(lines,.024,aa));c+=vec3(.16,.12,.08)*exp(-abs(lines-.014)*110.);
 float joints=min(min(length(q),length(q-A)),min(length(q-B),length(q-D)));joints=min(joints,min(length(q-P),length(q-Q)));
 c=mix(c,vec3(.19,.16,.12),lineMask(joints,.041,aa));c=mix(c,vec3(.92,.78,.44),lineMask(joints,.024,aa));c=mix(c,vec3(.06,.22,.39),lineMask(length(q-Q),.016,aa));
 color=vec4(clamp(c,0.,1.),1.);
}
