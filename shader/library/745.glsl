// Original deterministic musical-saw visualization, not a physical audio simulation.
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel)*mix(1.10,.90,smoothstep(.9,1.35,uResolution.x/uResolution.y));float aa=2./min(uResolution.x,uResolution.y);float t=uTime*uBpm/60.;float amp=exp(-3.8*fract(t*.5));
 float x=p.x;float s=sat((x+.78)/1.56);float y=.30*sin((s-.5)*PI*1.55)+.065*amp*sin(PI*s)*sin(t*22.);float w=mix(.17,.035,s);float d=abs(p.y-y)-w;
 float edge=max(d,abs(x)-.78);float mask=1.-smoothstep(-aa,aa,edge);
 vec3 c=vec3(.016,.035,.045)+vec3(.025,.055,.065)*exp(-dot(p,p)*1.1);
 c+=vec3(.018,.032,.034)*exp(-abs(length(p)-.82)*90.);
 vec3 steel=mix(vec3(.10,.23,.29),vec3(.68,.81,.84),.5+.5*sin(16.*(p.y-y)+1.8*sin(5.*x)+t*.08));
 steel+=.075*pow(abs(sin((p.y-y)*160.)),12.);steel+=.12*exp(-abs(p.y-y-w*.72)*65.);steel*=.85+.15*s;c=mix(c,steel,mask);
 float tooth=abs(fract((x+.78)*44.)-.5);float teeth=max(abs(p.y-y+w+.012)-.022*(1.-2.*tooth),abs(x)-.76);c=mix(c,vec3(.62,.74,.78),1.-smoothstep(-aa,aa,teeth));
 vec2 grip=rot(-.20)*(p-vec2(-.84,-.29));float handle=length(grip/vec2(.15,.22))-1.;float hole=length((grip-vec2(-.024,0))/vec2(.065,.13))-1.;float hd=max(handle,-hole);vec3 wood=mix(vec3(.20,.075,.028),vec3(.63,.27,.075),sat(.48+.45*sin(grip.y*30.+3.*sin(grip.x*20.))));wood+=.10*exp(-abs(hd)*18.);c=mix(c,wood,1.-smoothstep(-.025,.025,hd));
 float rivet=length(p-vec2(-.745,-.23));c=mix(c,vec3(.67,.60,.42),1.-smoothstep(.014,.014+aa,rivet));
 float bowx=.24*sin(t*PI*.5);float bow=seg(p,vec2(bowx-.32,-.72),vec2(bowx+.37,.72));c=mix(c,vec3(.76,.49,.24),1.-smoothstep(.013,.013+aa,bow));
 float hair=seg(p,vec2(bowx-.28,-.72),vec2(bowx+.41,.72));c=mix(c,vec3(.78,.76,.55),1.-smoothstep(.003,.003+aa,hair));
 float pulse=exp(-pow((p.x-bowx)/.055,2.)-pow((p.y-y)/.045,2.));c+=pulse*mask*amp*vec3(.14,.20,.22);float frog=length(p-vec2(bowx-.32,-.72));c=mix(c,vec3(.39,.25,.13),1.-smoothstep(.036,.036+aa,frog));color=vec4(clamp(c,0.,1.),1.);
}
