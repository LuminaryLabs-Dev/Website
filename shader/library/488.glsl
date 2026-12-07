float bwMask(float d,float a){return 1.-smoothstep(-a,a,d);}
float bwFish(vec2 q){float b=length(q*vec2(1.,2.7))-.115;float fin=max(abs(q.x+.015)*1.1+q.y*.6-.035,-q.y-.035);fin=max(fin,q.y-.087);float tail=max(abs(q.y)*1.2-(q.x+.20)*.65,-q.x-.23);tail=max(tail,q.x+.085);return min(min(b,tail),fin);}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float aa=2./min(uResolution.x,uResolution.y);float r=length(p);float t=uTime;
 vec3 c=vec3(.024,.032,.039)+.045*fb(p*6.)+vec3(.035,.027,.015)*exp(-abs(p.y)*1.4);vec3 water=mix(vec3(.009,.043,.083),vec3(.10,.42,.47),sat(p.y*.67+.45));
 float rays=pow(abs(.5+.5*cos(atan(p.x+.1,max(.02,1.4-p.y))*26.+.6*sin(t*.25))),7.);water+=vec3(.09,.26,.23)*rays*sat(p.y*.6+.6);float terrain=-.61+.07*sin(p.x*7.)+.035*sin(p.x*19.);water=mix(water,vec3(.016,.058,.069),(1.-smoothstep(terrain-.012,terrain+.012,p.y))*.75);
 for(int i=0;i<13;i++){float k=float(i);float phase=fract(t*(.025+.008*h2(vec2(k,5.)))+h2(vec2(k,4.)));vec2 q=p-vec2(mix(-1.4,1.4,phase),-.43+.92*h2(vec2(k,9.))+.05*sin(t+k));q/=mix(.28,1.05,h2(vec2(k,8.)));q.y+=.012*sin(t*3.+k+q.x*18.);water=mix(water,mix(vec3(.009,.034,.045),vec3(.05,.19,.22),h2(vec2(k,8.))*.65),bwMask(bwFish(q),aa)*.9);float eye=length(q-vec2(.069,.013));water+=vec3(.13,.25,.24)*bwMask(eye-.009,aa)*bwMask(bwFish(q),aa);}
 vec2 g=p*32.+vec2(.3*sin(t),-t*.35);float speck=length(fract(g)-.5);water+=vec3(.09,.20,.22)*bwMask(speck-.045,aa*32.)*step(.82,h2(floor(g)));
 water*=1.-.20*pow(abs(sat(r/.75)),4.);water+=vec3(.055,.13,.14)*exp(-pow(abs((p.x+.46*p.y+.29)/.065),2.))*exp(-pow(abs(p.y/.6),4.));c=mix(c,water,bwMask(r-.74,aa));float rim=bwMask(abs(r-.80)-.057,aa);float shade=.48+.48*sat(.5+.5*dot(p/max(r,.0001),normalize(vec2(-.5,.7))));c=mix(c,vec3(.60,.39,.17)*shade*(.65+.35*cos((r-.80)*60.)),rim);
 float ang=atan(p.y,abs(p.x)<.000001?.000001:p.x);float bolt=length(vec2((fract(ang/6.283185*12.+.5)-.5)*.42,r-.80));c=mix(c,vec3(.88,.64,.32)*shade,bwMask(bolt-.025,aa));c*=1.-.38*bwMask(bolt-.012,aa);
 c+=vec3(.39,.22,.08)*exp(-pow(abs((r-.854)/.007),2.))*shade; c+=vec3(.17,.35,.39)*exp(-pow(abs((r-.735)/.012),2.))*shade; color=vec4(clamp(c,0.,1.),1.);
}
