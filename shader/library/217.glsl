// Iridescent barbules sweep outward from the shaft of a peacock feather.
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=rot(.10*sin(uTime*.25))*uvp(pixel)*1.24;float t=uTime*.36;
 p.x-=.10*sin(p.y*2.6);float ny=clamp((p.y-.03)*.94,-1.,1.);float width=.65*sqrt(max(0.,1.-ny*ny));
 float curve=p.y-.52*abs(p.x)-.35*p.x*p.x+.045*p.x*sin(p.y*5.);
 float phase=curve*108.+1.4*sin(p.x*8.)+1.2*noise2(p*8.);float strand=.5+.5*cos(phase)*exp(-.28*fwidth(phase)*fwidth(phase));
 float edge=length(vec2(p.x*1.72,(p.y-.28)*1.04));
 float taper=.017+.022*pow(.5+.5*cos(phase),3.);float mask=1.-smoothstep(width-taper,width+.014,abs(p.x));mask*=1.-smoothstep(.96,1.06,abs(p.y));
 vec3 c=mix(vec3(.045,.17,.085),vec3(.13,.57,.32),strand);
 c=mix(c,vec3(.46,.24,.055),1.-smoothstep(.48,.66,edge));
 c=mix(c,vec3(.025,.32,.31),1.-smoothstep(.40,.47,edge));
 c=mix(c,vec3(.02,.13,.43),1.-smoothstep(.28,.37,edge));
 c=mix(c,vec3(.012,.016,.055),1.-smoothstep(.18,.24,edge));
 float sheen=.5+.5*cos(phase+9.*p.x+2.*p.y+t);float finePhase=p.x*170.+phase*1.2;float fine=.5+.5*cos(finePhase)*exp(-.32*fwidth(finePhase)*fwidth(finePhase));
 c*=.55+.57*strand;c+=mix(vec3(.13,.14,.035),vec3(.035,.29,.24),sheen)*pow(sheen,5.)*(.6+.4*fine);
 float shaft=exp(-abs(p.x)*100.)*(.6+.4*cos(p.y*3.));c=mix(c,vec3(.76,.54,.27),shaft*.9);
 float quill=exp(-abs(p.x)*75.)*(1.-smoothstep(.02,.08,abs(p.y+1.04)-.22));vec3 bg=vec3(.025,.035,.037)+.06*exp(-dot(p,p)*.7)+vec3(.22,.13,.035)*quill;color=vec4(mix(bg,c,mask),1.);
}
