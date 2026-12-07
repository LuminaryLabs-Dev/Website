// Balloon Passage — original 32-second ascent, crossing, and return.
float bpMask(float d,float aa){return 1.-smoothstep(-aa,aa,d);}
float bpBox(vec2 p,vec2 b){vec2 q=abs(p)-b;return length(max(q,0.))+min(max(q.x,q.y),0.);}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float aa=2./min(uResolution.x,uResolution.y);float t=fract(uTime/max(1.,uDuration));float lift=smoothstep(.05,.43,t)*(1.-smoothstep(.57,.96,t));float day=.5-.5*cos(2.*PI*t);
 vec3 top=mix(vec3(.15,.30,.48),vec3(.16,.39,.65),day);vec3 bottom=mix(vec3(.99,.67,.39),vec3(.78,.86,.80),day);vec3 c=mix(bottom,top,sat(p.y*.5+.5));
 float sun=length(p-vec2(-.57,.47+.12*lift));c+=vec3(.18,.09,.015)*exp(-sun*4.);c+=vec3(.12,.055,.01)*exp(-sun*sun*8.);c=mix(c,vec3(1.,.86,.58),bpMask(sun-.18,aa));
 for(int j=0;j<6;j++){float k=float(j);float x=(k-2.5)*.66+.11*sin(2.*PI*t+k);float y=.18+.19*sin(k*4.7)-.14*lift;vec2 z=p-vec2(x,y);float d=length(z/vec2(1.7,.64))-.18;d=min(d,length((z-vec2(.13,.075))/vec2(1.,.8))-.135);d=min(d,length((z+vec2(.13,-.025))/vec2(1.1,.66))-.12);vec3 cloud=mix(vec3(.68,.49,.52),vec3(.98,.82,.68),sat(z.y*4.+.5));cloud=mix(cloud,vec3(.93,.94,.90),day*.55);c=mix(c,cloud,bpMask(d,aa*2.)*.76);}
 for(int i=0;i<3;i++){float k=float(i);float h=-.39-.17*k-.47*lift+.13*sin(p.x*(2.+k)+k)+.05*sin(p.x*(5.+k*2.)-k)+.035*noise2(vec2(p.x*13.,k*5.));vec3 land=mix(vec3(.36,.42,.53),vec3(.095,.25,.23),k*.5);land*=.84+.16*sat(.5+(p.y-h)*2.);c=mix(c,land,bpMask(p.y-h,aa));if(i==2){float g=p.x*17.;float xx=fract(g)-.5;float r=h2(vec2(floor(g),8.));float ht=.035+.075*r;float y=p.y-h;float tree=max(abs(xx)-(.23*(1.-sat(y/ht))),max(-y,y-ht));c=mix(c,vec3(.065,.16,.15),bpMask(tree,aa*8.));}}
 vec2 q=p-vec2(.24*sin(2.*PI*t),.04+.25*lift);q/=mix(.86,1.1,smoothstep(.02,.22,lift));
 float yy=q.y+.02;float width=.31*sqrt(max(0.,1.-pow((yy-.08)/.39,2.)))*(.78+.22*smoothstep(-.25,.16,yy));float hull=max(abs(q.x)-width,abs(yy-.08)-.39);
 float u=q.x/max(width,.015);vec3 red=vec3(.66,.16,.12),cream=vec3(.98,.75,.40);float band=.5+.5*cos(5.*asin(clamp(u,-1.,1.)));vec3 fabric=mix(red,cream,smoothstep(.42,.58,band));fabric*=.44+.56*sqrt(max(0.,1.-u*u));float seam=exp(-abs(sin(5.*asin(clamp(u,-1.,1.))))*25.);fabric*=1.-.22*seam;fabric*=.93+.07*noise2(q*160.);float equator=exp(-abs(yy-.09)*95.);fabric*=1.-.13*equator;fabric+=vec3(.14,.11,.08)*exp(-pow((q.x+.12)*10.,2.));c=mix(c,fabric,bpMask(hull,aa));
 for(int j=0;j<2;j++){float s=float(j)*2.-1.;c=mix(c,vec3(.23,.16,.10),bpMask(seg(q,vec2(s*.085,-.27),vec2(s*.055,-.48))-.005,aa));}
 float basket=bpBox(q-vec2(0,-.51),vec2(.071,.055));vec3 wicker=vec3(.43,.25,.11)+vec3(.10,.07,.03)*sin(q.x*180.)*sin(q.y*160.);c=mix(c,wicker,bpMask(basket,aa));float rim=bpMask(bpBox(q-vec2(0,-.459),vec2(.078,.012)),aa);c=mix(c,vec3(.28,.15,.08),rim);float flame=bpMask(length((q-vec2(0,-.34))/vec2(.5,1.3))-.028,aa);c=mix(c,vec3(1.,.65,.16),flame*(.55+.45*sin(2.*PI*t*12.)*sin(2.*PI*t*12.)));
 c+=vec3(.012,.009,.006)*(h2(floor(pixel))-.5);c*=.94+.06*exp(-dot(p,p)*.28);color=vec4(clamp(c,0.,1.),1.);
}
