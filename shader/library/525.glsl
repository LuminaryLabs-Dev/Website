float boxR(vec2 p,vec2 b){return max(abs(p.x)-b.x,abs(p.y)-b.y);}
float fillR(float d){return 1.-smoothstep(0.,.005,d);}
float heatR(float t){return smoothstep(.10,.37,t)*(1.-smoothstep(.56,.84,t));}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel)*.86;float t=fract(uTime/max(uDuration,1.));float heat=heatR(t);float melt=smoothstep(.22,.54,t)*(1.-smoothstep(.92,1.,t));
 vec3 c=mix(vec3(.012,.025,.030),vec3(.065,.115,.112),exp(-dot(p,p)*1.6));
 float board=fillR(boxR(p-vec2(0.,-.48),vec2(.81,.19)));vec3 green=mix(vec3(.015,.085,.058),vec3(.04,.26,.17),sat((p.y+.67)*2.6));green+=.025*noise2(p*100.)+.012*sin(p.x*180.)*sin(p.y*155.);c=mix(c,green,board);
 float layer=fillR(abs(p.y+.49)-.012)*board;c=mix(c,vec3(.51,.28,.075),layer);layer=fillR(abs(p.y+.59)-.006)*board;c=mix(c,vec3(.43,.31,.11),layer);
 float x=abs(p.x);float via=fillR(boxR(vec2(x-.72,p.y+.48),vec2(.025,.16)));c=mix(c,vec3(.67,.37,.10),via*board);c=mix(c,vec3(.08,.06,.032),fillR(boxR(vec2(x-.72,p.y+.48),vec2(.011,.16)))*board);
 float pad=fillR(boxR(vec2(x-.54,p.y+.273),vec2(.24,.022)));c=mix(c,vec3(.82,.49,.14),pad);
 float chip=fillR(boxR(p-vec2(0.,.035),vec2(.43,.20)));vec3 ceramic=vec3(.035,.052,.055)+.08*sat((p.y+.165)*2.5)+.02*noise2(p*100.);c=mix(c,ceramic,chip);
 float terminal=fillR(boxR(vec2(x-.43,p.y+.005),vec2(.115,.20)));vec3 nickel=mix(vec3(.26,.29,.32),vec3(.80,.84,.85),sat((p.y+.20)*2.5));c=mix(c,nickel,terminal);
 float z=sat((.76-x)/.23);float top=mix(-.205+.012*sin(x*120.),-.25+.25*z*z,melt);float solder=fillR(max(max(.34-x,x-.76),max(-.253-p.y,p.y-top)));
 float grain=noise2(p*145.);float stipple=smoothstep(.15,.44,length(fract(p*115.)-.5));grain=mix(grain,1.-stipple,.45);vec3 paste=mix(vec3(.27,.29,.31),vec3(.61,.64,.65),grain);float rim=exp(-abs(p.y-top)*68.);vec3 alloy=mix(vec3(.21,.29,.35),vec3(.64,.76,.83),sat(z*.7+rim*.55));alloy+=rim*vec3(.31,.34,.34)+.17*exp(-pow(abs(z-.40)*7.,2.));alloy=mix(alloy,alloy+vec3(.31,.17,.025),heat*.55);c=mix(c,mix(paste,alloy,melt),solder);
 float topEdge=fillR(abs(p.y-.233)-.004)*step(x,.31);c=mix(c,vec3(.27,.33,.35),topEdge*.7);
 float mark=fillR(boxR(p-vec2(0.,.07),vec2(.12,.012)));c=mix(c,vec3(.30,.36,.36),mark*chip);
 float aura=exp(-7.*dot(p-vec2(0.,-.15),p-vec2(0.,-.15)));c+=vec3(.26,.085,.014)*heat*aura;
 float glow=exp(-35.*dot(vec2(x-.56,p.y+.20),vec2(x-.56,p.y+.20)));c+=glow*heat*vec3(.12,.038,.006);
 float chartX=sat((p.x+.67)/1.34),cy=.43+.19*heatR(chartX);float panel=fillR(boxR(p-vec2(0.,.53),vec2(.72,.16)));c=mix(c,vec3(.022,.039,.043),panel*.85);
 float grid=1.-smoothstep(.001,.004,abs(fract(chartX*12.)-.5)/12.);c+=vec3(.021,.037,.039)*grid*panel*step(.41,p.y)*step(p.y,.67);
 float baseline=fillR(abs(p.y-.41)-.001)*step(abs(p.x),.67);c=mix(c,vec3(.18,.25,.23),baseline*.8);
 float curve=1.-smoothstep(.003,.009,abs(p.y-cy));float done=step(chartX,t);c=mix(c,mix(vec3(.22,.32,.31),mix(vec3(.13,.72,.65),vec3(.98,.45,.10),heatR(chartX)),done),curve*step(abs(p.x),.67));
 vec2 cursor=vec2(-.67+1.34*t,.43+.19*heat);float point=1.-smoothstep(.012,.017,length(p-cursor));c=mix(c,vec3(1.,.83,.38),point);
 float dashed=(1.-smoothstep(.001,.004,abs(p.x-cursor.x)))*step(.41,p.y)*step(p.y,cursor.y)*step(.4,fract(p.y*65.));c+=dashed*vec3(.20,.24,.18);
 float corner=1.-smoothstep(.002,.006,abs(boxR(p-vec2(0.,.53),vec2(.72,.16))));c=mix(c,vec3(.15,.24,.23),corner*.7);
 color=vec4(clamp(c,0.,1.),1.);
}
