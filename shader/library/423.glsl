// Electrons circulate along independent conductor loops.
int ww(ivec2 p){return int(texelFetch(uState,(p+256)%256,0).r+.5);}
vec4 stepState(vec2 uv){ivec2 p=ivec2(floor(uv*uStateResolution));ivec2 q=p%64;int v=ww(p);
 if(uStep==0){int x=abs(q.x-31),y=abs(q.y-31);bool wire=(max(x,y)==21 && min(x,y)<=20);int k=wire?1:0;int offset=(p.x/64*5+p.y/64*9)%18;int a=23+offset,b=40-offset; if(wire&&((q.y==52&&q.x==a)||(q.y==10&&q.x==b)||(q.x==52&&q.y==b)||(q.x==10&&q.y==a)))k=2;if(wire&&((q.y==52&&q.x==a-1)||(q.y==10&&q.x==b+1)||(q.x==52&&q.y==b+1)||(q.x==10&&q.y==a-1)))k=3;return vec4(float(k),0,0,1);}
 if(v==2)return vec4(3,0,0,1);if(v==3)return vec4(1,0,0,1);if(v==0)return vec4(0,0,0,1);
 int heads=0;for(int y=-1;y<=1;y++)for(int x=-1;x<=1;x++)if(x!=0||y!=0)heads+=ww(p+ivec2(x,y))==2?1:0;
 return vec4(heads==1||heads==2?2.:1.,0,0,1);
}
void mainImage(out vec4 color,in vec2 pixel){vec2 p=uvp(pixel),uv=p*.245+.5;vec3 c=vec3(.025,.052,.048)+vec3(.02,.035,.03)*exp(-dot(p,p));if(max(abs(p.x),abs(p.y))<1.){vec2 cell=uv*256.;vec2 f=fract(cell)-.5;ivec2 ip=ivec2(floor(cell));float s=texture(uState,uv).r;float halo=0.;for(int y=-2;y<=2;y++)for(int x=-2;x<=2;x++){if(ww(ip+ivec2(x,y))==2)halo+=exp(-dot(vec2(x,y)+f,vec2(x,y)+f)*.20);}
 vec3 wire=vec3(.83,.56,.20);vec3 h=s>2.5?vec3(.95,.30,.07):s>1.5?vec3(.5,1.,1.):wire;float shape=1.-smoothstep(.37,.68,max(abs(f.x),abs(f.y)));c+=h*shape*step(.5,s)+halo*vec3(.09,.52,.65);vec2 q=abs(mod(cell,64.)-32.);float pad=1.-smoothstep(2.,3.,length(q-vec2(15.)));c+=vec3(.23,.16,.07)*pad;float frame=1.-smoothstep(.4,1.1,abs(max(q.x,q.y)-29.));c+=vec3(.075,.10,.07)*frame;}color=vec4(clamp(c,0.,1.),1.);}
