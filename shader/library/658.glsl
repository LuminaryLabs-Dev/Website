// Ferroelastic twin domains, illustrative stress-controlled optical contrast.
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float aa=2./min(uResolution.x,uResolution.y);vec2 q=rot(.18)*p;float t=uTime*.32;
 float edge=max(abs(q.x)*.83+abs(q.y)*.53,abs(q.y)*1.18);float specimen=1.-smoothstep(.76-aa,.76+aa,edge);
 float branch=abs(q.y+.14*sin(q.x*5.));float bend=.09*sin(q.y*4.+t)+.020*sin(q.y*19.)+.46*branch+.035*sin(t*1.3);
 float stripe=sin((q.x+bend)*42.+.8*sin(q.y*7.));float variant=smoothstep(-.12,.12,stripe);
 float sub=sin((q.y-.18*q.x)*31.+2.*sin(q.x*8.));float seam=exp(-abs(q.y+.14*sin(q.x*5.))*48.);
 float sheen=.55+.30*cos(t+variant*2.5+q.y*3.);float grain=fb(q*43.);
 vec3 c=mix(vec3(.035,.39,.46),vec3(.97,.54,.16),variant)*sheen;
 c+=.18*vec3(.65,.86,1.)*exp(-12.*abs(stripe));c*=.80+.12*sub+.18*grain;c+=seam*vec3(.28,.21,.12);c*=.86+.14*(1.-smoothstep(.62,.76,edge));
 c+=.18*exp(-(25.*(q.x+.23+q.y*.2)*(q.x+.23+q.y*.2)))*vec3(.8,.85,1.);
 vec3 bg=vec3(.025,.030,.045)+.035*exp(-dot(p,p));
 float rim=exp(-abs(edge-.76)*180.);color=vec4(mix(bg,c,specimen)+rim*vec3(.21,.27,.29),1.);
}
