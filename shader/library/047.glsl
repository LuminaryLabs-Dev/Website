vec4 stateAt(vec2 uv){return texture(uState,fract(uv));}
vec4 neighbor4(vec2 uv){vec2 e=1./uStateResolution;return stateAt(uv+vec2(e.x,0))+stateAt(uv-vec2(e.x,0))+stateAt(uv+vec2(0,e.y))+stateAt(uv-vec2(0,e.y));}
vec4 stepState(vec2 uv){vec2 p=uv-.5;float a=uTime*.25;vec2 vel=vec2(sin(p.y*12.+a)+.5*cos(p.y*21.-a),-sin(p.x*12.-a)+.5*cos(p.x*17.+a));vec4 q=stateAt(uv-vel*.0028);vec3 dye=q.rgb*.991+neighbor4(uv).rgb*.002;vec2 inj=vec2(.24,.5)+vec2(sin(uTime*.51),cos(uTime*.37))*.13;float ink=exp(-dot(uv-inj,uv-inj)*1400.);dye+=ink*pal(uTime*.04)*.09;return vec4(clamp(dye,0.,1.),1.);}
void mainImage(out vec4 color,in vec2 px){vec2 uv=px/uResolution;vec4 s=stateAt(uv);vec3 c=vec3(.008,.012,.028)+s.rgb*1.8;color=vec4(tone(c),1.);}
