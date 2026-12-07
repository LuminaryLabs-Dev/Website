// Original leaded glass mosaic with animated transmitted light.
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel),q=rot(.12)*p*4.5;vec2 cell=floor(q),f=fract(q);float a=99.,b=99.;vec2 winner=vec2(0);
 for(int y=-1;y<=1;y++)for(int x=-1;x<=1;x++){vec2 o=vec2(x,y),id=cell+o;vec2 s=o+.18+.64*vec2(h2(id),h2(id+19.));float d=length(s-f);if(d<a){b=a;a=d;winner=id;}else b=min(b,d);}
 float edge=b-a,k=h2(winner),aa=max(.004,fwidth(edge));vec3 glass=mix(vec3(.025,.38,.48),vec3(.78,.24,.09),smoothstep(.34,.7,k));glass=mix(glass,vec3(.93,.72,.23),step(.8,k));
 vec2 lp=.7*vec2(sin(uTime*.2),cos(uTime*.15));float light=.38+.75*exp(-dot(p-lp,p-lp)*.8);float texture=.86+.14*sin(q.x*13.+8.*noise2(q*3.));
 vec3 c=mix(vec3(.035,.028,.023),glass*light*texture,smoothstep(.045,.045+aa,edge));c+=vec3(.35,.25,.11)*exp(-abs(edge-.07)*40.)*.5;float r=length(p);float ring=1.-smoothstep(.009,.014,abs(r-.82));c=mix(c*.62,c,(1.-smoothstep(.80,.88,r)));c=mix(c,vec3(.12,.085,.042)+vec3(.45,.32,.13)*sat(.5+p.y*.5),ring);color=vec4(clamp(c,0.,1.),1.);
}
