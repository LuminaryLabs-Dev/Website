// Original: deterministic Rule 110 space-time diagram in a woven textile style.
// A real previous-state update: shift history down by one row; update the top row.
vec4 stepState(vec2 uv){ivec2 p=ivec2(floor(uv*uStateResolution));int w=int(uStateResolution.x);int h=int(uStateResolution.y);
 if(uStep==0){float s=(p.y==h-1 && (p.x%64==31||p.x%64==32))?1.:0.;return vec4(s,0.,0.,1.);}
 if(p.y<h-1)return texelFetch(uState,p+ivec2(0,1),0);
 int l=int(texelFetch(uState,ivec2((p.x+w-1)%w,p.y),0).r+.5);int c=int(texelFetch(uState,p,0).r+.5);int r=int(texelFetch(uState,ivec2((p.x+1)%w,p.y),0).r+.5);
 int v=(110>>(4*l+2*c+r))&1;return vec4(float(v),0.,0.,1.);}
void mainImage(out vec4 color,in vec2 pixel){vec2 p=uvp(pixel);vec2 uv=p*.54+.5;vec3 c=vec3(.025,.043,.065)+vec3(.035,.04,.035)*exp(-dot(p,p));if(all(greaterThanEqual(uv,vec2(0.)))&&all(lessThan(uv,vec2(1.)))){float state=texture(uState,uv).r;vec2 cell=fract(uv*uStateResolution);float stitch=mix(1.,.80+.20*sin(cell.x*PI)*sin(cell.y*PI),smoothstep(256.,600.,min(uResolution.x,uResolution.y)));vec3 thread=mix(vec3(.09,.17,.22),vec3(.96,.66,.25),state);float border=step(.012,min(min(uv.x,1.-uv.x),min(uv.y,1.-uv.y)));c=mix(vec3(.65,.39,.15),thread*stitch,border);float activeRow=exp(-abs(uv.y-.993)*220.);c+=vec3(.22,.12,.035)*activeRow;}color=vec4(c,1.);}
