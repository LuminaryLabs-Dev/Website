// Entropy: persistent lattice density, periodic disturbance and relaxation.
vec4 eSample(vec2 uv){return texture(uState,fract(uv));}
vec4 eLinear(vec2 uv){
    vec2 z=uv*uStateResolution-.5,i=floor(z),f=fract(z),e=1./uStateResolution;
    vec2 a=(i+.5)*e;
    return mix(mix(eSample(a),eSample(a+vec2(e.x,0)),f.x),mix(eSample(a+vec2(0,e.y)),eSample(a+e),f.x),f.y);
}
float eOrder(float phase){return 1.-smoothstep(.17,.39,phase)+smoothstep(.78,.99,phase);}
vec4 stepState(vec2 uv){
    // A spatial phase wave makes the lattice lose and recover order progressively.
    float delay=.045*cos(2.*PI*(uv.x+uv.y))+.025*sin(2.*PI*uv.y);
    float phase=fract(uTime/12.+delay),order=eOrder(phase),dis=1.-order;
    vec2 p=uv*2.*PI,cell=fract(uv*12.)-.5,delta=-cell/12.;
    float t=uTime*.72;
    // Curl of a periodic stream function; avoids arbitrary divergence in the disturbed regime.
    vec2 flow=vec2(cos(p.y*3.+p.x*2.+t)*3.,-cos(p.y*3.+p.x*2.+t)*2.)*.0009;
    flow+=vec2(cos(p.y*5.-t)*5.,cos(p.x*4.+t)*4.)*.00065;
    flow+=vec2(cos(p.x+p.y*2.-t*.61)*2.,-cos(p.x+p.y*2.-t*.61))*.0018;
    flow+=vec2(cos(p.x*7.-p.y*6.+t*.83)*(-6.),-cos(p.x*7.-p.y*6.+t*.83)*7.)*.00022;
    vec2 v=delta*order*.14+flow*dis;
    vec4 old=eLinear(uv-v);
    vec2 e=1./uStateResolution;
    float avg=(eSample(uv+vec2(e.x,0)).r+eSample(uv-vec2(e.x,0)).r+eSample(uv+vec2(0,e.y)).r+eSample(uv-vec2(0,e.y)).r)*.25;
    float inject=exp(-dot(cell,cell)*26.)*order*.13;
    float density=sat(mix(old.r,avg,.018+.016*dis)*(1.-.004-.009*dis)+inject*(1.-old.r));
    float trail=mix(old.b,abs(density-old.r)*7.+dis*density*.65,.045);
    return vec4(density,order,sat(trail),1.);
}
void mainImage(out vec4 color,in vec2 px){
    vec2 p=(px-.5*uResolution)/max(uResolution.x,uResolution.y),uv=p+.5;
    vec4 s=eLinear(uv);
    // Derivatives of the interpolated density avoid four extra bilinear reads.
    float scale=max(uResolution.x,uResolution.y)/uStateResolution.x;
    vec2 grad=vec2(dFdx(s.r),dFdy(s.r))*scale*2.;
    float ridge=length(grad);
    float mass=pow(sat(s.r),.70);
    float lit=sat(.5+3.2*(grad.x-grad.y));
    float aperture=.40+.60*exp(-dot(p,p)*5.);
    vec3 cold=mix(vec3(.015,.12,.29),vec3(.14,.88,1.5),lit);
    vec3 warm=mix(vec3(.27,.018,.15),vec3(1.6,.23,.12),lit);
    vec3 ink=mix(warm,cold,s.g);
    vec3 accent=mix(vec3(2.1,.64,.25),vec3(.44,1.55,1.9),s.g);
    float edge=pow(sat(ridge*2.8),.8);
    float decay=1.-s.g;
    vec3 c=vec3(.004,.006,.014)+aperture*(mass*ink*1.35+edge*accent*1.35+s.b*vec3(.43,.075,.24));
    c+=pow(sat(s.r),4.)*accent*.65*aperture;
    // Highlight only density-linked filaments; no independent procedural overlay.
    c+=decay*edge*edge*vec3(.65,.12,.21)*aperture;
    color=vec4(tone(c),1.);
}
