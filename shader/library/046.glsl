// Gray-Scott reaction diffusion on the gallery's periodic 256-square feedback field.
vec4 stateAt(vec2 uv){return texture(uState,fract(uv));}
vec2 chem(vec2 uv){return stateAt(uv).rg;}
vec4 stepState(vec2 uv){
 if(uStep==0){float seed=smoothstep(.65,.79,noise2(uv*19.));seed*=(1.-smoothstep(.37,.49,length(uv-.5)));return vec4(1.-.48*seed,.74*seed,0,1);}
 vec2 e=1./uStateResolution,a=chem(uv);
 vec2 axial=chem(uv+vec2(e.x,0))+chem(uv-vec2(e.x,0))+chem(uv+vec2(0,e.y))+chem(uv-vec2(0,e.y));
 vec2 diag=chem(uv+e)+chem(uv-e)+chem(uv+vec2(e.x,-e.y))+chem(uv+vec2(-e.x,e.y));
 vec2 lap=.8*axial+.2*diag-4.*a;
 vec2 p=6.2831853*uv;
 float region=.5+.25*sin(p.x+sin(p.y))+.25*cos(p.y-p.x);
 float feed=mix(.028,.043,region),kill=mix(.058,.063,region);
 float reaction=a.x*a.y*a.y;
 return vec4(clamp(a+.85*(vec2(.20,.10)*lap+vec2(-reaction+feed*(1.-a.x),reaction-(feed+kill)*a.y)),0.,1.),0,1);
}
// Interpolate the nearest-filtered simulation without changing the feedback sampler.
vec2 field(vec2 uv){vec2 p=uv*uStateResolution-.5;vec2 i=floor(p),f=fract(p);vec2 a=(i+.5)/uStateResolution,e=1./uStateResolution;return mix(mix(stateAt(a).rg,stateAt(a+vec2(e.x,0)).rg,f.x),mix(stateAt(a+vec2(0,e.y)).rg,stateAt(a+e).rg,f.x),f.y);}
// Concentration contours and optical relief are driven by the evolving field.
void mainImage(out vec4 color,in vec2 px){
 vec2 q=(px-.5*uResolution)/max(uResolution.x,uResolution.y),uv=.5+q;
 vec2 s=field(uv);float b=s.y;
 float aa=max(fwidth(b),.007);
 float body=smoothstep(.035-aa,.145+aa,b);
 float m=(b-.115)/max(.023,aa);
 float membrane=exp(-m*m);
 float r=(b-.215)/max(.039,aa);
 float inner=exp(-r*r);
 float core=smoothstep(.17,.36,b);
 float scale=max(uResolution.x,uResolution.y)/256.;
 vec2 grad=vec2(dFdx(b),dFdy(b))*scale;
 vec3 n=normalize(vec3(-grad*22.,1.));
 vec3 light=normalize(vec3(-.55,.65,.9));
 float diffuse=.38+.62*max(dot(n,light),0.);
 float spec=pow(max(dot(n,normalize(light+vec3(0,0,1))),0.),22.);
 float vignette=1.-.48*smoothstep(.10,.72,length(q));
 vec3 base=vec3(.006,.016,.033)*(1.+.6*(1.-length(q)));
 vec3 tissue=mix(vec3(.008,.12,.105),vec3(.25,.035,.22),core);
 tissue=mix(tissue,vec3(.055,.41,.26),inner*.75);
 vec3 c=mix(base,tissue*diffuse,body);
 c+=membrane*(vec3(.045,.57,.36)*(.40+.60*diffuse));
 c+=body*spec*vec3(.18,.35,.31)*.34;
 c+=vec3(.09,.012,.16)*core*.5;
 color=vec4(tone(c*vignette),1.);
}
