float reedBox(vec2 p,vec2 b){vec2 q=abs(p)-b;return length(max(q,0.))+min(max(q.x,q.y),0.);}
float reedSq(float x){return x*x;}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float aa=2./min(uResolution.x,uResolution.y);float b=uTime*uBpm/60.;vec3 c=vec3(.016,.015,.023)+vec3(.12,.060,.026)*exp(-dot(p+vec2(.4,-.3),p+vec2(.4,-.3))*.75);
 float plate=reedBox(p,vec2(.89,.76));float shadow=reedBox(p-vec2(.035,-.045),vec2(.90,.77));c*=1.-.7*(1.-smoothstep(0.,.045,shadow));vec3 metal=vec3(.065,.081,.091)+.014*noise2(p*vec2(12.,190.));c=mix(c,metal,1.-smoothstep(-aa,aa,plate));c+=vec3(.26,.18,.08)*exp(-abs(plate)*150.);c+=vec3(.10,.12,.14)*exp(-abs(plate+.035)*180.);
 for(int i=0;i<12;i++){float k=float(i),x=(k-5.5)*.132;if(abs(p.x-x)>.145)continue;float h=.98-.054*k;float y0=-.51;float phase=fract(b*.25-k*.125+2.);float energy=smoothstep(0.,.035,phase)*exp(-5.*phase)*(1.-smoothstep(.74,1.,phase));float v=clamp((p.y-y0)/h,0.,1.);float shift=.098*v*v*energy*sin(uTime*(8.+k*.71)+k);vec2 q=vec2(p.x-x-shift,p.y-y0-h*.5);
 float d=reedBox(q,vec2(.038,h*.5));float m=1.-smoothstep(-aa,aa,d);float slot=reedBox(vec2(p.x-x,p.y-y0-h*.5),vec2(.054,h*.5+.018));c=mix(c,vec3(.009,.013,.018),1.-smoothstep(-aa,aa,slot));float sd=reedBox(q-vec2(.017,-.014),vec2(.042,h*.5));c*=1.-.65*(1.-smoothstep(0.,.016,sd));
 vec3 brass=mix(vec3(.22,.095,.025),vec3(.84,.49,.12),exp(-reedSq((q.x+.016)*38.)));brass+=vec3(.22,.16,.07)*exp(-abs(q.x+.034)*230.);brass*=.85+.15*cos(q.y*5.+k*.8);brass+=energy*vec3(.45,.18,.035)*v;brass+=.018*noise2(q*vec2(45.,190.));c=mix(c,brass,m);
 float tip=length(p-vec2(x+shift,y0+h));c+=vec3(1.,.30,.035)*exp(-tip*58.)*energy;vec2 s=p-vec2(x,y0-.080);float screw=length(s);vec3 bolt=vec3(.31,.25,.15)+vec3(.18,.13,.06)*exp(-reedSq((s.x+.007)*120.));bolt*=1.-.75*exp(-abs((rot(.7*k)*s).y)*250.);c=mix(c,bolt,1.-smoothstep(.019,.023,screw));
 float led=length(p-vec2(x,.63));c=mix(c,vec3(.025,.037,.039)+energy*vec3(1.,.36,.025),1.-smoothstep(.017,.020,led));c+=energy*vec3(.50,.16,.008)*exp(-led*48.);
 }
 float rail=reedBox(p-vec2(0.,-.52),vec2(.79,.029));c=mix(c,vec3(.19,.12,.055),1.-smoothstep(-aa,aa,rail));c+=vec3(.24,.13,.045)*exp(-abs(rail)*150.);
 vec2 riv=abs(p)-vec2(.832,.701);float rivet=length(riv);c=mix(c,vec3(.38,.29,.15),1.-smoothstep(.017,.021,rivet));c*=1.-.30*exp(-abs(riv.y)*190.)*(1.-smoothstep(.011,.017,rivet));color=vec4(tone(c),1.);
}
