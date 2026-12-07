// Original procedural mushroom spore-print illustration, not a biological simulation.
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);p*=.88;float t=uTime*.25,r=length(p),a=atan(p.y,p.x+.000001);float aa=2./min(uResolution.x,uResolution.y);
 float n=fb(p*8.),grain=noise2(p*180.);float edge=.77+.035*sin(a*9.)+.025*sin(a*17.);
 float phase=a*64.+3.*sin(r*10.+a*5.);float ribFade=1.-smoothstep(1.0,3.0,fwidth(phase));float ribs=mix(.18,pow(.5+.5*cos(phase),4.),ribFade);
 float branchPhase=a*128.+4.*sin(r*8.+a*7.);float branches=mix(.1,pow(.5+.5*cos(branchPhase),9.),1.-smoothstep(1.,3.,fwidth(branchPhase)));
 float mask=(1.-smoothstep(edge-.04,edge+.025,r))*smoothstep(.11,.20,r);
 float deposit=mask*(.10+.68*ribs+.20*branches*smoothstep(.37,.6,r))*(.40+.70*n);
 float arrival=.58+.42*smoothstep(-.12,.20,.48+.50*sin(t)-r);deposit*=arrival;deposit*=.78+.40*grain;
 vec3 c=vec3(.89,.83,.72)*(.87+.12*n+.05*grain);c=mix(c,vec3(.24,.085,.035),sat(deposit));
 c=mix(c,vec3(.37,.25,.15),.2*exp(-abs(r-.13)*36.));
 float dust=step(.92,h2(floor(p*210.)))*exp(-pow((r-edge)/.11,2.));c=mix(c,vec3(.39,.19,.09),dust*.55);c*=1.-.13*smoothstep(.75,1.85,length(p));color=vec4(clamp(c,0.,1.),1.);
}
