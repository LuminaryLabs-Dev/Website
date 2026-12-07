// Brass pneumatic dispatch panel with moving capsules in glass tubes.
float pdBox(vec2 p,vec2 b){vec2 q=abs(p)-b;return length(max(q,0.))+min(max(q.x,q.y),0.);}
float pdMask(float d,float a){return 1.-smoothstep(-a,a,d);}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float aa=2./min(uResolution.x,uResolution.y),t=uTime;float fit=max(1.,1.7*min(1.,uResolution.y/uResolution.x));p*=fit;aa*=fit;
 vec3 c=vec3(.075,.12,.13)+.025*noise2(p*90.);
 float panel=pdMask(pdBox(p,vec2(1.56,.92))-.035,aa);c=mix(c,vec3(.19,.24,.24)+.04*noise2(p*6.),panel);
 for(int i=0;i<3;i++){float k=float(i),y=(k-1.)*.53;vec2 q=p-vec2(0.,y);float d=pdBox(q,vec2(1.34,.16));c=mix(c,vec3(.38,.25,.12),pdMask(d-.04,aa));c=mix(c,vec3(.10,.23,.25),pdMask(d,aa));
 float theta=t*.55+k*2.;float x=1.06*sin(theta);float flow=exp(-abs(q.x-x)*5.)*(.5+.5*sin(q.x*29.-t*3.));c+=vec3(.035,.10,.11)*flow*pdMask(d,aa);vec2 z=q-vec2(x,0.);float capsule=pdBox(z,vec2(.17,.08))-.04;c=mix(c,mix(vec3(.33,.18,.06),vec3(.94,.74,.34),exp(-pow((z.y-.025)/.07,2.))),pdMask(capsule,aa));c=mix(c,vec3(.70,.52,.25),pdMask(pdBox(z,vec2(.105,.065)),aa));
 float seam=1.-smoothstep(.008,.016,abs(abs(z.x)-.13));c=mix(c,vec3(.24,.13,.06),seam*pdMask(capsule,aa));
 for(int j=-1;j<=1;j+=2){float e=float(j);vec2 end=q-vec2(e*1.33,0.);c=mix(c,vec3(.53,.35,.16),pdMask(pdBox(end,vec2(.07,.18)),aa));float screw=length(end-vec2(0.,.13));c=mix(c,vec3(.18,.14,.09),pdMask(screw-.021,aa));}
 float pilot=length(q-vec2(-1.43,.19));c=mix(c,mix(vec3(.30,.11,.045),vec3(.95,.65,.20),.5+.5*cos(theta)),pdMask(pilot-.027,aa));
 float rim=1.-smoothstep(.003,.02,abs(abs(q.y)-.125));c+=vec3(.1,.16,.16)*rim*pdMask(d,aa);}
 for(int j=-1;j<=1;j+=2)for(int l=-1;l<=1;l+=2){vec2 r=p-vec2(float(j)*1.48,float(l)*.84);c=mix(c,vec3(.56,.49,.29),pdMask(length(r)-.034,aa));c=mix(c,vec3(.14,.14,.12),pdMask(pdBox(r,vec2(.021,.004)),aa));}
 float bezel=abs(pdBox(p,vec2(1.51,.87)));c=mix(c,vec3(.34,.28,.17),1.-smoothstep(.006,.018,bezel));c*=1.-.18*smoothstep(.4,1.9,length(p));color=vec4(c,1.);
}
