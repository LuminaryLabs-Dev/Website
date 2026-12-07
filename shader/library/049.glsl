vec4 stateAt(vec2 uv){return texture(uState,fract(uv));}
vec4 neighbor4(vec2 uv){vec2 e=1./uStateResolution;return stateAt(uv+vec2(e.x,0))+stateAt(uv-vec2(e.x,0))+stateAt(uv+vec2(0,e.y))+stateAt(uv-vec2(0,e.y));}
vec4 stepState(vec2 uv){if(uStep==0){float cell=step(.67,h2(floor(uv*uStateResolution)));return vec4(cell,cell,0,1);}float count=0.;for(int y=-1;y<=1;y++)for(int x=-1;x<=1;x++){if(x==0&&y==0)continue;count+=step(.5,stateAt(uv+vec2(float(x),float(y))/uStateResolution).r);}vec4 s=stateAt(uv);float live=(count==3.||(count==2.&&s.r>.5))?1.:0.;return vec4(live,live*min(1.,s.g+.07),s.b*.94+live*.06,1.);}
// A living city atlas: geometric cells, lineage light and fading historical terrain.
// The feedback update above is deliberately unchanged: B3/S23, age, and trail.
vec4 ccAt(vec2 id){return stateAt((id+.5)/uStateResolution);}
float ccBox(vec2 p,vec2 b,float r){vec2 q=abs(p)-b;return length(max(q,0.))+min(max(q.x,q.y),0.)-r;}
float ccMask(float d,float aa){return 1.-smoothstep(-aa,aa,d);}
void mainImage(out vec4 color,in vec2 px){
    float scale=38./max(1.,min(uResolution.x,uResolution.y));
    vec2 pos=(px-.5*uResolution)*scale;
    vec2 world=pos+.5*uStateResolution+vec2(-14.,-9.);
    vec2 id=floor(world), f=fract(world)-.5;
    vec4 s=ccAt(id), e=ccAt(id+vec2(1,0)), w=ccAt(id-vec2(1,0)), n=ccAt(id+vec2(0,1)), b=ccAt(id-vec2(0,1));
    float aa=clamp(scale*.70,.012,.22);
    float d=ccBox(f,vec2(.27),.105);
    float tile=ccMask(d,aa), face=ccMask(d+.10,aa);
    float shoulder=0.;
    shoulder=max(shoulder,e.r*ccMask(abs(f.y)-.16,aa)*smoothstep(.11,.30,f.x));
    shoulder=max(shoulder,w.r*ccMask(abs(f.y)-.16,aa)*smoothstep(.11,.30,-f.x));
    shoulder=max(shoulder,n.r*ccMask(abs(f.x)-.16,aa)*smoothstep(.11,.30,f.y));
    shoulder=max(shoulder,b.r*ccMask(abs(f.x)-.16,aa)*smoothstep(.11,.30,-f.y));
    float age=smoothstep(.06,.92,s.g);
    vec3 pigment=mix(vec3(.025,.64,1.32),vec3(1.75,.64,.105),age);
    // Directional bevel and a distinct central core; no claim of physical 3D geometry.
    float light=clamp(.55+1.1*(f.y-f.x),.15,1.);
    float grid=ccMask(min(.5-abs(f.x),.5-abs(f.y))-.012,aa);
    vec2 block=abs(fract(world/8.)-.5);
    float district=smoothstep(.48,.50,max(block.x,block.y));
    float activity=(4.*s.b+e.b+w.b+n.b+b.b)/8.;
    float trail=pow(clamp(activity,0.,1.),.65);
    vec3 c=vec3(.0016,.0045,.009)+vec3(.004,.014,.022)*grid*.28+vec3(.004,.013,.018)*district;
    c+=trail*vec3(.007,.029,.054)+s.b*tile*vec3(.014,.049,.075);
    // Neighbor connectivity follows actual live orthogonal adjacency.
    c+=s.r*shoulder*pigment*.33;
    c+=s.r*tile*pigment*(.22+.21*light);
    c+=s.r*face*pigment*(.42+.30*light);
    float edge=max(0.,tile-face);
    c+=s.r*edge*light*vec3(.15,.31,.43);
    float core=ccMask(ccBox(f+vec2(.025,-.025),vec2(.085),.055),aa);
    float pulse=.88+.12*sin(uTime*2.1+dot(id,vec2(.173,.247)));
    c+=s.r*core*mix(vec3(.20,.66,.90),vec3(.95,.65,.20),age)*pulse;
    float outline=ccMask(abs(d)-.025,aa);
    c+=s.r*outline*pigment*(.10+.14*light);
    float vignette=1.-.30*smoothstep(10.,36.,length(pos));
    color=vec4(tone(c*vignette),1.);
}
