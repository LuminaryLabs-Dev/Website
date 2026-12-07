vec3 dfScene(vec2 p,float t){
 vec3 c=mix(vec3(.98,.73,.37),vec3(.22,.48,.59),smoothstep(-.1,.8,p.y));float sun=1.-smoothstep(.19,.195,length(p-vec2(.35,.45)));c=mix(c,vec3(1.,.88,.52),sun);
 for(int i=0;i<3;i++){float j=float(i);float h=-.21-j*.17+.13*sin(p.x*(3.+j)+j*2.+.15*sin(t));vec3 hill=mix(vec3(.30,.47,.41),vec3(.06,.22,.19),j*.43);c=mix(c,hill,1.-smoothstep(h,h+.009,p.y));}
 float tree=0.;for(int i=0;i<5;i++){float j=float(i);vec2 b=vec2(-.72+j*.22,-.52+.04*sin(j));tree=max(tree,1.-smoothstep(.0,.012,length((p-b-vec2(0,.10))*vec2(1.5,1.))-.075));tree=max(tree,1.-smoothstep(.005,.014,seg(p,b-vec2(0,.08),b+vec2(0,.1))));}c=mix(c,vec3(.045,.13,.11),tree);return c;
}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float t=uTime*.32;vec2 center=vec2(.38*sin(t),-.12+.16*cos(t*.65));float r=length(p-center);float loupe=1.-smoothstep(.36,.375,r);vec2 q=mix(p,center+(p-center)*.24,loupe);vec3 im=dfScene(q,t);vec2 cell=q*31.;vec2 f=fract(cell);float fw=max(.015,fwidth(cell.x));float red=1.-smoothstep(.33-fw,.33+fw,f.x);float green=(1.-red)*(1.-smoothstep(.5-fw,.5+fw,f.y));float blue=max(0.,1.-red-green);vec3 rgb=im*vec3(red,green,blue);
 vec3 mosaic=rgb*1.48+im*.12;float resolve=1.-smoothstep(.07,.23,max(fwidth(cell.x),fwidth(cell.y)));vec3 c=mix(im,mosaic,mix(.22,.95,loupe)*mix(.38,1.,resolve));c*=.78+.22*exp(-dot(p,p)*.5);c*=1.-.25*exp(-pow(abs(r-.395)/.026,2.));c=mix(c,vec3(.76,.59,.29),exp(-abs(r-.384)*110.)*.9);c+=vec3(.22,.21,.16)*exp(-abs(r-.367)*180.)*smoothstep(-.3,.8,(p.y-center.y)/.37);color=vec4(clamp(c,0.,1.),1.);
}
