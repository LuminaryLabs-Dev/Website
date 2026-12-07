vec4 exRead(vec2 uv){return texture(uState,fract(uv));}
vec4 stepState(vec2 uv){
 vec2 cell=floor(uv*uStateResolution), e=1./uStateResolution;
 if(uStep==0){vec2 p=uv-.5;vec2 a=p-vec2(-.22,.11), b=p-vec2(.22,-.16), c=p-vec2(.11,.30);float phase=(atan(a.y,a.x)-atan(b.y,b.x)+atan(c.y,c.x))/6.283185+2.5*length(a)+.8*length(b);float z=mod(floor(12.*phase),12.);return vec4(z/11.,0.,0.,1.);}
 vec4 old=exRead(uv);float s=floor(old.r*11.+.5),next=mod(s+1.,12.);float n=0.;
 for(int y=-1;y<=1;y++)for(int x=-1;x<=1;x++){if(x==0&&y==0)continue;n+=1.-step(.1,abs(floor(exRead(uv+vec2(x,y)*e).r*11.+.5)-next));}
 float state=n>=1.?next:s;return vec4(state/11.,mix(old.g,step(.1,abs(state-s)),.18),0.,1.);
}
void mainImage(out vec4 color,in vec2 pixel){vec2 uv=(pixel-uResolution*.5)/max(uResolution.x,uResolution.y)*.96+.5;vec4 s=exRead(uv);vec3 c=mix(vec3(.016,.035,.065),vec3(.03,.56,.62),smoothstep(.05,.65,s.r));c=mix(c,vec3(1.,.58,.23),smoothstep(.72,1.,s.r));float edge=abs(s.r-exRead(uv+vec2(1.,0.)/uStateResolution).r)+abs(s.r-exRead(uv+vec2(0.,1.)/uStateResolution).r);c+=vec3(.13,.19,.20)*smoothstep(.04,.15,edge);c*=.8+.2*s.g;color=vec4(c,1.);}
