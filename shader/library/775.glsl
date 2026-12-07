int pnIndex(vec2 p){int id=0;for(int i=0;i<3;i++){vec2 v=p*3.;ivec2 k=ivec2(clamp(floor(v),0.,2.));p=clamp(v-vec2(k),vec2(0.),vec2(.999999));int c=k.y%2==0?k.x:2-k.x;id=id*9+3*k.y+c;if(k.y%2==1)p.x=1.-p.x;if(c%2==1)p.y=1.-p.y;}return id;}
vec2 pnPoint(int id){vec2 p=vec2(.5);for(int i=0;i<3;i++){int k=id%9;id/=9;int y=k/3,c=k%3,x=y%2==0?c:2-c;if(y%2==1)p.x=1.-p.x;if(c%2==1)p.y=1.-p.y;p=(p+vec2(float(x),float(y)))/3.;}return p;}
void mainImage(out vec4 color,in vec2 px){
 vec2 p=uvp(px),uv=p/1.76+.5;float aa=1.4/min(uResolution.x,uResolution.y);vec3 c=vec3(.004,.011,.021)+.012*exp(-dot(p,p));
 if(all(greaterThanEqual(uv,vec2(0)))&&all(lessThan(uv,vec2(1)))){
 int i=pnIndex(uv);vec2 a=pnPoint(i);vec2 b=pnPoint(max(i-1,0)),d=pnPoint(min(i+1,728));float dist=min(seg(uv,a,b),seg(uv,a,d));float along=float(i)/728.;float cursor=.5-.5*cos(uTime*.14);float delta=abs(along-cursor);float wave=exp(-pow(19.*delta,2.));float line=1.-smoothstep(.0046-aa*.65,.0046+aa*.65,dist); float group=floor(along*9.);float node=exp(-length(uv-a)*340.);
 c+=line*mix(mix(vec3(.014,.21,.32),vec3(.04,.65,.63),.5+.5*sin(group*.9)),vec3(2.0,.65,.08),wave);c+=vec3(.10,.37,.50)*exp(-dist*170.)*.16+node*wave*vec3(1.2,.82,.30);float endp=min(length(uv-pnPoint(0)),length(uv-pnPoint(728)));c+=vec3(.8,.53,.14)*exp(-endp*130.); float grid=min(abs(fract(uv.x*3.+.5)-.5),abs(fract(uv.y*3.+.5)-.5));c+=vec3(.025,.065,.085)*exp(-grid*100.);
 }float edge=abs(max(abs(p.x),abs(p.y))-.92);c+=vec3(.32,.46,.51)*(1.-smoothstep(.001,.005,edge));color=vec4(tone(c),1.);
}
