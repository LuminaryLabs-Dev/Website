// Persistent nutrient-limited growth through an anisotropic branching scaffold.
vec4 stateAt(vec2 uv){vec2 h=.5/uStateResolution;return texture(uState,clamp(uv,h,1.-h));}
vec4 stepState(vec2 uv){
 vec2 p=uv-.5,e=1./uStateResolution;float r=length(p);
 if(uStep==0)return vec4(step(r,.014),1.,0.,0.);
 vec4 q=stateAt(uv),a=stateAt(uv+vec2(e.x,0)),b=stateAt(uv-vec2(e.x,0)),c=stateAt(uv+vec2(0,e.y)),d=stateAt(uv-vec2(0,e.y));
 vec4 ne=stateAt(uv+e),nw=stateAt(uv+vec2(-e.x,e.y)),se=stateAt(uv+vec2(e.x,-e.y)),sw=stateAt(uv-e);
 float contact=max(max(max(a.r,b.r),max(c.r,d.r)),.86*max(max(ne.r,nw.r),max(se.r,sw.r)));
 float angle=atan(p.y,p.x+.000001);float warp=fb(p*13.+vec2(4.,7.));
 float phase=5.*angle+7.*r+4.5*(warp-.5);
 float split=1.05*smoothstep(.035,.19,r);float twig=.46*smoothstep(.17,.38,r);
 float mainD=abs(sin(phase));float forkD=min(abs(sin(phase+split)),abs(sin(phase-split)));
 float twigD=min(abs(sin(phase+split+twig)),abs(sin(phase-split-twig)));
 float w=clamp(.022/max(r,.035),.049,.39);
 float scaffold=max(1.-smoothstep(w,w*1.8,mainD),.90*(1.-smoothstep(w*.72,w*1.4,forkD)));
 scaffold=max(scaffold,.76*(1.-smoothstep(w*.65,w*1.3,twigD))*smoothstep(.12,.22,r));
 float gate=smoothstep(.27,.59,scaffold)*(1.-smoothstep(.45,.49,r));
 gate=max(gate,1.-smoothstep(.012,.032,r));
 float front=.025+.465*(1.-exp(-float(uStep)*.0038));
 float chance=(.16+.55*gate)*(1.-smoothstep(front-.012,front+.009,r));float random=h2(floor(uv*uStateResolution)+vec2(float(uStep)*.17,float(uStep)*.39));
 float sprout=step(.48,gate)*step(.65,contact)*(1.-step(chance,random))*step(.11,q.g);
 float growth=max(q.r,sprout);float nutrient=sat(q.g+.12*(a.g+b.g+c.g+d.g-4.*q.g)+.002*(1.-q.g)-.010*growth*q.g);
 float maturity=mix(q.b,min(1.,q.b+.012),growth);float pulse=max(.96*q.a,sprout*(1.-q.r));
 return vec4(growth,nutrient,maturity,pulse);
}
// Reconstruct the nearest-filtered simulation as a smooth microscopic density field.
vec4 mnSmooth(vec2 uv){
 vec2 g=clamp(uv,vec2(0.),vec2(1.))*uStateResolution-.5;vec2 f=fract(g);ivec2 i=ivec2(floor(g));ivec2 hi=ivec2(uStateResolution)-1;
 vec4 a=texelFetch(uState,clamp(i,ivec2(0),hi),0),b=texelFetch(uState,clamp(i+ivec2(1,0),ivec2(0),hi),0);
 vec4 c=texelFetch(uState,clamp(i+ivec2(0,1),ivec2(0),hi),0),d=texelFetch(uState,clamp(i+ivec2(1,1),ivec2(0),hi),0);
 f=f*f*(3.-2.*f);return mix(mix(a,b,f.x),mix(c,d,f.x),f.y);
}
void mainImage(out vec4 color,in vec2 px){
 vec2 p=(px-.5*uResolution)/min(uResolution.x,uResolution.y);vec2 uv=p*1.04+.5;float r=length(p);
 vec4 s=mnSmooth(uv);float inside=1.-smoothstep(.46,.50,length(uv-.5));
 vec2 e=1./uStateResolution;float left=mnSmooth(uv-e*vec2(1.3,.7)).r,right=mnSmooth(uv+e*vec2(1.3,.7)).r;
 float halo=.25*(stateAt(uv+e*vec2(2,0)).r+stateAt(uv-e*vec2(2,0)).r+stateAt(uv+e*vec2(0,2)).r+stateAt(uv-e*vec2(0,2)).r);
 float substrate=fb(p*12.+vec2(3.,5.));float grain=noise2(p*110.);float vignette=exp(-2.4*r*r);
 vec3 bg=mix(vec3(.002,.006,.009),vec3(.011,.026,.028),vignette*(.45+.55*substrate));bg+=grain*vec3(.002,.003,.002)*vignette;
 float body=smoothstep(.12,.90,s.r);float bevel=sat(.56+.44*(left-right));
 vec3 thread=mix(vec3(.028,.22,.17),vec3(.60,.86,.32),s.g);thread*=.45+.85*bevel;
 float radial=length(uv-.5);float travel=fract(radial*4.1-uTime*.21+.12*substrate);
 float offset=travel-.5;float pulse=exp(-85.*offset*offset);float activity=body*pulse*(.3+.7*s.g);
 float crest=smoothstep(.63,.98,s.r)*(.23+.36*bevel);
 vec3 c=bg+inside*(halo*vec3(.025,.10,.07)+body*thread+crest*vec3(.07,.16,.055)+s.a*body*vec3(.70,.31,.055)+activity*vec3(.41,.29,.055));
 color=vec4(tone(c),1.);
}
