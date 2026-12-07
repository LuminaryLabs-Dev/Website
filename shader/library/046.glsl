vec4 stateAt(vec2 uv){return texture(uState,fract(uv));}
vec4 neighbor4(vec2 uv){vec2 e=1./uStateResolution;return stateAt(uv+vec2(e.x,0))+stateAt(uv-vec2(e.x,0))+stateAt(uv+vec2(0,e.y))+stateAt(uv-vec2(0,e.y));}
vec4 stepState(vec2 uv){if(uStep==0){float s=step(.72,noise2(uv*12.))*step(length(uv-.5),.43);return vec4(1.-s*.5,s*.8,0,1);}vec2 a=stateAt(uv).rg;vec2 lap=neighbor4(uv).rg-4.*a;float reaction=a.x*a.y*a.y;return vec4(clamp(a+vec2(.20*lap.x-reaction+.037*(1.-a.x),.10*lap.y+reaction-.097*a.y)*.85,0.,1.),0,1);}
void mainImage(out vec4 color,in vec2 px){vec2 uv=px/uResolution;vec4 s=stateAt(uv);vec3 c=mix(vec3(.02,.045,.10),vec3(.19,.74,.49),smoothstep(.08,.45,s.g))+vec3(.45,.13,.55)*smoothstep(.25,.60,s.g);color=vec4(tone(c),1.);}
