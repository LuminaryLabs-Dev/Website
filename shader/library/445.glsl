// Book Fore-edge: oblique antique volume, marbled page edges and directional relief.
const float bookLines=.72,bookGold=.86,bookWear=.14;
float bookRect(vec2 p,vec2 b){vec2 d=abs(p)-b;return length(max(d,0.))+min(max(d.x,d.y),0.);}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float aa=2./min(uResolution.x,uResolution.y);vec2 q=rot(.10*sin(uTime*.19))*p;float scale=.86; q/=scale;vec2 g=vec2(q.x+.28*q.y,q.y);vec3 c=vec3(.075,.125,.12)+.075*fb(p*3.);float shadow=1.-smoothstep(.0,.24,bookRect(g-vec2(.04,-.09),vec2(.85,.64)));c*=1.-.65*shadow;
 float back=bookRect(g-vec2(-.07,.13),vec2(.83,.60));float fore=bookRect(g,vec2(.81,.45));float cover=bookRect(g-vec2(.0,-.47),vec2(.86,.055));float top=bookRect(g-vec2(-.07,.49),vec2(.86,.055));
 vec3 leather=vec3(.24,.067,.04)*( .75+.4*fb(g*23.));c=mix(c,leather,1.-smoothstep(-aa,aa,back));
 vec2 lid=vec2(g.x+.46*(g.y-.52),g.y-.55);float lidD=bookRect(lid,vec2(.86,.16));vec3 lidCol=leather*(1.25+.23*sin(g.x*2.));float border=abs(bookRect(lid,vec2(.75,.105)));lidCol+=vec3(.65,.36,.07)*exp(-border*100.)*.65;lidCol+=vec3(.52,.26,.055)*exp(-abs(length(lid*vec2(1.,3.))-.17)*105.)*.65;c=mix(c,lidCol,1.-smoothstep(-aa,aa,lidD));
 float flow=g.x*10.+3.6*sin(g.y*8.+1.4*sin(g.x*5.))+1.1*sin(g.x*15.-g.y*11.)+.35*sin(g.x*29.+g.y*35.);float veins=.5+.5*sin(flow);vec3 page=mix(vec3(.82,.73,.50),vec3(.095,.37,.36),smoothstep(.42,.63,veins));page=mix(page,vec3(.47,.17,.11),smoothstep(.88,.98,veins));page+=vec3(.09,.055,.012)*exp(-abs(veins-.42)*24.);float stripe=sin(g.y*230.+.35*sin(g.x*19.));page*=1.-bookLines*.30*(.5+.5*stripe)*smoothstep(.0,1.,1.-aa*32.);page+=.025*(noise2(g*140.)-.5);page*=.83+.17*smoothstep(-.8,.8,g.x);c=mix(c,page,1.-smoothstep(-aa,aa,fore));
 float wear=fb(g*52.);float glint=.6+.4*cos(g.x*3.-uTime*.35);vec3 board=leather+bookWear*(wear-.5);float gilt=exp(-abs(abs(g.y)-.47-.025)*160.);board+=vec3(.72,.43,.09)*gilt*bookGold*glint;float mask=max(1.-smoothstep(-aa,aa,cover),1.-smoothstep(-aa,aa,top));c=mix(c,board,mask);float spine=bookRect(g-vec2(-.86,0.),vec2(.07,.45));c=mix(c,leather*(.85+.3*cos(g.y*31.)),1.-smoothstep(-aa,aa,spine));color=vec4(clamp(c,0.,1.),1.);
}
