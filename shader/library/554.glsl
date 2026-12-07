// Joukowski Wind Tunnel — original procedural complex-plane flow study.
vec2 jwMul(vec2 a,vec2 b){return vec2(a.x*b.x-a.y*b.y,a.x*b.y+a.y*b.x);}
vec2 jwInv(vec2 z){return vec2(z.x,-z.y)/max(dot(z,z),1e-6);}
vec2 jwRoot(vec2 z){float r=length(z);return vec2(sqrt(max(0.,.5*(r+z.x))),sign(z.y+1e-8)*sqrt(max(0.,.5*(r-z.x))));}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=(2.*pixel-uResolution)/max(1.,min(uResolution.x,uResolution.y));
 vec2 z=p*2.8; z=rot(.09*sin(uTime*.25))*z;
 vec2 root=jwRoot(jwMul(z,z)-vec2(4.,0.));vec2 w1=.5*(z+root),w2=.5*(z-root);vec2 center=vec2(-.14,.10);vec2 w=length(w1-center)>length(w2-center)?w1:w2;vec2 q=w-center;float rad=length(vec2(1.,0.)-center);float rr=length(q);
 float psi=q.y*(1.-rad*rad/max(dot(q,q),.01))+.19*log(max(rr,.02)/rad);float aa=2./min(uResolution.x,uResolution.y);float ph=psi*5.7;float line=1.-smoothstep(.025,.11+aa*8.,abs(fract(ph+.5)-.5));float pulse=pow(.5+.5*cos(4.2*(q.x*(1.+rad*rad/max(dot(q,q),.01)))-uTime*2.+.18*sin(ph*2.)),8.);
 vec3 c=mix(vec3(.018,.034,.058),vec3(.025,.14,.19),exp(-.12*dot(z,z)));c+=line*mix(vec3(.055,.32,.36),vec3(.60,.89,.81),pulse)*.72;
 c+=.035*vec3(.4,.65,.7)*pow(.5+.5*cos(z.x*PI),20.);c*=.78+.22*exp(-dot(p,p)*.7);float skin=1.-smoothstep(rad-aa*2.,rad+aa*2.,rr);float edge=exp(-abs(rr-rad)*34.);vec3 foil=mix(vec3(.08,.12,.15),vec3(.93,.79,.48),sat(.55+q.y*.7));foil+=vec3(.22,.20,.13)*exp(-abs(q.y-.23)*12.);c=mix(c,foil,skin);c+=edge*vec3(.25,.17,.07);color=vec4(clamp(c,0.,1.),1.);
}
