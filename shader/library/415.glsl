#define REV 3
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float t=uTime*.17;vec2 q=p-vec2(.04*sin(t),.12);float a=atan(q.y,q.x+.000001),r=length(q*vec2(.89,1.13));float shape=r+.043*sin(3.*a+2.*r)+.030*sin(7.*a-4.*r)+.03*(noise2(q*8.)-.5);float depth=1.-smoothstep(.12,.94,shape);float ridge=.5+.5*sin(25.*shape+1.5*sin(4.*a+3.*r)+4.*fb(q*6.));vec3 ice=mix(vec3(.045,.24,.36),vec3(.48,.72,.77),ridge);ice*=.52+.48*sin(a+.8);vec3 c=mix(ice,vec3(.008,.025,.055),pow(depth,.85));float inner=1.-smoothstep(.18,.29,shape);c=mix(c,vec3(.006,.032,.065),inner);float wx=(q.x-.05*sin(q.y*5.))/.08;float water=exp(-wx*wx)*smoothstep(-.78,-.30,q.y)*(1.-smoothstep(.15,.33,q.y));c+=water*(1.-inner)*vec3(.03,.19,.26)*(.5+.5*sin(q.y*100.+t*14.));
#if REV >= 2
 float fiss=abs(sin(a*13.+4.*fb(q*4.)+r*4.));c*=1.-.32*exp(-fiss*28.)*smoothstep(.31,.65,shape);c+=vec3(.13,.34,.42)*exp(-abs(shape-.48)*31.)*(.3+.7*sat(sin(a+1.)));c+=vec3(.18,.27,.25)*pow(sat(sin(a+.7)),5.)*smoothstep(.5,1.,shape);
#endif
#if REV >= 3
 float n=fb(q*19.);c*=.86+.24*n;c+=vec3(.36,.58,.62)*exp(-abs(shape-.85-.04*sin(3.*a))*80.)*(.22+.78*sat(sin(a+.7)));float sx=(q.x-.045*sin(q.y*7.))/.027;float stream=exp(-sx*sx)*smoothstep(-.28,-.10,q.y)*(1.-smoothstep(.44,.56,q.y));c+=stream*(1.-inner)*vec3(.18,.48,.58)*(.55+.45*sin(q.y*130.-t*18.));
#endif
 c*=.64+.36*exp(-dot(p,p)*.22);color=vec4(tone(c),1.);
}
