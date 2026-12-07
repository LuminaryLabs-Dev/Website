// A stylized Dutch polder, drawn in planar layers.
float plMask(float d,float aa){return 1.-smoothstep(-aa,aa,d);}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float t=uTime;float aa=2./min(uResolution.x,uResolution.y);vec3 c=mix(vec3(.93,.64,.38),vec3(.20,.36,.53),smoothstep(-.15,1.,p.y));
 c=mix(c,vec3(1.,.85,.56),plMask(length(p-vec2(-.53,.37))-.17,aa));
 for(int k=0;k<5;k++){float j=float(k);vec2 q=(p-vec2(-.9+.45*j+.12*sin(t*.08+j),.6+.09*sin(j*3.)))*vec2(1.,4.);c=mix(c,vec3(.78,.68,.65),.32*plMask(length(q)-(.19+.06*sin(j)),aa*2.));}
 for(int i=0;i<3;i++){float j=float(i);float h=-.12-j*.22+.04*sin(p.x*(3.+j)+j*4.);vec3 field=mix(vec3(.39,.46,.34),vec3(.075,.22,.20),j*.45);field*=.94+.06*sin(p.x*(18.+j*12.)+p.y*25.);c=mix(c,field,plMask(p.y-h,aa));}
 float river=abs(p.x-.32*sin(p.y*3.+.5)-.28)-(.025+max(0.,-.3-p.y)*.55);float water=plMask(river,aa)*plMask(p.y+.24,aa);c=mix(c,mix(vec3(.22,.43,.50),vec3(.76,.63,.42),.4+.18*sin(65.*p.y+t*2.+3.*sin(p.x*13.))),water);
 for(int i=0;i<3;i++){float j=float(i);vec2 q=(p-vec2(-.65+j*.57,-.16-j*.045))/(.34-j*.065);float tower=max(abs(q.x)-(.16-.075*clamp(q.y,0.,1.)),max(-q.y,q.y-.79));float roof=max(abs(q.x)-(.23-.30*max(q.y-.68,0.)),max(.68-q.y,q.y-1.02));c=mix(c,vec3(.17,.20,.21),plMask(min(tower,roof),aa*4.));vec2 b=rot(t*(.35+j*.10)+j)* (q-vec2(0,.72));float blade=1.;for(int k=0;k<4;k++){vec2 v=rot(float(k)*PI*.5)*b;blade=min(blade,max(abs(v.x-.075)-.085,max(.07-v.y,v.y-.91)));}c=mix(c,vec3(.16,.19,.19),plMask(blade,aa*4.));c=mix(c,vec3(.89,.72,.41),plMask(length(q-vec2(0,.3))-.07,aa*4.));c=mix(c,vec3(.42,.32,.22),plMask(length(q-vec2(0,.72))-.085,aa*4.));}
 float reeds=0.;for(int k=0;k<12;k++){float j=float(k);float x=-1.75+.12*j;vec2 a=vec2(x,-1.03),b=a+vec2(.05*sin(t*.7+j),.19+.13*h2(vec2(j,3.)));reeds=max(reeds,plMask(seg(p,a,b)-.006,aa));}c=mix(c,vec3(.055,.13,.12),reeds);c+=.025*(h2(floor(pixel))-.5);color=vec4(clamp(c,0.,1.),1.);
}
