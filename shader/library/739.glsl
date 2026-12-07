// Opposite signed lobes glow in a rotating molecular-orbital-inspired volume.
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);vec3 ro=vec3(0,0,-3.4),rd=normalize(vec3(p*.45,1.));float t=uTime*.35;
 vec3 acc=vec3(0.);float tr=1.;int n=uQuality<.5?40:64;float ds=3.4/float(n);
 for(int i=0;i<64;i++){if(i>=n)break;vec3 q=ro+rd*(1.7+(float(i)+.5)*ds);q.xz=rot(t)*q.xz;q.xy=rot(.36)*q.xy;float r=length(q);float psi=(q.x*q.x-q.y*q.y)*exp(-2.5*r*r);float ap=abs(psi);float shell=exp(-pow(abs(ap-.052)*180.,2.))*smoothstep(.016,.042,ap);float den=44.*psi*psi+shell*.95;float a=1.-exp(-den*ds);vec3 hue=psi>0.?vec3(.025,1.3,3.2):vec3(3.4,.44,.07);acc+=tr*a*hue;tr*=1.-a;}
 float r=length(p);vec3 bg=vec3(.002,.005,.012)+.008*exp(-r*r);float halo=exp(-pow(abs(r-.91)*160.,2.));float ticks=pow(.5+.5*cos(atan(p.y,p.x+1e-6)*36.),24.);bg+=halo*vec3(.018,.055,.065)*(1.+ticks);color=vec4(tone(acc+tr*bg),1.);
}
