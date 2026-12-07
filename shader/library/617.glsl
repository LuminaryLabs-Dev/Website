// A sandcastle forms, holds, and dissolves under the incoming tide.
float scBox(vec2 p,vec2 c,vec2 b){vec2 q=abs(p-c)-b;return length(max(q,0.))+min(max(q.x,q.y),0.);}
float scTower(vec2 p,vec2 c,float w,float h){
 float body=scBox(p,c+vec2(0.,h*.5),vec2(w,h*.5));
 float top=scBox(p,c+vec2(0.,h),vec2(w*1.12,.045));
 float batt=1.;for(int j=-1;j<=1;j++)batt=min(batt,scBox(p,c+vec2(float(j)*w*.68,h+.060),vec2(w*.23,.055)));
 return min(body,min(top,batt));
}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float aa=2./min(uResolution.x,uResolution.y),phase=fract(uTime/max(1.,uDuration)),t=phase*24.;
 float grow=smoothstep(0.,6.,t)*(1.-smoothstep(14.,21.,t));float tide=smoothstep(10.,18.,t)*(1.-smoothstep(18.,24.,t));
 float shore=.30-.94*tide+.045*sin(p.x*7.+phase*PI*6.)+.035*sin(p.x*3.-phase*PI*4.);float water=smoothstep(shore-aa,shore+aa,p.y);
 float n=fb(p*34.);vec3 sand=mix(vec3(.81,.62,.38),vec3(.99,.87,.63),n);vec3 sea=mix(vec3(.08,.38,.44),vec3(.31,.79,.73),exp(-max(0.,p.y-shore)*2.));
 float rip=sin(p.x*9.+p.y*26.+phase*PI*8.+3.*fb(p*7.));float ripple=pow(.5+.5*sin(p.x*14.-p.y*43.+phase*PI*10.+2.*noise2(p*14.)),7.);sea+=vec3(.035,.06,.055)*rip+vec3(.07,.13,.12)*ripple*exp(-max(0.,p.y-shore)*4.);sand=mix(sand,vec3(.52,.39,.25),.27*exp(-pow((p.y-shore+.045)/.095,2.)));vec3 c=mix(sand,sea,water);float foam=(1.-smoothstep(.010,.045,abs(p.y-shore+.013*sin(p.x*35.))))*(.65+.35*noise2(p*72.));c=mix(c,vec3(.94,.94,.78),foam);
 float base=-.52;vec2 q=vec2(p.x,(p.y-base)/max(.03,grow));
 float d=min(scTower(q,vec2(-.38,0.),.16,.48),scTower(q,vec2(.38,0.),.16,.48));d=min(d,scTower(q,vec2(0.,0.),.19,.69));d=min(d,scBox(q,vec2(0.,.13),vec2(.54,.13)));
 float erosion=smoothstep(14.,20.,t)*noise2(p*52.);d+=erosion*.048;float mask=(1.-smoothstep(-aa,aa,d))*smoothstep(.015,.10,grow);
 float shadow=exp(-pow((p.x-.09)/.55,2.)-pow((p.y-base+.045)/.085,2.))*grow*(1.-water);c=mix(c,vec3(.42,.28,.15),shadow*.45);float window=1.-smoothstep(-aa,aa,scBox(q,vec2(0.,.13),vec2(.075,.13)));float grain=noise2(p*110.);vec3 castle=mix(vec3(.53,.31,.13),vec3(.94,.69,.35),.55+.40*grain);castle=mix(castle,vec3(.31,.18,.09),window*.8);float side=min(abs(q.x+.38),min(abs(q.x-.38),abs(q.x)));castle*=.71+.29*exp(-pow((side+.035)/.12,2.));
 float slit=1.-smoothstep(-aa,aa,min(scBox(q,vec2(-.38,.32),vec2(.035,.065)),scBox(q,vec2(.38,.32),vec2(.035,.065))));castle=mix(castle,vec3(.35,.21,.10),slit*.65);
 float brick=1.-smoothstep(.003,.009,abs(fract(q.y*12.)-.5)/12.);castle*=1.-.08*brick;
 float edge=1.-smoothstep(.003,.018,abs(d));castle=mix(castle,vec3(.98,.77,.43),edge*.38);
 float wet=exp(-pow((p.y-shore+.035)/.12,2.))*tide;castle*=1.-.32*wet;
 float immersed=smoothstep(shore-.025,shore+.025,p.y)*smoothstep(12.,17.,t);c=mix(c,castle,mask*(1.-immersed*.84));
 float flag=1.-smoothstep(.006,.012,seg(q,vec2(0.,.79),vec2(0.,.95)));float banner=step(.00,q.x)*step(q.x,.14)*step(abs(q.y-.91+.18*q.x+.012*sin(q.x*42.+phase*PI*8.)),.042);c=mix(c,vec3(.73,.20,.13),max(flag,banner)*smoothstep(.82,.98,grow)*(1.-immersed));
 vec2 peb=p*18.;vec2 ci=floor(peb);vec2 vv=fract(peb)-vec2(.35+.3*h2(ci+1.),.35+.3*h2(ci+2.));float shell=step(.94,h2(ci+3.))*(1.-smoothstep(.12,.23,length(vv*vec2(1.,1.8))));c=mix(c,vec3(.92,.79,.59),shell*.60*(1.-water)*(1.-mask));
 c*=.97+.03*noise2(pixel*.8);color=vec4(c,1.);
}
