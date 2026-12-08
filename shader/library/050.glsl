// Entropy: a periodic lattice evolves through turbulence, thermal decay and reformation.
vec4 eSample(vec2 uv){return texture(uState,fract(uv));}
vec4 eLinear(vec2 uv){
    vec2 z=uv*uStateResolution-.5,i=floor(z),f=fract(z),e=1./uStateResolution;
    vec2 a=(i+.5)*e;
    return mix(mix(eSample(a),eSample(a+vec2(e.x,0)),f.x),mix(eSample(a+vec2(0,e.y)),eSample(a+e),f.x),f.y);
}
float eOrder(float phase){return 1.-smoothstep(.17,.39,phase)+smoothstep(.78,.99,phase);}
vec2 eCurl(vec2 p,float t){
    float a=p.y*3.+p.x*2.+t;
    float b=p.y*5.-t;
    float c=p.x+p.y*2.-t*.61;
    float d=p.x*7.-p.y*6.+t*.83;
    float e=p.x*11.2-p.y*9.7+t*.29;
    vec2 flow=vec2(cos(a)*3.,-cos(a)*2.)*.0009;
    flow+=vec2(cos(b)*5.,cos(p.x*4.+t)*4.)*.00065;
    flow+=vec2(cos(c)*2.,-cos(c))*.0018;
    flow+=vec2(cos(d)*(-6.),-cos(d)*7.)*.00022;
    flow+=vec2(-9.7*cos(e),-11.2*cos(e))*.00018;
    vec2 center=p/6.2831853-.5;
    flow+=vec2(center.y,-center.x)*.0032*exp(-dot(center,center)*5.);
    return flow;
}

vec4 stepState(vec2 uv){
    vec2 p=uv*2.*PI,d=uv-.5;
    float radial=length(d*vec2(1.1,.88));
    float delay=.045*cos(2.*PI*(uv.x+uv.y))+.025*sin(2.*PI*uv.y)+.045*cos(radial*12.-uTime*.18);
    float phase=fract(uTime/12.+delay),order=eOrder(phase),dis=1.-order;
    vec2 cell=fract(uv*12.)-.5,delta=-cell/12.;
    vec2 flow=eCurl(p,uTime*.72);
    vec2 v=delta*order*.14+flow*dis;
    vec4 old=eLinear(uv-v);
    vec2 e=1./uStateResolution;
    float avg=(eSample(uv+vec2(e.x,0)).r+eSample(uv-vec2(e.x,0)).r+eSample(uv+vec2(0,e.y)).r+eSample(uv-vec2(0,e.y)).r)*.25;
    float lap=avg-old.r;
    float strain=sat(length(flow)*65.+abs(lap)*4.);
    float inject=exp(-dot(cell,cell)*26.)*order*.15;
    float diffusion=.018+.016*dis;
    float density=sat((old.r+lap*diffusion)*(1.-.004-.009*dis)+inject*(1.-old.r));
    float trail=sat(mix(old.b,max(abs(density-old.r)*8.,strain*dis*.72),.09));
    // The host clears RGBA16F feedback buffers to alpha=1; encode heat as 1-alpha.
    float heat=sat((1.-old.a)*mix(.965,.992,dis)+dis*(.0038+strain*.012)+abs(density-old.r)*.035);
    return vec4(density,order,trail,1.-heat);
}
void mainImage(out vec4 color,in vec2 px){
    vec2 p=(px-.5*uResolution)/max(uResolution.x,uResolution.y),uv=p+.5;
    vec4 s=eLinear(uv);
    float heat=1.-s.a;
    float scale=max(uResolution.x,uResolution.y)/uStateResolution.x;
    vec2 grad=vec2(dFdx(s.r),dFdy(s.r))*scale*2.;
    float slope=length(grad),mass=pow(sat(s.r),1.0);
    vec3 n=normalize(vec3(-grad*3.5,1.));
    vec3 l=normalize(vec3(-.48,.58,.88));
    float diffuse=.22+.78*max(dot(n,l),0.);
    float spec=pow(max(dot(reflect(-l,n),vec3(0.,0.,1.)),0.),48.);
    float rim=pow(1.-sat(n.z),2.1);
    float curvature=abs(dFdx(grad.x)+dFdy(grad.y));
    float ridge=pow(sat(slope*3.2),.68);
    float fracture=pow(sat(curvature*.095),.72);
    float entropy=sat((1.-s.g)*.58+heat*.82+s.b*.18);
    float micro=fb(p*22.+vec2(uTime*.031,-uTime*.021));
    float contour=1.-smoothstep(.018,.065,abs(fract(s.r*21.+micro*.20)-.5));
    float crystal=pow(mass,1.75)*s.g;
    float filament=ridge*(.30+.70*max(s.b,heat));
    float core=exp(-dot(p*vec2(1.12,.9),p*vec2(1.12,.9))*7.2);
    float aperture=.46+.54*exp(-dot(p,p)*2.8);
    vec3 ice=mix(vec3(.002,.012,.038),vec3(.12,.82,1.62),diffuse);
    vec3 ember=mix(vec3(.045,.006,.028),vec3(1.52,.36,.085),diffuse);
    vec3 violet=mix(vec3(.018,.006,.082),vec3(.78,.32,1.62),diffuse);
    vec3 material=mix(ice,ember,smoothstep(.18,.72,entropy));
    material=mix(material,violet,smoothstep(.72,.98,heat)*.32);
    vec3 edgeColor=mix(vec3(.14,.94,2.0),vec3(1.95,.52,.11),entropy*.82);
    vec3 thermalColor=mix(vec3(.045,.20,.58),vec3(1.85,.25,.035),entropy);
    vec3 c=vec3(.0008,.0018,.006);
    c+=aperture*mass*material*(.28+diffuse*.48);
    c+=aperture*filament*edgeColor*(.50+heat*1.05);
    c+=aperture*contour*mass*edgeColor*.18;
    c+=aperture*crystal*vec3(.18,.80,1.38)*.82;
    c+=aperture*spec*edgeColor*(.20+heat*.52);
    c+=aperture*rim*edgeColor*(.10+heat*.28);
    c+=aperture*fracture*vec3(.42,.13,.92)*(.10+heat*.32);
    c+=aperture*pow(mass,2.6)*heat*thermalColor*.85;
    c+=core*(.025+heat*.22)*edgeColor;
    c*=.90+.20*(micro-.5);
    float vignette=1.-.28*smoothstep(.24,.66,length(p*vec2(1.,1.42)));
    c*=vignette*1.60;
    color=vec4(tone(c),1.);
}
