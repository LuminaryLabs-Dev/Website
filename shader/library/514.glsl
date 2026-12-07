float hnBox(vec2 p,vec2 b,float r){vec2 q=abs(p)-b+r;return length(max(q,0.))+min(max(q.x,q.y),0.)-r;}
int hnPeg(int m,int k){int halfCycle=1<<k;int moves=(m+halfCycle)/(2*halfCycle);return (k%2==0?moves:30-moves)%3;}
float hnLevel(int m,int k,int peg){float l=0.;for(int j=0;j<4;j++)if(j>k&&hnPeg(m,j)==peg)l+=1.;return l;}
vec2 hnPos(int m,int k){int peg=hnPeg(m,k);return vec2(float(peg-1)*.56,-.43+.115*hnLevel(m,k,peg));}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel)*mix(.98,.85,smoothstep(.75,1.3,uResolution.x/uResolution.y));float aa=2./min(uResolution.x,uResolution.y);p.x*=mix(1.04,1.,smoothstep(.7,1.2,uResolution.x/uResolution.y));
 float clock=mod(uTime/max(1.,uDuration)*30.,30.);float progress=15.-abs(15.-clock);int m=int(min(floor(progress),14.));float f=progress-float(m);
 vec3 c=mix(vec3(.018,.026,.045),vec3(.12,.22,.24),exp(-dot(p,p)*2.));float grid=exp(-abs(sin(p.x*PI*10.))*55.)+exp(-abs(sin(p.y*PI*10.))*55.);c+=.025*grid*exp(-dot(p,p)*2.);float shadow=exp(-pow(abs(p.x*1.5),2.)-pow(abs((p.y+.66)*19.),2.));c*=1.-.55*shadow;
 float platform=hnBox(p-vec2(0,-.56),vec2(.91,.065),.025);vec3 wood=vec3(.24,.115,.046)*(.8+.25*sin(65.*p.y+3.*noise2(p*16.)))+vec3(.32,.19,.07)*exp(-abs(p.y+.515)*65.);c=mix(c,wood,1.-smoothstep(-aa,aa,platform));
 for(int j=0;j<3;j++){float x=float(j-1)*.56;float post=hnBox(p-vec2(x,-.04),vec2(.025,.45),.019);vec3 brass=mix(vec3(.33,.19,.08),vec3(.95,.73,.32),exp(-pow(abs((p.x-x+.012)*64.),2.)));c=mix(c,brass,1.-smoothstep(-aa,aa,post));}
 for(int j=3;j>=0;j--){vec2 a=hnPos(m,j),b=hnPos(m+1,j);float move=step(.1,length(a-b));float lift=.57;vec2 center=vec2(mix(a.x,b.x,smoothstep(.24,.76,f)),mix(a.y,b.y,smoothstep(.24,.76,f)));center.y=mix(center.y,mix(a.y,lift,smoothstep(0.,.24,f)),1.-step(.24,f));center.y=mix(center.y,mix(lift,b.y,smoothstep(.76,1.,f)),step(.76,f));center.y=mix(center.y,lift,step(.24,f)*(1.-step(.76,f)));center=mix(a,center,move);
 float w=.115+.045*float(j);vec2 q=p-center;float d=hnBox(q,vec2(w,.047),.027);float mask=1.-smoothstep(-aa,aa,d);vec3 pigment=j==0?vec3(.20,.74,.76):j==1?vec3(.26,.50,.78):j==2?vec3(.86,.28,.16):vec3(.95,.67,.21);float shading=.46+.54*smoothstep(-.047,.047,q.y);float bevel=exp(-abs(abs(q.x)-w+.015)*70.);shading*=1.-.28*bevel;c=mix(c,pigment*shading+vec3(.15)*exp(-abs(q.y-.031)*72.)+vec3(.04)*exp(-abs(q.y+.037)*90.),mask);}
 for(int j=0;j<3;j++){float x=float(j-1)*.56;float marking=hnBox(p-vec2(x,-.69),vec2(.045,.006),.003);c=mix(c,vec3(.37,.44,.37),1.-smoothstep(-aa,aa,marking));}float rail=hnBox(p-vec2(0,-.77),vec2(.70,.009),.004);c=mix(c,vec3(.10,.22,.24),1.-smoothstep(-aa,aa,rail));float fill=hnBox(p-vec2(-.70+1.4*progress/30.,-.77),vec2(max(.002,1.4*progress/30.),.009),.004);c=mix(c,vec3(.42,.79,.67),1.-smoothstep(-aa,aa,fill));color=vec4(c,1.);
}
