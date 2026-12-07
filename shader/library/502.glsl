// Original stylized knotted-cord archive, no claim to decode historical quipu.
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float aa=2./min(uResolution.x,uResolution.y); vec3 c=vec3(.065,.038,.025)+vec3(.10,.065,.035)*exp(-dot(p,p)*.55);
 p*=.92;float ytop=.68;float dx=abs(p.x);float rope=abs(p.y-ytop+.055*cos(p.x*2.));c=mix(c,vec3(.75,.49,.23)*(.72+.28*cos(p.x*180.+rope*140.)),(1.-smoothstep(.025,.025+aa,rope))*(1.-smoothstep(.86,.89,dx)));
 for(int i=0;i<11;i++){float j=float(i),x=(j-5.)*.153;float len=.76+.43*h2(vec2(j,9.));float y=ytop-.055*cos(x*2.)-p.y;float sway=.035*sin(uTime*.7+j*.7)*pow(sat(y/len),2.);vec2 q=vec2(p.x-x-sway,y);float width=.016;float d=abs(q.x);float visible=step(0.,y)*step(y,len);vec3 fiber=mix(vec3(.67,.24,.12),vec3(.83,.66,.35),h2(vec2(j,3.)));fiber=mix(fiber,vec3(.17,.46,.45),step(.73,h2(vec2(j,11.))));
 float ridge=.76+.24*cos(q.x*260.+y*150.);float light=.55+.45*sqrt(max(0.,1.-pow(d/width,2.)));c*=1.-.35*visible*(1.-smoothstep(.016,.05,abs(q.x-.022)));c=mix(c,fiber*light*ridge,visible*(1.-smoothstep(width,width+aa,d)));
 if(mod(j,3.)==1.&&y>.31&&y<.69){float bend=.14*(y-.31);float branch=abs(q.x-bend);c=mix(c,fiber*.75*(.75+.25*cos(y*155.+q.x*240.)),1.-smoothstep(.009,.009+aa,branch));}for(int k=0;k<5;k++){float f=float(k),cy=.18+f*.13+.04*h2(vec2(j,f));if(cy<len-.06&&h2(vec2(j+12.,f))>.24){vec2 z=q-vec2(0,cy);float knot=length(z/vec2(1.,.68));float shading=.40+.60*sqrt(max(0.,1.-pow(knot/.037,2.)));c=mix(c,fiber*shading*(.8+.2*cos(z.x*200.+z.y*180.)),1.-smoothstep(.037,.037+aa,knot));c*=1.-.4*exp(-((z.y-.018)*110.)*((z.y-.018)*110.))*(1.-smoothstep(.024,.04,abs(z.x)));}}
 } c+=vec3(.022)*noise2(pixel*.6);c+=vec3(.035,.022,.01)*noise2(p*22.);c*=.75+.25*exp(-dot(p,p)*.35);color=vec4(clamp(c,0.,1.),1.);
}
