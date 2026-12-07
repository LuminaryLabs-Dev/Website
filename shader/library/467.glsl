// Original illustrated kite festival; wind animates paper and ribbon tails.
float kiteMask(vec2 p){return abs(p.x)*1.35+abs(p.y+.05)-.22;}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float t=uTime*.5;vec3 c=mix(vec3(.95,.69,.40),vec3(.13,.45,.65),sat((p.y+.45)/1.45));
 float sun=1.-smoothstep(.20,.215,length(p-vec2(-.38,.42)));c=mix(c,vec3(1.,.91,.62),sun);
 for(int j=0;j<3;j++){float f=float(j);float ridge=-.43-.15*f+.10*sin(p.x*(2.+f)+f*2.)+.04*sin(p.x*7.+f);c=mix(c,mix(vec3(.39,.37,.43),vec3(.055,.22,.24),f/2.),1.-smoothstep(ridge,ridge+.009,p.y));}
 for(int j=0;j<6;j++){float f=float(j);vec2 a=vec2(-.76+f*.29,.12+.38*sin(f*1.6)+.05*sin(t+f));float s=.63+.22*sin(f*2.);vec2 q=rot(.18*sin(t+f))*((p-a)/s);float tail=10.;vec2 anchor=a+rot(-.18*sin(t+f))*vec2(0.,-.27*s);vec2 prev=anchor;if(length(p-a)<.82*s)for(int k=1;k<=6;k++){float h=float(k)/6.;vec2 cur=anchor+vec2(.085*h*sin(t+f-h*6.),-.45*h*s);tail=min(tail,seg(p,prev,cur));prev=cur;}c=mix(c,vec3(.96,.81,.58),1.-smoothstep(.003,.009,tail));vec3 k=mix(vec3(.85,.19,.15),vec3(.95,.77,.18),fract(f*.57));if(j==3||j==5)k=vec3(.16,.56,.54);float m=1.-smoothstep(0.,.012,kiteMask(q));c=mix(c,k*(.76+.24*step(0.,q.x)),m);c=mix(c,vec3(.23,.15,.13),m*(1.-smoothstep(.004,.012,abs(q.x))));c=mix(c,vec3(.98,.87,.65),m*.5*(1.-smoothstep(.005,.011,abs(q.y+.05+.06*q.x*q.x))));}
 float grassLine=-.86+.045*sin(5.*p.x)+.025*sin(13.*p.x);float stem=fract(p.x*32.+.2*sin(p.y*14.));float blade=(.035+.08*h2(vec2(floor(p.x*32.),8.)))*(1.-abs(stem*2.-1.));c=mix(c,vec3(.035,.12,.12),1.-smoothstep(grassLine+blade,grassLine+blade+.008,p.y));float clouds=fb(vec2(p.x*2.+t*.04,p.y*8.));c=mix(c,vec3(.96,.83,.65),.12*smoothstep(.54,.68,clouds)*smoothstep(.28,.7,p.y));c+=.018*(h2(pixel)-.5);color=vec4(clamp(c,0.,1.),1.);
}
